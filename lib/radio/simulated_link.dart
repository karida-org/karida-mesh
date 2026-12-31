import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../proto/meshtastic/admin.pb.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import '../proto/meshtastic/telemetry.pb.dart';
import 'device_settings.dart';
import 'mesh_link.dart';

/// A made-up radio without Bluetooth. It answers like the firmware does, so
/// the app can be tried and tested without a device.
class SimulatedLink implements MeshLink {
  SimulatedLink({
    this.deviceId = id,
    this.delay = const Duration(milliseconds: 5),
    this.answerAfter,
    this.model = HardwareModel.TRACKER_T1000_E,
  }) : _teamName = 'Trial',
       _teamKey = secretKey,
       _mark = '';

  /// The demo for everybody. All names say that they are not real, because
  /// they are also on the map and in notifications.
  SimulatedLink.demo({
    this.delay = const Duration(milliseconds: 40),
    this.answerAfter = const Duration(seconds: 4),
  }) : deviceId = demoId,
       model = HardwareModel.TRACKER_T1000_E,
       _teamName = 'Demo',
       _teamKey = _newKey(),
       _mark = ' (Demo)';

  // The invitation shows the key. Never one that is written in this file:
  // somebody could use it with a real device.
  static List<int> _newKey() {
    final random = Random.secure();
    return List.generate(32, (_) => random.nextInt(256));
  }

  final String _teamName;
  final List<int> _teamKey;
  final String _mark;

  final HardwareModel model;

  /// Hana answers each of our messages after this time.
  final Duration? answerAfter;

  /// Only in tests.
  static const id = 'simulated-test';

  /// Saved by test builds before there was the demo. Nothing answers to it.
  static const oldId = 'simulated';
  static const demoId = 'demo';
  final Duration delay;

  // What can go wrong.
  bool inRange = true;
  bool refusePairing = false;
  bool answerIncomplete = false;

  /// Lose the connection after this many reads.
  int? loseAfterReads;

  /// After the app has closed the connection, the next one is silent for this
  /// time and then ends. Seen on Android, when the phone had not really ended
  /// the old one yet.
  Duration? silentAfterClose;
  bool _closed = false;

  /// Every message is followed by an empty answer, although more will come.
  bool pauses = false;

  final sent = <ToRadio>[];
  int opens = 0;
  bool _up = false;
  bool _asked = false;
  bool _emptyNext = false;
  final _queue = Queue<FromRadio>();
  final _events = StreamController<LinkEvent>.broadcast();
  final _data = StreamController<void>.broadcast();

  @override
  final String deviceId;
  @override
  Stream<LinkEvent> get events => _events.stream;
  @override
  Stream<void> get dataReady => _data.stream;

  @override
  void open({required bool standing}) {
    opens++;
    _asked = true;
    _tryConnect();
  }

  void _tryConnect() => Timer(delay, () {
    if (!_asked || !inRange || _up || _events.isClosed) return;
    _up = true;
    _events.add(const LinkUp());
  });

  void leave() {
    inRange = false;
    if (_up) _drop('connectionTimeout');
  }

  void comeBack() {
    inRange = true;
    if (_asked) _tryConnect();
  }

  void power({required bool on}) {
    if (!on) {
      _up = false;
      _asked = false;
      _queue.clear();
    }
    _events.add(LinkPower(on: on));
  }

  /// The phone refused to connect, for example because Bluetooth is not ready.
  void failAttempt() => _events.add(const LinkDown('bluetoothNotReady'));

  /// The phone connected again without reporting the loss.
  void silentReconnect() {
    _queue.clear();
    _events.add(const LinkUp());
  }

  void _drop(String why) {
    _up = false;
    // Messages wait in the device until the phone is back.
    _queue.removeWhere((m) => !m.hasPacket());
    _events.add(LinkDown(why));
  }

  void receive(FromRadio m) {
    _queue.add(m);
    if (_up) _data.add(null);
  }

  void receiveText({
    String text = 'OK',
    int id = 0,
    int to = 0xffffffff,
    int channel = 0,
  }) => receive(
    FromRadio(
      packet: MeshPacket(
        id: id,
        from: hana,
        to: to,
        channel: channel,
        rxTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        decoded: Data(
          portnum: PortNum.TEXT_MESSAGE_APP,
          payload: utf8.encode(text),
        ),
      ),
    ),
  );

  void receivePlace(double lat, double lon, {int from = hana, int? time}) =>
      receive(
        FromRadio(
          packet: MeshPacket(
            from: from,
            to: 0xffffffff,
            rxTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            decoded: Data(
              portnum: PortNum.POSITION_APP,
              payload: Position(
                latitudeI: (lat * 1e7).round(),
                longitudeI: (lon * 1e7).round(),
                time: time,
                precisionBits: 32,
              ).writeToBuffer(),
            ),
          ),
        ),
      );

  /// A waypoint from [from], or its end, with a time in the past.
  void receiveWaypoint(
    Waypoint w, {
    int id = 0,
    int from = hana,
    int channel = 0,
    int to = 0xffffffff,
  }) => receive(
    FromRadio(
      packet: MeshPacket(
        id: id,
        from: from,
        to: to,
        channel: channel,
        rxTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        decoded: Data(
          portnum: PortNum.WAYPOINT_APP,
          payload: w.writeToBuffer(),
        ),
      ),
    ),
  );

  void receiveBattery(int level) => receive(
    FromRadio(
      packet: MeshPacket(
        from: own,
        decoded: Data(
          portnum: PortNum.TELEMETRY_APP,
          payload: Telemetry(deviceMetrics: DeviceMetrics(batteryLevel: level))
              .writeToBuffer(),
        ),
      ),
    ),
  );

  @override
  Future<void> prepare() async {
    await Future<void>.delayed(delay);
    final silence = silentAfterClose;
    if (_closed && silence != null) {
      _closed = false;
      await Future<void>.delayed(silence);
      if (_up) _drop('connectionTimeout');
      throw const LinkError('subscribe: deviceDisconnected');
    }
    if (refusePairing) throw const PairingFailed('simulated');
  }

  @override
  Future<Uint8List> read() async {
    await Future<void>.delayed(delay);
    if (!_up) throw const LinkError('read: deviceDisconnected');
    final left = loseAfterReads;
    if (left != null) loseAfterReads = left - 1;
    if (left == 0) {
      loseAfterReads = null;
      inRange = false;
      _drop('connectionTimeout');
      throw const LinkError('read: deviceDisconnected');
    }
    if (pauses) {
      _emptyNext = !_emptyNext;
      if (_emptyNext) return Uint8List(0);
    }
    return _queue.isEmpty ? Uint8List(0) : _queue.removeFirst().writeToBuffer();
  }

  @override
  Future<void> send(Uint8List bytes) async {
    if (!_up || failSends) {
      throw const LinkError('write: deviceDisconnected');
    }
    final m = ToRadio.fromBuffer(bytes);
    sent.add(m);
    if (m.hasWantConfigId()) _answer(m.wantConfigId);
    if (m.hasPacket()) _deliver(m.packet);
  }

  /// What happens to a message of ours: passed on or confirmed.
  Routing_Error result = Routing_Error.NONE;
  bool silent = false;
  bool failSends = false;

  // Settings, as the firmware handles them (read in 2.7.15): a channel is
  // saved at once and nothing restarts. After "begin" everything stays in the
  // memory until the commit, also if the connection ends in between.
  List<Channel> get _firstChannels => [
    Channel(
      index: 0,
      role: Channel_Role.PRIMARY,
      settings: ChannelSettings(name: _teamName, psk: _teamKey),
    ),
    Channel(index: 1, role: Channel_Role.DISABLED),
  ];
  static Config_LoRaConfig get _firstLora => Config_LoRaConfig(
    region: Config_LoRaConfig_RegionCode.JP,
    usePreset: true,
    modemPreset: Config_LoRaConfig_ModemPreset.LONG_FAST,
    channelNum: 12,
    txEnabled: true,
    txPower: 13,
    hopLimit: 3,
  );

  /// Saved, and what is used at the moment.
  late DeviceSettings saved = DeviceSettings(_firstChannels, _firstLora);
  late DeviceSettings current = saved;
  bool _editing = false;

  /// Another app sent "begin" and never the commit.
  void leaveOpen() => _editing = true;

  /// It does not answer the question for a channel.
  bool hidesChannels = false;

  /// Lose the connection instead of the answer after this many.
  int? loseAfterAnswers;

  /// Lose the connection after this many changes.
  int? loseAfterChanges;

  /// This many commits get lost, or none of them leads to a restart.
  int ignoreCommits = 0;
  bool restarts = true;

  /// The device saves something else than it was told.
  DeviceSettings Function(DeviceSettings)? adjust;

  /// The connection ends before the phone knows that the commit arrived.
  bool commitCutsAnswer = false;

  /// The answer to the question how long it has been running.
  Duration uptimeDelay = Duration.zero;

  DateTime _started = DateTime.now().subtract(const Duration(hours: 1));

  void _tellUptime(MeshPacket p) => receive(
    FromRadio(
      packet: MeshPacket(
        from: own,
        to: own,
        decoded: Data(
          portnum: PortNum.TELEMETRY_APP,
          requestId: p.id,
          payload: Telemetry(
            deviceMetrics: DeviceMetrics(
              batteryLevel: 82,
              uptimeSeconds: DateTime.now().difference(_started).inSeconds,
            ),
          ).writeToBuffer(),
        ),
      ),
    ),
  );

  /// How many times it has restarted.
  int starts = 0;

  void restart() {
    starts++;
    _started = DateTime.now();
    current = saved;
    _editing = false;
    if (_up) _drop('restart');
    _queue.clear();
    _tryConnect();
  }

  void _tellChannel(MeshPacket p, int index) => receive(
    FromRadio(
      packet: MeshPacket(
        from: own,
        to: own,
        decoded: Data(
          portnum: PortNum.ADMIN_APP,
          requestId: p.id,
          payload: AdminMessage(getChannelResponse: current.channels[index])
              .writeToBuffer(),
        ),
      ),
    ),
  );

  void _change(AdminMessage a) {
    final left = loseAfterChanges;
    if (left != null) loseAfterChanges = left - 1;
    if (left == 0) {
      loseAfterChanges = null;
      _drop('connectionTimeout');
      _tryConnect();
      throw const LinkError('write: deviceDisconnected');
    }
    if (a.hasBeginEditSettings()) _editing = true;
    if (a.hasSetChannel()) {
      current = DeviceSettings([
        for (final c in current.channels)
          if (c.index == a.setChannel.index)
            a.setChannel
          else if (a.setChannel.role == Channel_Role.PRIMARY &&
              c.role == Channel_Role.PRIMARY)
            c.deepCopy()..role = Channel_Role.SECONDARY
          else
            c,
      ], current.lora);
      if (!_editing) saved = current;
    }
    if (a.hasSetConfig()) {
      current = DeviceSettings(current.channels, a.setConfig.lora);
    }
    if (a.hasCommitEditSettings() && ignoreCommits > 0) {
      ignoreCommits--;
      return;
    }
    if (a.hasCommitEditSettings() && _editing) {
      saved = adjust?.call(current) ?? current;
      _editing = false;
      if (restarts) Timer(delay, restart);
      if (commitCutsAnswer) throw const LinkError('write: deviceDisconnected');
    }
  }

  void _deliver(MeshPacket p) {
    if (p.decoded.portnum == PortNum.ADMIN_APP) {
      final a = AdminMessage.fromBuffer(p.decoded.payload);
      if (a.hasGetChannelRequest()) {
        final left = loseAfterAnswers;
        if (left != null) loseAfterAnswers = left - 1;
        if (left == 0) {
          loseAfterAnswers = null;
          _drop('connectionTimeout');
          _tryConnect();
        } else if (!hidesChannels) {
          _tellChannel(p, a.getChannelRequest - 1);
        }
      } else {
        _change(a);
      }
      return;
    }
    if (p.decoded.portnum == PortNum.TELEMETRY_APP) {
      Timer(uptimeDelay, () {
        if (!_events.isClosed) _tellUptime(p);
      });
      return;
    }
    receive(FromRadio(queueStatus: QueueStatus(meshPacketId: p.id)));
    _answerLater(p);
    if (silent) return;
    Timer(delay * 20, () {
      if (!_events.isClosed) report(p.id, from: _isTeam(p) ? own : p.to);
    });
  }

  void _answerLater(MeshPacket p) {
    final after = answerAfter;
    if (after == null) return;
    final String text;
    if (p.decoded.portnum == PortNum.WAYPOINT_APP) {
      final w = Waypoint.fromBuffer(p.decoded.payload);
      if (w.expire == 1) return; // Deleted.
      text = w.name;
    } else {
      text = utf8.decode(p.decoded.payload);
    }
    Timer(after, () {
      if (_events.isClosed) return;
      receiveText(
        text: 'OK ($text)',
        id: p.id ^ 1,
        to: _isTeam(p) ? 0xffffffff : own,
      );
    });
  }

  static bool _isTeam(MeshPacket p) => p.to == 0xffffffff;
  static const own = 0x3f2a;
  static const hana = 0x91c4;
  static const tanaka = 0x77aa;

  void report(int packetId, {required int from}) => receive(
    FromRadio(
      packet: MeshPacket(
        from: from,
        to: own,
        decoded: Data(
          portnum: PortNum.ROUTING_APP,
          requestId: packetId,
          payload: Routing(errorReason: result).writeToBuffer(),
        ),
      ),
    ),
  );

  /// Secrets a real device sends too. Tests check that they appear nowhere.
  static const secretBytes = [83, 69, 67, 82, 69, 84, 75, 69, 89, 33];
  static const secretKey = [...secretBytes, 1, 2, 3, 4, 5, 6];

  void _answer(int number) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    NodeInfo node(int num, String name, int battery, [Position? p]) => NodeInfo(
      num: num,
      user: User(longName: name, publicKey: List.filled(32, num & 0xff)),
      lastHeard: now - 60,
      deviceMetrics: DeviceMetrics(batteryLevel: battery),
      position: p,
    );
    final waiting = _queue.where((m) => m.hasPacket()).toList();
    _queue.clear();
    _queue.addAll([
      FromRadio(myInfo: MyNodeInfo(myNodeNum: own)),
      FromRadio(nodeInfo: node(own, 'T1000-E$_mark', 82)),
      FromRadio(
        metadata: DeviceMetadata(firmwareVersion: '2.7.26', hwModel: model),
      ),
      for (final c in current.channels) FromRadio(channel: c),
      if (!answerIncomplete) FromRadio(config: Config(lora: current.lora)),
      FromRadio(
        config: Config(
          position: Config_PositionConfig(
            positionBroadcastSmartEnabled: true,
            broadcastSmartMinimumDistance: 100,
            broadcastSmartMinimumIntervalSecs: 30,
            gpsUpdateInterval: 30,
          ),
        ),
      ),
      FromRadio(
        config: Config(
          security: Config_SecurityConfig(
            privateKey: secretBytes,
            adminKey: [secretBytes],
          ),
        ),
      ),
      FromRadio(
        nodeInfo: node(
          hana,
          'Hana$_mark',
          64,
          // In the Tanzawa mountains.
          Position(
            latitudeI: 354561230,
            longitudeI: 1391647890,
            time: now - 120,
          ),
        ),
      ),
      FromRadio(
        nodeInfo: NodeInfo(
          num: tanaka,
          user: User(longName: 'Tanaka$_mark'),
          lastHeard: now - 3 * 60,
          // Rounded by the device: the middle of a square of about 1.5 km.
          position: Position(
            latitudeI: (354450000 >> 17 << 17) + (1 << 16),
            longitudeI: (1391400000 >> 17 << 17) + (1 << 16),
            time: now - 25 * 60,
          ),
        ),
      ),
      FromRadio(configCompleteId: number),
      ...waiting,
    ]);
  }

  @override
  Future<bool> isConnected() async => _up;

  @override
  Future<void> close() async {
    _asked = false;
    _closed = true;
    if (_up) _drop('closed');
    await Future<void>.delayed(delay);
  }

  @override
  void dispose() {
    _events.close();
    _data.close();
  }
}
