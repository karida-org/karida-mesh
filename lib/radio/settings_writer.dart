import 'dart:async';
import 'dart:math';

import '../proto/meshtastic/admin.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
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
/// Before that it already reports the new values, although they are gone after
/// the next restart. So equal values alone prove nothing: the device must also
/// have taken the commit and left by itself.
class SettingsWriter {
  SettingsWriter(
    this.session, {
    this.restartTime = const Duration(seconds: 90),
    this.quietTime = const Duration(seconds: 20),
  });

  final RadioSession session;

  /// The device needs this long at most to be back and read again.
  final Duration restartTime;

  /// If the connection does not end after the commit, we read by ourselves.
  final Duration quietTime;

  Future<WriteResult> write(DeviceSettings target) async {
    final before = session.snapshot!.settings;
    if (before.sameAs(target) && !session.unsaved) return WriteResult.done;
    final changes = [
      // From the last to the first: a channel that moves down is at its new
      // place before something else takes the old one.
      for (var i = DeviceSettings.places - 1; i >= 0; i--)
        if (!DeviceSettings.sameChannel(before.channels[i], target.channels[i]))
          AdminMessage(setChannel: target.channels[i]),
      if (!before.sameRadio(target))
        AdminMessage(setConfig: Config(lora: target.lora)),
    ];
    var (fresh, saved) = await _send(changes);
    if (fresh != null && fresh.sameAs(target) && !saved) {
      // Everything is there, but maybe not saved. Saving twice does no harm.
      (fresh, saved) = await _send(const []);
    }
    final result = switch (fresh) {
      null => WriteResult.noAnswer,
      _ when fresh.sameAs(target) =>
        saved ? WriteResult.done : WriteResult.noAnswer,
      _ when fresh.sameAs(before) => WriteResult.unchanged,
      _ => WriteResult.different,
    };
    session.log.add('settings_written', {'result': result.name});
    return result;
  }

  /// Sends [changes] and the commit. Returns what the device reports after
  /// that, and whether we know that it was saved.
  Future<(DeviceSettings?, bool)> _send(List<AdminMessage> changes) async {
    final old = session.snapshot;
    final back = Completer<DeviceSettings?>();
    var accepted = false;
    var leftByItself = false;
    var asked = false;
    void look() {
      final state = session.state;
      if (state != RadioState.ready && !asked) leftByItself = true;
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
        await _admin(AdminMessage(commitEditSettings: true));
        accepted = true;
      } catch (_) {
        // The device may have been faster than the answer to the commit.
        // Reading tells us more.
        session.log.add('settings_write_interrupted');
      }
      quiet = Timer(quietTime, () {
        if (session.state != RadioState.ready) return;
        asked = true;
        unawaited(session.readAgain());
      });
      final fresh = await back.future.timeout(
        restartTime,
        onTimeout: () => null,
      );
      final saved = accepted && leftByItself && fresh != null;
      if (saved) session.unsaved = false;
      return (fresh, saved);
    } finally {
      quiet?.cancel();
      session.removeListener(look);
    }
  }

  static final _random = Random.secure();

  Future<void> _admin(AdminMessage m) => session.send(
    MeshPacket(
      to: session.snapshot!.nodeNum,
      id: 1 + _random.nextInt(0x7ffffffe),
      wantAck: true,
      decoded: Data(portnum: PortNum.ADMIN_APP, payload: m.writeToBuffer()),
    ),
  );
}
