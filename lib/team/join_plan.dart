import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../radio/device_settings.dart';
import '../radio/frequency_slot.dart';
import 'team_link.dart';

enum JoinProblem {
  /// The device was never set up, and the link has no radio settings.
  noRadio,

  /// All eight places are in use.
  noPlace,

  /// The radio settings of the device are unusual. We cannot tell whether the
  /// new team would change its frequency.
  unknownRadio,
}

/// What joining would change on the device. Nothing is written yet.
class JoinPlan {
  const JoinPlan._(
    this.before,
    this.after, {
    this.problem,
    this.removed = const [],
    this.added = const [],
    this.kept = const [],
  });

  final DeviceSettings before;
  final DeviceSettings after;
  final JoinProblem? problem;

  /// These channels are lost.
  final List<ChannelSettings> removed;

  /// New on the device, without the team itself.
  final List<ChannelSettings> added;

  /// Were on the device before, without the team itself.
  final List<ChannelSettings> kept;

  ChannelSettings get team => after.main!.settings;
  bool get changesNothing => before.sameAs(after);

  /// People with the old settings would not hear us any more.
  bool get changesRadio =>
      before.lora.region != after.lora.region ||
      before.lora.usePreset != after.lora.usePreset ||
      before.lora.modemPreset != after.lora.modemPreset ||
      before.slot != after.slot;

  /// Sending was switched off and will be switched on.
  bool get startsSending => !before.lora.txEnabled && after.lora.txEnabled;

  /// Another channel, now or after, has the same name.
  bool isAmbiguous(ChannelSettings s) => [...before.inUse, ...after.inUse].any(
    (o) => o.name == s.name && DeviceSettings.idOf(o) != DeviceSettings.idOf(s),
  );
  bool isNew(ChannelSettings s) => !before.inUse.any(
    (o) => DeviceSettings.idOf(o) == DeviceSettings.idOf(s),
  );

  /// The device sends its position to one channel only: the first that allows
  /// it. See sendOurPosition() in the firmware.
  ChannelSettings? get positionTo =>
      after.inUse.where((s) => DeviceSettings.precisionOf(s) > 0).firstOrNull;

  factory JoinPlan(DeviceSettings device, TeamLink link) {
    final old = <String, ChannelSettings>{};
    for (final s in device.inUse) {
      old.putIfAbsent(DeviceSettings.idOf(s), () => s);
    }
    final wanted = <String, ChannelSettings>{};
    for (final raw in link.channels) {
      final s = _asSent(raw, link);
      final id = DeviceSettings.idOf(s);
      // What the device already has keeps its own choices.
      wanted.putIfAbsent(id, () => old[id] ?? s);
    }
    if (!link.replace) {
      for (final e in old.entries) {
        wanted.putIfAbsent(e.key, () => e.value);
      }
    }
    final list = wanted.values.toList();
    if (list.length > DeviceSettings.places) {
      return JoinPlan._(device, device, problem: JoinProblem.noPlace);
    }

    if (hasUnknownRadio(device.lora)) {
      return JoinPlan._(device, device, problem: JoinProblem.unknownRadio);
    }
    final lora = device.lora.deepCopy();
    final radio = link.lora;
    if (radio != null) {
      lora
        ..region = radio.region
        ..usePreset = true
        ..modemPreset = radio.modemPreset
        // The name in the link counts, not the one of our old team.
        ..channelNum = slotOf(radio, link.channels.first.name)!
        ..overrideFrequency = 0
        ..txEnabled = true;
      // Not needed to hear each other, so a device keeps its own.
      final isFirst = device.lora.region == Config_LoRaConfig_RegionCode.UNSET;
      if (isFirst && radio.hopLimit >= 1 && radio.hopLimit <= 7) {
        lora.hopLimit = radio.hopLimit;
      }
    } else {
      if (lora.region == Config_LoRaConfig_RegionCode.UNSET) {
        return JoinPlan._(device, device, problem: JoinProblem.noRadio);
      }
      final renamed = device.main?.settings.name != list.first.name;
      if (lora.channelNum == 0 && lora.overrideFrequency == 0 && renamed) {
        // "Automatic" follows the name of the main channel. Keep the frequency.
        final slot = device.slot;
        if (slot == null) {
          return JoinPlan._(device, device, problem: JoinProblem.unknownRadio);
        }
        lora.channelNum = slot;
      }
    }

    return JoinPlan._(
      device,
      DeviceSettings([
        for (final (i, s) in list.indexed)
          Channel(
            index: i,
            role: i == 0 ? Channel_Role.PRIMARY : Channel_Role.SECONDARY,
            settings: s,
          ),
      ], lora),
      removed: [
        for (final e in old.entries)
          if (!wanted.containsKey(e.key)) e.value,
      ],
      added: [
        for (final e in wanted.entries.skip(1))
          if (!old.containsKey(e.key)) e.value,
      ],
      kept: [
        for (final e in wanted.entries.skip(1))
          if (old.containsKey(e.key)) e.value,
      ],
    );
  }

  /// Takes [team] off the device. Not for the main channel: another one has to
  /// be in use first.
  factory JoinPlan.remove(DeviceSettings device, ChannelSettings team) {
    final id = DeviceSettings.idOf(team);
    bool goes(Channel c) =>
        c.role == Channel_Role.SECONDARY &&
        DeviceSettings.idOf(c.settings) == id;
    final left = [
      ?device.main,
      for (final c in device.channels)
        if (c.role == Channel_Role.SECONDARY && !goes(c)) c,
    ];
    return JoinPlan._(
      device,
      // Without gaps, as the other apps do it.
      DeviceSettings([
        for (final (i, c) in left.indexed) c.deepCopy()..index = i,
      ], device.lora),
      removed: [
        for (final c in device.channels)
          if (goes(c)) c.settings,
      ],
      kept: [for (final c in left) c.settings],
    );
  }

  /// A channel of the link the way it will really work.
  static ChannelSettings _asSent(ChannelSettings raw, TeamLink link) {
    final s = raw.deepCopy();
    // Without a key it uses the one of the first channel.
    if (s.psk.isEmpty) s.psk = link.channels.first.psk;
    if (s.psk.isEmpty) s.psk = DeviceSettings.off;
    if (DeviceSettings.isPublic(s) &&
        DeviceSettings.precisionOf(s) > DeviceSettings.publicPrecision) {
      s.moduleSettings.positionPrecision = DeviceSettings.publicPrecision;
    }
    return s;
  }

  @override
  String toString() => 'JoinPlan';
}
