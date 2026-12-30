import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../log/app_log.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import 'mesh_link.dart';
import 'radio_snapshot.dart';
import 'settings_writer.dart';

enum RadioState {
  off,
  connecting,

  /// Connected, reading the data of the device.
  reading,

  /// Everything was read completely.
  ready,

  /// Lost. The phone connects again by itself when the device is near.
  waiting,

  /// Needs the user, for example after a wrong PIN.
  failed,
}

/// Keeps one device connected, reads from it and sends messages through it.
/// Settings are changed only by [SettingsWriter].
class RadioSession extends ChangeNotifier {
  RadioSession(
    this.link,
    this.log, {
    this.knownDevice = false,
    this.readTime = const Duration(seconds: 60),
    this.emptyPause = const Duration(milliseconds: 150),
    this.firstRetry = const Duration(seconds: 2),
    this.lossReport = const Duration(seconds: 1),
  }) {
    _events = link.events.listen(_onEvent);
    _data = link.dataReady.listen((_) => _onData());
  }

  final MeshLink link;
  final AppLog log;
  final Duration readTime;
  final Duration emptyPause;
  final Duration firstRetry;

  /// How long to wait for the phone to report a loss after a failed read.
  final Duration lossReport;

  /// It worked before, so errors are temporary and we never give up.
  bool knownDevice;

  RadioState state = RadioState.off;
  RadioSnapshot? snapshot;
  String? problem;

  /// The number was wrong or refused.
  bool pairingRefused = false;
  DateTime? lastPacket;

  /// The device may report settings that it has not saved.
  bool unsaved = false;

  /// The device may still wait for the end of a change that was cut off. Until
  /// it restarts, it then keeps every change in its memory only.
  bool editing = false;

  /// [SettingsWriter] is at work. The device may already use other channels
  /// than the ones in [snapshot].
  bool changing = false;

  /// While [changing]: the first channel, the team in use, stays the same.
  bool mainStays = false;
  int packets = 0;

  final _packets = StreamController<MeshPacket>.broadcast(sync: true);
  final _queue = StreamController<QueueStatus>.broadcast(sync: true);

  /// Everything the device passes on, in the order it arrived.
  Stream<MeshPacket> get packetStream => _packets.stream;

  /// The answer of our device to a message we gave to it.
  Stream<QueueStatus> get queueStream => _queue.stream;

  /// Gives a message to the device. Throws [LinkError] if that did not work.
  Future<void> send(MeshPacket packet) async {
    if (state != RadioState.ready) throw const LinkError('not ready');
    log.add('send', {
      'kind': packet.decoded.portnum.name,
      'bytes': packet.decoded.payload.length,
    });
    await link.send(ToRadio(packet: packet).writeToBuffer());
  }

  late final StreamSubscription<LinkEvent> _events;
  late final StreamSubscription<void> _data;
  Timer? _retry;
  bool _wanted = false;

  /// How many times the link is being closed right now. What it reports until
  /// then belongs to the old connection.
  int _closing = 0;

  /// [start] was called while the link was still closing.
  bool _openAfterClose = false;
  bool _powerWasOff = false;
  bool _draining = false;
  bool _drainAgain = false;
  bool _disposed = false;
  int _failures = 0;

  /// Goes up with every new or lost connection. Work that started before is
  /// then out of date and stops.
  int _round = 0;

  bool get _isUp => state == RadioState.reading || state == RadioState.ready;

  void start() {
    if (_wanted) return;
    _wanted = true;
    _failures = 0;
    problem = null;
    pairingRefused = false;
    _set(RadioState.connecting);
    log.add('connect_start');
    // The end of the old connection would also end the new one.
    _closing > 0 ? _openAfterClose = true : link.open(standing: false);
  }

  Future<void> stop() async {
    _wanted = false;
    _openAfterClose = false;
    _retry?.cancel();
    _round++;
    _set(RadioState.off);
    log.add('stopped_by_user');
    await _closeLink();
  }

  /// After the app comes to the front: did we miss the end of a connection?
  Future<void> check() async {
    if (_isUp && !await link.isConnected() && _isUp) {
      _lost('found on return to the app');
    }
  }

  /// Reads everything again, with a new connection.
  Future<void> readAgain() async {
    if (_isUp) await _restart('settings changed');
  }

  /// The device was asked for all its channels, and has answered this.
  void takeChannels(List<Channel> all) {
    snapshot!.takeChannels(all);
    notifyListeners();
  }

  void _onEvent(LinkEvent e) {
    if (_disposed || !_wanted || _closing > 0) return;
    switch (e) {
      case LinkUp():
        if (_isUp) log.add('up_without_loss');
        _retry?.cancel();
        _round++;
        unawaited(_readAll(_round));
      case LinkDown(:final reason):
        _isUp ? _lost(reason) : _attemptFailed(reason);
      case LinkPower(on: false):
        log.add('bluetooth_off');
        _powerWasOff = true;
        _retry?.cancel();
        if (_isUp) _lost('Bluetooth of the phone is off', reopen: false);
      case LinkPower(on: true):
        // The first report after the start. It matters only if we were too
        // early and the first attempt has already failed.
        if (!_powerWasOff && state != RadioState.waiting) return;
        _powerWasOff = false;
        log.add('bluetooth_on');
        if (!_isUp) {
          _retry?.cancel();
          link.open(standing: true);
        }
    }
  }

  void _lost(String reason, {bool reopen = true}) {
    _round++;
    log.add('lost', {'reason': reason});
    _set(RadioState.waiting);
    // At once: in the background the phone gives us only a few seconds.
    if (reopen) link.open(standing: true);
  }

  void _attemptFailed(String reason) {
    if (_retry?.isActive ?? false) return;
    _failures++;
    log.add('attempt_failed', {'reason': reason, 'count': _failures});
    if (!knownDevice && _failures >= 3) {
      _giveUp('Could not connect: $reason');
      return;
    }
    _set(RadioState.waiting);
    // The first time at once: in the background a timer may never fire.
    final wait = _failures == 1
        ? Duration.zero
        : firstRetry * pow(2, min(_failures - 2, 4)).toInt();
    _retry = Timer(wait, () {
      if (_wanted && !_isUp) link.open(standing: true);
    });
  }

  void _giveUp(String why) {
    _wanted = false;
    _round++;
    problem = why;
    log.add('gave_up', {'reason': why});
    _set(RadioState.failed);
    unawaited(_closeLink());
  }

  Future<void> _closeLink() async {
    _closing++;
    try {
      await link.close();
    } finally {
      _closing--;
      if (_openAfterClose && _closing == 0 && !_disposed) {
        _openAfterClose = false;
        link.open(standing: false);
      }
    }
  }

  Future<void> _readAll(int round) async {
    bool old() => round != _round || _disposed;
    final watch = Stopwatch()..start();
    log.add('up');
    _set(RadioState.reading);
    try {
      await link.prepare();
      if (old()) return;
      final prepared = watch.elapsedMilliseconds;
      // Two special numbers around 69420 ask for only a part of the data.
      final number = 100000 + Random().nextInt(0x3fffffff);
      final fresh = RadioSnapshot();
      // Handled once we know the channels they belong to.
      final early = <MeshPacket>[];
      await link.send((ToRadio()..wantConfigId = number).writeToBuffer());
      var complete = false;
      while (!complete) {
        if (watch.elapsed > readTime + Duration(milliseconds: prepared)) {
          throw TimeoutException('The device did not send everything');
        }
        final bytes = await link.read();
        if (old()) return;
        if (bytes.isEmpty) {
          await Future<void>.delayed(emptyPause);
          if (old()) return;
          continue;
        }
        final m = FromRadio.fromBuffer(bytes);
        if (m.hasConfigCompleteId()) {
          complete = m.configCompleteId == number;
        } else if (m.hasPacket()) {
          early.add(m.packet);
        } else if (m.hasQueueStatus()) {
          _queue.add(m.queueStatus);
        } else {
          fresh.add(m);
        }
      }
      if (fresh.nodeNum == null || fresh.region == null) {
        throw StateError('The data of the device is not complete');
      }
      snapshot = fresh;
      knownDevice = true;
      _failures = 0;
      log.add('ready', {
        'ms': watch.elapsedMilliseconds,
        'prepare_ms': prepared,
        'messages': fresh.messages,
        'nodes': fresh.nodes.length,
        'battery': ?fresh.battery,
        'firmware': ?fresh.firmware,
      });
      _set(RadioState.ready);
      early.forEach(_onPacket);
      _onData(); // Messages that arrived in the meantime.
    } on PairingFailed catch (e) {
      if (old()) return;
      if (knownDevice) {
        await _restart(e.toString());
      } else {
        pairingRefused = true;
        _giveUp('Pairing did not work. Check the PIN and try again.');
      }
    } catch (e) {
      if (old()) return;
      await _readError(round, _why(e));
    }
  }

  /// Reading failed. Often the device has just gone out of range, and the
  /// phone reports that a moment later. Then [_onEvent] takes care of it.
  Future<void> _readError(int round, String reason) async {
    bool old() => round != _round || _disposed;
    for (var i = 0; i < 10 && !old(); i++) {
      await Future<void>.delayed(lossReport ~/ 10);
    }
    if (old()) return;
    final up = await link.isConnected();
    if (old()) return;
    up ? await _restart(reason) : _lost(reason);
  }

  /// Something went wrong while connected. A new connection clears it.
  Future<void> _restart(String reason) async {
    _round++;
    final round = _round;
    log.add('read_failed', {'reason': reason});
    _set(RadioState.waiting);
    await _closeLink();
    if (_wanted && round == _round) _attemptFailed(reason);
  }

  static String _why(Object e) =>
      e is LinkError ? e.reason : e.runtimeType.toString();

  void _onData() {
    if (state != RadioState.ready) return;
    _drainAgain = true;
    if (!_draining) unawaited(_drain(_round));
  }

  Future<void> _drain(int round) async {
    _draining = true;
    try {
      while (_drainAgain && round == _round && !_disposed) {
        _drainAgain = false;
        while (true) {
          final bytes = await link.read();
          if (round != _round || _disposed) return;
          if (bytes.isEmpty) break;
          final m = FromRadio.fromBuffer(bytes);
          if (m.hasPacket()) {
            _onPacket(m.packet);
          } else if (m.hasQueueStatus()) {
            _queue.add(m.queueStatus);
          } else if (m.hasNodeInfo()) {
            snapshot?.add(m);
          } else if (m.hasRebooted()) {
            log.add('device_restarted');
          }
          notifyListeners();
        }
      }
    } catch (e) {
      if (round == _round && !_disposed) await _readError(round, _why(e));
    } finally {
      _draining = false;
      // A new connection may have become ready while this one was ending.
      if (_drainAgain && !_disposed && state == RadioState.ready) _onData();
    }
  }

  void _onPacket(MeshPacket p) {
    packets++;
    lastPacket = DateTime.now();
    final port = p.hasDecoded() ? p.decoded.portnum : null;
    // Only the kind and the time. No text, no place.
    log.add('packet', {
      'kind': port?.name ?? 'not readable',
      'from': RadioSnapshot.idOf(p.from),
      if (p.rxTime != 0) 'heard': p.rxTime,
    });
    if (!snapshot!.heard(p)) log.add('packet_not_understood');
    if (port == PortNum.TELEMETRY_APP && p.from == snapshot!.nodeNum) {
      log.add('device_battery', {'level': ?snapshot!.battery});
    }
    _packets.add(p);
  }

  void _set(RadioState s) {
    if (_disposed) return;
    state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _round++;
    _retry?.cancel();
    _events.cancel();
    _data.cancel();
    link.dispose();
    _packets.close();
    _queue.close();
    super.dispose();
  }
}
