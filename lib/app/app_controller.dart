import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/mesh_store.dart';
import '../data/message.dart';
import '../data/messenger.dart';
import '../data/rules_store.dart';
import '../data/team_waypoint.dart';
import '../data/track_store.dart';
import '../data/waypoint.dart';
import '../data/waypoint_store.dart';
import '../log/app_log.dart';
import '../notify/notifier.dart';
import '../proto/meshtastic/mesh.pbenum.dart';
import '../radio/ble_mesh_link.dart';
import '../radio/device_settings.dart';
import '../radio/mesh_link.dart';
import '../radio/radio_session.dart';
import '../radio/radio_snapshot.dart';
import '../radio/settings_writer.dart';
import '../radio/simulated_link.dart';
import '../report/error_reports.dart';
import 'map/gpx/share_gpx.dart';
import 'map/tracks/track_recorder.dart';
import 'my_device.dart';
import 'phone.dart';

/// Why a waypoint cannot be sent to the team now.
enum WaypointProblem {
  notConnected,
  notSetUp,

  /// Everybody nearby could read the exact place.
  public,
}

/// Holds the current device and connects to it again after the system closed
/// the app.
class AppController extends ChangeNotifier with WidgetsBindingObserver {
  AppController(
    this.folder, {
    MeshLink Function(String id)? makeLink,
    this.notifier = const NoNotifier(),
    this.makeWriter = SettingsWriter.new,
    ErrorReports? reports,
  }) : reports = reports ?? ErrorReports.none(),
       _kept = MeshStore('${folder.path}/mesh.db'),
       log = AppLog(File('${folder.path}/log.jsonl')),
       _makeLink =
           makeLink ??
           ((id) => id == SimulatedLink.demoId
               ? SimulatedLink.demo()
               : BleMeshLink(id));

  final ErrorReports reports;
  final Directory folder;
  final Notifier notifier;
  final SettingsWriter Function(RadioSession s) makeWriter;
  final MeshStore _kept;

  /// Of the user, also while the demo runs.
  MeshStore get kept => _kept;

  /// Messages and people of the demo. Only in memory, so that nothing made up
  /// ever gets between the real ones.
  MeshStore? _demo;
  MeshStore get store => _demo ?? _kept;

  /// Always the real ones: they belong to the user, not to a device.
  WaypointStore get waypoints => _kept.waypoints;
  TrackStore get tracks => _kept.tracks;
  late final recorder = TrackRecorder(tracks, log);

  /// Kept, also when the user agreed in the demo.
  RulesStore get rules => _kept.rules;
  final AppLog log;
  final MeshLink Function(String id) _makeLink;

  final devices = <MyDevice>[];
  String? _currentId;
  bool _wanted = false;
  RadioSession? session;
  Messenger? messenger;
  RadioState? _lastState;
  bool _disposed = false;

  /// The app is on the screen, so nobody needs a notification. Not while the
  /// system or another app covers it: a notification too many is better than
  /// a message nobody sees.
  bool _inFront =
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  bool get inFront => _inFront;

  /// Until it is known whether a tap opened the app, what is on the screen
  /// may be the wrong conversation.
  int _tapChecks = 1; // The first one ends in [begin].
  bool get isRead => _inFront && _tapChecks == 0 && openTalk.value == null;

  /// A conversation to open, after a tap on its notification.
  final openTalk = ValueNotifier<String?>(null);

  /// An invitation to show, after a tap on its link outside of the app. It
  /// holds a key, so it is only here until a screen takes it, and never logged.
  final openLink = ValueNotifier<String?>(null);

  /// A waypoint that was deleted for the team, but nobody was heard. A screen
  /// takes it from here.
  final unheardEnd = ValueNotifier<TeamWaypoint?>(null);

  /// Counts when own waypoints or tracks came from another phone.
  final arrivals = ValueNotifier<int>(0);

  void onArrived() {
    if (_disposed) return;
    arrivals.value++;
    notifyListeners(); // Which of them the team has.
  }

  /// The number of a waypoint of the team to show on the map.
  final openWaypoint = ValueNotifier<int?>(null);

  Future<void> _takeLink() async {
    final link = await Phone.takeLink();
    if (link != null && !_disposed) openLink.value = link;
  }

  MyDevice? get current => devices.where((d) => d.id == _currentId).firstOrNull;

  /// The device the connection is about, also one that is only being added.
  MyDevice? get shown {
    final id = session?.link.deviceId;
    if (id == null) return current;
    final known = devices.where((d) => d.id == id).firstOrNull;
    // One that never answered does not stay on the screen.
    return known ?? (state == RadioState.off ? current : _candidate);
  }

  /// Nothing is connected, and nothing is on its way. Not while the app goes
  /// from one device to another: a tap would call the new one off.
  bool get mayConnect =>
      state == RadioState.failed || (state == RadioState.off && !_wanted);

  RadioState get state => session?.state ?? RadioState.off;
  bool get isReady => state == RadioState.ready;
  RadioSnapshot? get data => session?.snapshot;
  bool get canSend => isReady && data!.canSend;

  File get _settings => File('${folder.path}/devices.json');

  Future<void> begin() async {
    WidgetsBinding.instance.addObserver(this);
    unawaited(recorder.begin());
    clearSharedFiles(old: true);
    _load();
    Phone.onLink(() => unawaited(_takeLink()));
    await _takeLink(); // The tap may have started the app.
    try {
      await notifier.start((talk) => openTalk.value = talk);
      _notifierReady = true;
      await _checkTap(); // The screen may have been faster.
    } catch (e) {
      // Messages are more important than notifications.
      log.add('notifications_failed', {'reason': '${e.runtimeType}'});
    }
    _tapChecks--;
    log.add('app_start', {...await Phone.info()}..remove('battery'));
    if (_wanted && current != null) await connect(current!);
    notifyListeners();
  }

  /// A new device joins the list only after it was read completely.
  MyDevice? _candidate;

  /// Devices that may report settings they have not saved. Kept on the phone.
  final _unsaved = <String>{};

  /// Devices that may still wait for the end of a change. Kept as well.
  final _editing = <String>{};

  /// Counts what the user chose to connect to. Closing a connection takes
  /// time, and somebody can choose something else until then.
  int _choice = 0;

  Future<void> connect(MyDevice d) async {
    final mine = ++_choice;
    final demo = d.id == SimulatedLink.demoId;
    if (!demo) await endDemo();
    if (mine != _choice || _disposed) return;
    _wanted = true; // Already now, see [mayConnect].
    if (session == null || session!.link.deviceId != d.id) {
      await _closeSession();
      if (mine != _choice || _disposed) return;
      // Ended in the meantime. Without it, everything here would be saved.
      if (demo && !isDemo) return;
      final known = devices.any((x) => x.id == d.id);
      final s = RadioSession(_makeLink(d.id), log, knownDevice: known)
        ..unsaved = _unsaved.contains(d.id)
        ..editing = _editing.contains(d.id);
      session = s;
      messenger = Messenger(
        s,
        store,
        notifyListeners,
        onReceived: _onReceived,
        onEndUnheard: (w) => unheardEnd.value = w,
      );
      s.addListener(_onSession);
    }
    if (devices.any((x) => x.id == d.id)) {
      _currentId = d.id;
      _candidate = null;
    } else {
      _candidate = d;
    }
    _save();
    notifyListeners(); // The people belong to the other device now.
    if (!demo) {
      final refused = await Phone.keepAlive(on: true);
      if (refused != null) log.add('keep_alive_refused', {'reason': refused});
      if (mine != _choice || _disposed) return;
    }
    session?.start();
    notifyListeners();
  }

  /// Made-up people and a made-up device. Ends with the app at the latest,
  /// because nothing about it is saved.
  bool get isDemo => _demo != null;
  Future<void>? _endingDemo;

  /// Conversations of the demo that had a notification.
  final _demoNotes = <String>{};

  Future<void> startDemo() async {
    if (isDemo || devices.isNotEmpty) return;
    final mine = ++_choice;
    // A device that did not answer.
    await _disconnect();
    if (mine != _choice || _disposed) return;
    await _closeSession();
    if (mine != _choice || _disposed) return;
    log.add('demo_start');
    _demo = MeshStore.inMemory();
    await connect(const MyDevice(SimulatedLink.demoId, 'Demo'));
  }

  Future<void> endDemo() async {
    if (isDemo) await (_endingDemo ??= _endDemo());
  }

  Future<void> _endDemo() async {
    for (final talk in _demoNotes) {
      unawaited(_quietly(() => notifier.remove(talk)));
    }
    _demoNotes.clear();
    await _closeSession();
    _endingDemo = null;
    if (_disposed) return;
    log.add('demo_end');
    devices.removeWhere((d) => d.id == SimulatedLink.demoId);
    _unsaved.remove(SimulatedLink.demoId);
    _currentId = null;
    _candidate = null;
    _wanted = false;
    _demo!.close();
    _demo = null;
    notifyListeners(); // First, also if the phone has no space to save.
    _save();
  }

  Future<void> _closeSession() async {
    final old = session;
    messenger?.dispose();
    messenger = null;
    session = null;
    _lastState = null;
    if (old == null) return;
    old.removeListener(_onSession);
    await old.stop();
    old.dispose();
  }

  Future<void> disconnect() async {
    if (isDemo) return endDemo();
    _choice++; // Also calls off a change to another device.
    await _disconnect();
  }

  Future<void> _disconnect() async {
    _wanted = false;
    _save();
    // Between two devices there is no connection that would tell.
    if (!_disposed) notifyListeners();
    await session?.stop();
    // Not if somebody has connected again since then.
    if (!_wanted) await Phone.keepAlive(on: false);
  }

  void _onSession() {
    final s = session;
    if (s == null || _disposed) return;
    if (s.state == RadioState.ready &&
        (_lastState != RadioState.ready ||
            current?.channelId != s.snapshot!.main?.id)) {
      _onReady(s);
    }
    _lastState = s.state;
    notifyListeners();
  }

  void _onReady(RadioSession s) {
    final data = s.snapshot!;
    final id = s.link.deviceId;
    final old = devices.where((d) => d.id == id).firstOrNull ?? _candidate;
    final fresh = MyDevice(
      id,
      data.self?.label ?? old?.name ?? id,
      num: data.nodeNum,
      channelId: data.main?.id,
      channelName: data.main?.name ?? '',
      isPublic: data.main?.isPublic ?? false,
    );
    final at = devices.indexWhere((d) => d.id == id);
    at < 0 ? devices.add(fresh) : devices[at] = fresh;
    _currentId = id;
    _candidate = null;
    _save();
    store.savePeers(data.nodeNum!, data.nodes.values);
    if (_inFront) _askToNotify();
    // The app was closed before anybody was heard.
    if (teamTalk case final talk?) {
      final left = store.teamWaypoints.ending(talk, data.nodeNum!);
      if (left != null && !(messenger?.isEnding(left) ?? false)) {
        unheardEnd.value = left;
      }
    }
  }

  void _askToNotify() {
    unawaited(_quietly(() => notifier.askPermission(demo: isDemo)));
  }

  String? get teamTalk =>
      current?.channelId == null ? null : Talk.channel(current!.channelId!);
  String? personTalk(int peer) =>
      current?.num == null ? null : Talk.person(current!.num!, peer);

  Map<String, int>? _unseen;

  @override
  void notifyListeners() {
    _unseen = null;
    _peers = null;
    _blocked = null;
    _teamWaypoints = null;
    _sent = null;
    _sentMessages = null;
    super.notifyListeners();
  }

  int unseen(String? talk) => (_unseen ??= store.unseenCounts())[talk] ?? 0;

  /// New messages in all conversations the app shows.
  int get unseenTotal =>
      unseen(teamTalk) +
      others.fold(0, (sum, p) => sum + unseen(personTalk(p.num)));

  void markSeen(String talk) {
    if (_disposed) return;
    store.markSeen(talk);
    unawaited(_quietly(() => notifier.remove(talk)));
    notifyListeners();
  }

  /// Number and name of everybody the user has blocked. Their messages are
  /// hidden on this phone. The radio still gets them, and they still get ours.
  Map<int, String> get blocked => _blocked ??= store.blocked.all();
  Map<int, String>? _blocked;

  void block(int num) {
    store.blocked.add(num, peers[num]?.label ?? RadioSnapshot.idOf(num));
    // They may show a message that is hidden now.
    for (final talk in store.newTalksOf(num)) {
      unawaited(_quietly(() => notifier.remove(talk)));
    }
    notifyListeners();
  }

  /// Their messages come back. New are those since the user last looked at the
  /// conversation.
  void unblock(int num) {
    store.blocked.remove(num);
    notifyListeners();
  }

  void _onReceived(String talk) {
    if (_inFront) return; // The app shows a number instead.
    final peer = Talk.peerOf(talk);
    // Other channels are not on any screen yet.
    if (peer == null && talk != teamTalk) return;
    final list = store.unseen(talk);
    if (list.isEmpty) return;
    if (isDemo) _demoNotes.add(talk);
    String name(int num) => data!.nodes[num]?.label ?? RadioSnapshot.idOf(num);
    unawaited(
      _quietly(
        () => notifier.show(
          talk: talk,
          title: peer == null ? (data!.main?.name ?? '') : name(peer),
          lines: [
            for (final m in list)
              peer == null ? '${name(m.from)}: ${m.text}' : m.text,
          ],
        ),
      ),
    );
  }

  bool _notifierReady = false;

  /// The app may have run without a screen until the tap.
  Future<void> _checkTap() async {
    if (!_notifierReady) return; // [begin] looks again.
    _tapChecks++;
    await _quietly(() async {
      if (await Phone.isNewScreen()) await notifier.checkLaunch();
    });
    _tapChecks--;
    if (!_disposed) notifyListeners();
  }

  Future<void> _quietly(Future<void> Function() work) async {
    try {
      await work();
    } catch (e) {
      if (!_disposed) {
        log.add('notification_failed', {'reason': '${e.runtimeType}'});
      }
    }
  }

  // What the screens show, also without a connection.

  Map<int, Peer>? _peers;
  Map<int, Peer> get peers => _peers ??= _findPeers();

  Map<int, Peer> _findPeers() {
    final own = current?.num;
    if (own == null) return const {};
    final known = store.peers(own);
    return {
      // The device forgets people. Their messages must stay reachable, but
      // without a key nobody can write to them.
      for (final num in store.partners(own)) num: Peer(num),
      for (final p in known.values) p.num: isReady ? p.with_(hasKey: false) : p,
      if (isReady)
        for (final p in data!.nodes.values) p.num: p.after(known[p.num]),
    };
  }

  /// Everybody except the own device, last heard first.
  List<Peer> get others =>
      peers.values.where((p) => p.num != current?.num).toList()..sort((a, b) {
        final x = a.lastHeard, y = b.lastHeard;
        if (x == null || y == null) {
          return x == y ? a.label.compareTo(b.label) : (x == null ? 1 : -1);
        }
        return y.compareTo(x);
      });

  List<Message> get teamMessages => current?.channelId == null
      ? const []
      : store.messages(Talk.channel(current!.channelId!));

  List<TeamWaypoint>? _teamWaypoints;

  /// The waypoints of the current team that have not ended, also those that
  /// are hidden on the map.
  List<TeamWaypoint> get teamWaypoints {
    final talk = teamTalk;
    if (talk == null) return const [];
    final now = DateTime.now();
    return (_teamWaypoints ??= store.teamWaypoints.all(
      talk,
    )).where((w) => !w.isOver(now)).toList();
  }

  List<TeamWaypoint>? _sent;

  /// Where a waypoint of this phone was sent to and has not ended. The current
  /// team comes first, and there the one that this device may change.
  List<TeamWaypoint> sentTo(Waypoint w) => _sentTo(w.id);
  List<TeamWaypoint> _sentTo(int own) {
    final now = DateTime.now();
    int rank(TeamWaypoint x) =>
        (x.talk == teamTalk ? 0 : 2) + (x.from == current?.num ? 0 : 1);
    return (_sent ??= store.teamWaypoints.sent())
        .where((x) => x.own == own && !x.isOver(now))
        .toList()
      ..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  /// The same, only for the current team.
  TeamWaypoint? sentToTeam(Waypoint w) => sentToTeamAs(w.id);

  /// The same for its number, see [TeamWaypoint.own].
  TeamWaypoint? sentToTeamAs(int own) =>
      _sentTo(own).where((x) => x.talk == teamTalk).firstOrNull;

  Map<int, Message>? _sentMessages;

  /// The message with which one of ours was sent to the current team.
  Message? messageOf(TeamWaypoint w) => w.talk != teamTalk
      ? null
      : (_sentMessages ??= store.sentWaypoints(w.talk))[w.id];

  WaypointProblem? get waypointProblem => current?.isPublic ?? false
      ? WaypointProblem.public
      : !isReady
      ? WaypointProblem.notConnected
      : !data!.canSend
      ? WaypointProblem.notSetUp
      : null;

  /// Another device of the user has sent it to this team. Only that one may
  /// change it, and a second one would only confuse the others.
  bool isFromOtherDevice(Waypoint w) => switch (sentToTeam(w)) {
    null => false,
    final sent => sent.from != current?.num,
  };

  /// Only the device that has sent it.
  bool mayEnd(TeamWaypoint w) =>
      waypointProblem == null && w.talk == teamTalk && w.from == current?.num;

  /// False if nothing was sent. After that the message tells how far it came.
  Future<bool> sendWaypoint(Waypoint w, {required DateTime? until}) async {
    if (waypointProblem != null || isFromOtherDevice(w)) return false;
    try {
      await messenger!.sendWaypoint(
        TeamWaypoint.ours(
          w,
          talk: teamTalk!,
          id: sentToTeam(w)?.id ?? 1 + Random.secure().nextInt(0x7ffffffe),
          from: current!.num!,
          time: DateTime.now(),
          until: until,
        ),
      );
      return true;
    } catch (e) {
      // The phone is full, for example.
      log.add('waypoint_failed', {'reason': '${e.runtimeType}'});
      return false;
    }
  }

  /// Deletes it for the team. False if our device did not take the message.
  Future<bool> endWaypoint(TeamWaypoint w) async {
    if (!mayEnd(w)) return false;
    try {
      await messenger!.endWaypoint(w);
      if (!_disposed) notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The user does not want to send a deletion again.
  void giveUpEnd(TeamWaypoint w) => store.teamWaypoints.remove(w);

  /// The user has deleted this waypoint of the phone. The teams keep it.
  void forgetSent(Waypoint w) {
    _demo?.teamWaypoints.forget(w.id);
    _kept.teamWaypoints.forget(w.id);
    if (!_disposed) notifyListeners();
  }

  void hideWaypoint(TeamWaypoint w, {bool hidden = true}) {
    store.teamWaypoints.hide(w, hidden: hidden);
    notifyListeners();
  }

  /// From a message to the map, also if it was hidden there.
  void showWaypoint(TeamWaypoint w) {
    // The message may be on the screen for longer than the waypoint.
    if (w.isOver(DateTime.now())) return notifyListeners();
    if (w.hidden) hideWaypoint(w, hidden: false);
    openWaypoint.value = w.id;
  }

  List<Message> personMessages(int peer) => current?.num == null
      ? const []
      : store.messages(Talk.person(current!.num!, peer));

  /// Only the model this was tested with. Others are read only.
  bool get mayChange => data?.hardware == HardwareModel.TRACKER_T1000_E.name;

  /// The device reports settings it may not have saved.
  bool get unsaved => session?.unsaved ?? false;

  /// True while the settings of the device are being written.
  bool changing = false;

  /// Whether removing teams, to get to [target], restarts the device.
  bool removingRestarts(DeviceSettings target) =>
      SettingsWriter.needsRestart(session!, target);

  /// Writes [target] to the connected device and reads it back. [remove]: it
  /// only has fewer teams.
  Future<WriteResult> change(
    DeviceSettings target, {
    bool remove = false,
  }) async {
    if (!mayChange) throw StateError('Not for this model');
    if (changing) throw StateError('Already changing');
    final s = session!;
    changing = true;
    try {
      // The demo is never on the disk. Without a restart, all is saved at once.
      if (!isDemo && !(remove && !removingRestarts(target))) {
        _unsaved.add(s.link.deviceId);
        _editing.add(s.link.deviceId);
      }
      _save();
      return await makeWriter(s).write(target, remove: remove);
    } finally {
      changing = false;
      if (!s.unsaved) _unsaved.remove(s.link.deviceId);
      if (!s.editing) _editing.remove(s.link.deviceId);
      try {
        if (!_disposed) _save();
      } catch (e) {
        // The phone is full, for example. The result counts more.
        log.add('save_failed', {'reason': '${e.runtimeType}'});
      }
      // An invitation may wait for this. Later, so that the page that asked
      // for the change shows its result first.
      Timer.run(() {
        if (!_disposed) notifyListeners();
      });
    }
  }

  Future<void> send(String text, {Peer? to}) => to == null
      ? messenger!.sendToTeam(text)
      : messenger!.sendToPerson(to, text);

  Future<void> sendAgain(Message m, {Peer? to}) async {
    if (m.waypoint case final id?) {
      final w = teamWaypoints
          .where((w) => w.id == id && w.own != null)
          .firstOrNull;
      if (w == null || !mayEnd(w)) return;
      return messenger!.sendWaypoint(w);
    }
    store.delete(m.id);
    return send(m.text, to: to);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inFront = state == AppLifecycleState.resumed;
    if (_inFront) {
      unawaited(session?.check());
      // After this, what is on the screen counts as seen.
      unawaited(_checkTap());
      unawaited(reports.send());
      if (isReady) _askToNotify();
      notifyListeners();
    }
  }

  void _load() {
    try {
      final m =
          jsonDecode(_settings.readAsStringSync()) as Map<String, dynamic>;
      for (final d in m['devices'] as List) {
        final device = MyDevice.fromJson(d as Map<String, dynamic>);
        // It would hide the demo, and nobody could remove it.
        if (device.id != SimulatedLink.oldId) devices.add(device);
      }
      _wanted = m['wanted'] == true;
      _currentId = m['current'] as String?;
      _unsaved.addAll((m['unsaved'] as List? ?? const []).cast<String>());
      _editing.addAll((m['editing'] as List? ?? const []).cast<String>());
      if (_currentId == SimulatedLink.oldId) {
        _currentId = devices.firstOrNull?.id;
        _wanted = false;
      }
    } catch (_) {
      // First start.
    }
  }

  void _save() {
    if (isDemo) return;
    // First a new file, then the exchange: never a half-written one.
    final next = File('${_settings.path}.new')
      ..writeAsStringSync(
        jsonEncode({
          'wanted': _wanted,
          'current': _currentId,
          'devices': devices,
          'unsaved': [..._unsaved],
          'editing': [..._editing],
        }),
        flush: true,
      );
    next.renameSync(_settings.path);
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    messenger?.dispose();
    session?.dispose();
    openTalk.dispose();
    recorder.dispose();
    openLink.dispose();
    openWaypoint.dispose();
    arrivals.dispose();
    unheardEnd.dispose();
    _demo?.close();
    _kept.close();
    super.dispose();
  }
}
