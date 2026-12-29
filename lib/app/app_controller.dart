import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../data/mesh_store.dart';
import '../data/message.dart';
import '../data/messenger.dart';
import '../log/app_log.dart';
import '../radio/ble_mesh_link.dart';
import '../radio/mesh_link.dart';
import '../radio/radio_session.dart';
import '../radio/radio_snapshot.dart';
import '../radio/simulated_link.dart';
import 'my_device.dart';
import 'phone.dart';

/// Holds the current device and connects to it again after the system closed
/// the app.
class AppController extends ChangeNotifier with WidgetsBindingObserver {
  AppController(this.folder, {MeshLink Function(String id)? makeLink})
    : store = MeshStore('${folder.path}/mesh.db'),
      log = AppLog(File('${folder.path}/log.jsonl')),
      _makeLink =
          makeLink ??
          ((id) => id == SimulatedLink.id
              ? SimulatedLink(delay: const Duration(milliseconds: 40))
              : BleMeshLink(id));

  final Directory folder;
  final MeshStore store;
  final AppLog log;
  final MeshLink Function(String id) _makeLink;

  final devices = <MyDevice>[];
  String? _currentId;
  bool _wanted = false;
  RadioSession? session;
  Messenger? messenger;
  RadioState? _lastState;
  bool _disposed = false;

  MyDevice? get current => devices.where((d) => d.id == _currentId).firstOrNull;
  RadioState get state => session?.state ?? RadioState.off;
  bool get isReady => state == RadioState.ready;
  RadioSnapshot? get data => session?.snapshot;
  bool get canSend => isReady && data!.canSend;

  File get _settings => File('${folder.path}/devices.json');

  Future<void> begin() async {
    WidgetsBinding.instance.addObserver(this);
    log.add('app_start', {...await Phone.info()}..remove('battery'));
    _load();
    if (_wanted && current != null) await connect(current!);
    notifyListeners();
  }

  /// A new device joins the list only after it was read completely.
  MyDevice? _candidate;

  Future<void> connect(MyDevice d) async {
    if (session == null || session!.link.deviceId != d.id) {
      await _closeSession();
      final known = devices.any((x) => x.id == d.id);
      final s = RadioSession(_makeLink(d.id), log, knownDevice: known);
      session = s;
      messenger = Messenger(s, store, notifyListeners);
      s.addListener(_onSession);
    }
    if (devices.any((x) => x.id == d.id)) {
      _currentId = d.id;
      _candidate = null;
    } else {
      _candidate = d;
    }
    _wanted = true;
    _save();
    if (d.id != SimulatedLink.id) {
      final refused = await Phone.keepAlive(on: true);
      if (refused != null) log.add('keep_alive_refused', {'reason': refused});
    }
    session?.start();
    notifyListeners();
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
    _wanted = false;
    _save();
    await session?.stop();
    await Phone.keepAlive(on: false);
  }

  void _onSession() {
    final s = session;
    if (s == null || _disposed) return;
    if (s.state == RadioState.ready && _lastState != RadioState.ready) {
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
    );
    final at = devices.indexWhere((d) => d.id == id);
    at < 0 ? devices.add(fresh) : devices[at] = fresh;
    _currentId = id;
    _candidate = null;
    _save();
    store.savePeers(data.nodeNum!, data.nodes.values);
  }

  // What the screens show, also without a connection.

  Map<int, Peer> get peers => current?.num == null
      ? const {}
      : (isReady ? data!.nodes : store.peers(current!.num!));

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

  List<Message> personMessages(int peer) => current?.num == null
      ? const []
      : store.messages(Talk.person(current!.num!, peer));

  Future<void> send(String text, {Peer? to}) => to == null
      ? messenger!.sendToTeam(text)
      : messenger!.sendToPerson(to, text);

  Future<void> sendAgain(Message m, {Peer? to}) {
    store.delete(m.id);
    return send(m.text, to: to);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(session?.check());
  }

  void _load() {
    try {
      final m =
          jsonDecode(_settings.readAsStringSync()) as Map<String, dynamic>;
      for (final d in m['devices'] as List) {
        devices.add(MyDevice.fromJson(d as Map<String, dynamic>));
      }
      _wanted = m['wanted'] == true;
      _currentId = m['current'] as String?;
    } catch (_) {
      // First start.
    }
  }

  void _save() {
    // First a new file, then the exchange: never a half-written one.
    final next = File('${_settings.path}.new')
      ..writeAsStringSync(
        jsonEncode({
          'wanted': _wanted,
          'current': _currentId,
          'devices': devices,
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
    store.close();
    super.dispose();
  }
}
