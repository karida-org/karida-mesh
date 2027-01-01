import 'dart:async';
import 'dart:math';

import '../proto/meshtastic/admin.pb.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import '../proto/meshtastic/telemetry.pb.dart';
import 'device_settings.dart';
import 'radio_session.dart';
import 'write_order.dart';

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
///
/// Removing a team does not need the restart, see [needsRestart]. Without
/// "begin", the firmware saves each channel at once and goes on running.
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

  /// Whether taking teams off the device, to get to [target], has to be done
  /// with a restart.
  ///
  /// Without one, only other places than the main channel may change, and
  /// nothing new may come. And if an earlier change was cut off after its
  /// "begin", the device saves nothing before the next "commit".
  static bool needsRestart(RadioSession session, DeviceSettings target) {
    if (session.unsaved || session.editing) return true;
    final before = session.snapshot!.settings;
    final there = {for (final s in before.inUse) DeviceSettings.idOf(s)};
    return !before.sameRadio(target) ||
        !target.inUse.every((s) => there.contains(DeviceSettings.idOf(s))) ||
        writeOrder(
          before,
          target,
        ).any((c) => c.index == 0 || c.role == Channel_Role.PRIMARY);
  }

  /// With [remove], [target] only has fewer teams than the device. Then the
  /// device does not restart, if that is safe.
  Future<WriteResult> write(
    DeviceSettings target, {
    bool remove = false,
  }) async {
    if (remove && !needsRestart(session, target)) return _remove(target);
    final before = session.snapshot!.settings;
    final wasUnsaved = session.unsaved;
    if (before.sameAs(target) && !wasUnsaved) return WriteResult.done;
    final changes = [
      for (final c in writeOrder(before, target)) AdminMessage(setChannel: c),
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

  /// Writes the channels one by one, each saved at once. A team that stays is
  /// always somewhere on the device, so the connection may end at any time.
  Future<WriteResult> _remove(DeviceSettings target) async {
    final before = session.snapshot!.settings;
    if (before.sameAs(target)) return WriteResult.done;
    DeviceSettings? fresh;
    var answers = true;
    try {
      session.changing = session.mainStays = true;
      try {
        for (final c in writeOrder(before, target)) {
          await _admin(AdminMessage(setChannel: c));
          // The device keeps only a few messages that it has not handled yet,
          // and drops the oldest. So never send the next one too early.
          final now = await _channel(c.index);
          answers = now != null;
          if (now == null || !DeviceSettings.sameChannel(now, c)) {
            session.log.add('settings_write_stopped');
            break;
          }
        }
      } catch (_) {
        // Reading tells us how far we came.
        answers = false;
        session.log.add('settings_write_interrupted');
      }
      fresh = await _readBack(answers: answers);
    } finally {
      session.changing = session.mainStays = false;
    }
    final result = switch (fresh) {
      null => WriteResult.noAnswer,
      _ when fresh.sameAs(target) => WriteResult.done,
      _ when fresh.sameAs(before) => WriteResult.unchanged,
      _ => WriteResult.different,
    };
    session.log.add('team_removed', {'result': result.name});
    return result;
  }

  /// Everything the device has now, or null if it does not come back in time.
  ///
  /// As long as the device [answers], the connection stays. A new one right
  /// after the old one can be silent for 30 seconds on Android, because the
  /// phone has not really ended the old one yet.
  Future<DeviceSettings?> _readBack({required bool answers}) async {
    final old = session.snapshot;
    if (answers && await _readChannels()) return session.snapshot!.settings;
    final back = Completer<DeviceSettings?>();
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
    try {
      look();
      // If the connection has ended, it comes back and reads by itself.
      if (session.state == RadioState.ready) unawaited(session.readAgain());
      final fresh = await back.future.timeout(
        restartTime,
        onTimeout: () => null,
      );
      // Without a restart, messages from before can still wait in the device,
      // with the old places of the teams. This answer comes after them.
      if (fresh != null) await _channel(0);
      return fresh;
    } finally {
      session.removeListener(look);
    }
  }

  /// Asks for all channels, one by one. False if an answer is missing.
  Future<bool> _readChannels() async {
    final all = <Channel>[];
    for (var i = 0; i < DeviceSettings.places; i++) {
      final c = await _channel(i);
      if (c == null) return false;
      all.add(c);
    }
    session.takeChannels(all);
    return true;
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
      session.unsaved = session.editing = true;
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
        // On a busy phone this timer can come right after the answer, before
        // it is canceled below. It must not end the new connection.
        if (back.isCompleted) return;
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
      if (saved) session.unsaved = session.editing = false;
      return (fresh, saved);
    } finally {
      quiet?.cancel();
      session.removeListener(look);
    }
  }

  /// How long the device has been running.
  Future<Duration?> _uptime() => _ask(
    Data(
      portnum: PortNum.TELEMETRY_APP,
      payload: Telemetry(deviceMetrics: DeviceMetrics()).writeToBuffer(),
    ),
    (d) {
      final m = Telemetry.fromBuffer(d.payload).deviceMetrics;
      return m.hasUptimeSeconds() ? Duration(seconds: m.uptimeSeconds) : null;
    },
  );

  /// What the device has at this place. It answers after it has handled, and
  /// saved, what we sent before.
  Future<Channel?> _channel(int index) => _ask(
    Data(
      portnum: PortNum.ADMIN_APP,
      // Counts from 1.
      payload: AdminMessage(getChannelRequest: index + 1).writeToBuffer(),
    ),
    (d) {
      final m = AdminMessage.fromBuffer(d.payload);
      return m.hasGetChannelResponse() ? m.getChannelResponse : null;
    },
    untilLost: true,
  );

  /// Asks only our own device, nothing goes out by radio. Null without an
  /// answer that [read] understands. [untilLost]: do not wait any longer when
  /// the connection ends.
  Future<T?> _ask<T extends Object>(
    Data question,
    T? Function(Data answer) read, {
    bool untilLost = false,
  }) async {
    final id = _newId();
    final lost = Completer<T?>();
    void look() {
      if (session.state != RadioState.ready && !lost.isCompleted) {
        lost.complete(null);
      }
    }

    final answer = session.packetStream
        .where(
          (p) =>
              p.decoded.requestId == id &&
              p.decoded.portnum == question.portnum,
        )
        .map<T?>((p) => read(p.decoded))
        .where((a) => a != null)
        .first
        .timeout(answerTime, onTimeout: () => null)
        // The session was closed, or the answer was damaged.
        .catchError((Object _) => null);
    if (untilLost) session.addListener(look);
    try {
      await session.send(
        MeshPacket(
          to: session.snapshot!.nodeNum,
          id: id,
          decoded: question..wantResponse = true,
        ),
      );
      final a = await Future.any([answer, lost.future]);
      // Let everybody finish with this packet before we go on.
      await Future<void>.delayed(Duration.zero);
      return a;
    } catch (_) {
      return null;
    } finally {
      session.removeListener(look);
    }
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
