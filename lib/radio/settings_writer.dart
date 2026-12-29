import 'dart:async';
import 'dart:math';

import '../proto/meshtastic/admin.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import '../proto/meshtastic/telemetry.pb.dart';
import 'device_settings.dart';
import 'radio_session.dart';

enum WriteResult {
  /// Read back from the device and compared.
  done,

  /// The device still has the old settings.
  unchanged,

  /// The device has something else than the old or the new settings.
  different,

  /// The device did not come back in time, so we do not know.
  noAnswer,
}

/// Changes channels and radio settings of the connected device.
///
/// The firmware keeps the changes in its memory until the last message
/// ("commit"). Then it saves everything, ends Bluetooth and starts again.
/// Before that it already uses and reports the new values, although they may
/// be gone later. So equal values alone prove nothing: we also ask the device
/// how long it has been running. If it started after our commit, the values
/// come from its storage.
class SettingsWriter {
  SettingsWriter(
    this.session, {
    this.restartTime = const Duration(seconds: 90),
    this.quietTime = const Duration(seconds: 20),
    this.answerTime = const Duration(seconds: 10),
  });

  final RadioSession session;

  /// The device needs this long at most to be back and read again.
  final Duration restartTime;

  /// If the connection does not end after the commit, we read by ourselves.
  final Duration quietTime;

  /// For the question how long the device has been running.
  final Duration answerTime;

  Future<WriteResult> write(DeviceSettings target) async {
    final before = session.snapshot!.settings;
    final wasUnsaved = session.unsaved;
    if (before.sameAs(target) && !wasUnsaved) return WriteResult.done;
    final changes = [
      // From the last to the first: a channel that moves down is at its new
      // place before something else takes the old one.
      for (var i = DeviceSettings.places - 1; i >= 0; i--)
        if (before.borrowed.contains(i) ||
            !DeviceSettings.sameChannel(before.channels[i], target.channels[i]))
          AdminMessage(setChannel: target.channels[i]),
      if (!before.sameRadio(target))
        AdminMessage(setConfig: Config(lora: target.lora)),
    ];
    DeviceSettings? fresh;
    var saved = false;
    try {
      session.changing = changes.isNotEmpty;
      (fresh, saved) = await _send(changes);
      if (fresh != null && fresh.sameAs(target) && !saved) {
        // Everything is there, but maybe not saved. Saving twice is harmless.
        (fresh, saved) = await _send(const []);
      }
    } finally {
      session.changing = false;
    }
    final result = switch (fresh) {
      null => WriteResult.noAnswer,
      _ when fresh.sameAs(target) =>
        saved ? WriteResult.done : WriteResult.noAnswer,
      // If the old values were not saved either, we know nothing.
      _ when fresh.sameAs(before) =>
        wasUnsaved ? WriteResult.noAnswer : WriteResult.unchanged,
      _ => WriteResult.different,
    };
    // Saved before, and nothing of the change is there.
    if (result == WriteResult.unchanged) session.unsaved = false;
    session.log.add('settings_written', {'result': result.name});
    return result;
  }

  /// Sends [changes] and the commit. Returns what the device reports after
  /// that, and whether we know that it was saved.
  Future<(DeviceSettings?, bool)> _send(List<AdminMessage> changes) async {
    final old = session.snapshot;
    final back = Completer<DeviceSettings?>();
    final sinceCommit = Stopwatch();
    void look() {
      final state = session.state;
      if (back.isCompleted) return;
      if (state == RadioState.ready && !identical(session.snapshot, old)) {
        back.complete(session.snapshot!.settings);
      } else if (state == RadioState.off || state == RadioState.failed) {
        back.complete(null);
      }
    }

    session.addListener(look);
    Timer? quiet;
    try {
      session.unsaved = true;
      try {
        await _admin(AdminMessage(beginEditSettings: true));
        for (final m in changes) {
          await _admin(m);
        }
        sinceCommit.start();
        await _admin(AdminMessage(commitEditSettings: true));
      } catch (_) {
        // The device may have been faster than the answer to the commit.
        // Reading tells us more.
        session.log.add('settings_write_interrupted');
      }
      quiet = Timer(quietTime, () {
        if (session.state == RadioState.ready) unawaited(session.readAgain());
      });
      final fresh = await back.future.timeout(
        restartTime,
        onTimeout: () => null,
      );
      // Or it would cut off the question that comes now.
      quiet.cancel();
      // From here on, the app knows the channels in use again.
      if (fresh != null) session.changing = false;
      final elapsed = sinceCommit.elapsed;
      final running = fresh == null ? null : await _uptime();
      final saved = running != null && running < elapsed;
      if (saved) session.unsaved = false;
      return (fresh, saved);
    } finally {
      quiet?.cancel();
      session.removeListener(look);
    }
  }

  /// How long the device has been running. Asks only our own device, nothing
  /// goes out by radio.
  Future<Duration?> _uptime() async {
    final id = _newId();
    final answer = session.packetStream
        .where(
          (p) =>
              p.decoded.requestId == id &&
              p.decoded.portnum == PortNum.TELEMETRY_APP,
        )
        .map((p) => Telemetry.fromBuffer(p.decoded.payload).deviceMetrics)
        .where((m) => m.hasUptimeSeconds())
        .map<Duration?>((m) => Duration(seconds: m.uptimeSeconds))
        .first
        .timeout(answerTime, onTimeout: () => null)
        // The session was closed, or the answer was damaged.
        .catchError((Object _) => null);
    try {
      await session.send(
        MeshPacket(
          to: session.snapshot!.nodeNum,
          id: id,
          decoded: Data(
            portnum: PortNum.TELEMETRY_APP,
            payload: Telemetry(deviceMetrics: DeviceMetrics()).writeToBuffer(),
            wantResponse: true,
          ),
        ),
      );
    } catch (_) {
      return null;
    }
    final running = await answer;
    // Let everybody finish with this packet before we go on.
    await Future<void>.delayed(Duration.zero);
    return running;
  }

  static int _newId() => 1 + _random.nextInt(0x7ffffffe);
  static final _random = Random.secure();

  Future<void> _admin(AdminMessage m) => session.send(
    MeshPacket(
      to: session.snapshot!.nodeNum,
      id: _newId(),
      wantAck: true,
      decoded: Data(portnum: PortNum.ADMIN_APP, payload: m.writeToBuffer()),
    ),
  );
}
