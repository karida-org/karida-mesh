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
  });

  final DeviceSettings before;
  final DeviceSettings after;
  final JoinProblem? problem;

  /// These channels are lost.
  final List<ChannelSettings> removed;

  ChannelSettings get team => after.main!.settings;
  List<ChannelSettings> get others => after.inUse.skip(1).toList();
  bool get changesNothing => before.sameAs(after);

  /// People with the old settings would not hear us any more.
  bool get changesRadio =>
      before.lora.region != after.lora.region ||
      before.lora.usePreset != after.lora.usePreset ||
      before.lora.modemPreset != after.lora.modemPreset ||
      before.slot != after.slot;

  /// The device sends its position to one channel only: the first that allows
  /// it. See sendOurPosition() in the firmware.
  ChannelSettings? get positionTo =>
      after.inUse.where((s) => DeviceSettings.precisionOf(s) > 0).firstOrNull;

  factory JoinPlan(DeviceSettings device, TeamLink link) {
    final old = {for (final s in device.inUse) DeviceSettings.idOf(s): s};
    final wanted = {
      // What the device already has keeps its own choices.
      for (final s in link.channels)
        DeviceSettings.idOf(s): old[DeviceSettings.idOf(s)] ?? s,
      if (!link.replace) ...{
        for (final e in old.entries)
          if (!link.channels.any((s) => DeviceSettings.idOf(s) == e.key))
            e.key: e.value,
      },
    };
    final list = wanted.values.toList();
    if (list.length > DeviceSettings.places) {
      return JoinPlan._(device, device, problem: JoinProblem.noPlace);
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
      if (radio.hopLimit >= 1 && radio.hopLimit <= 7) {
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
    );
  }

  @override
  String toString() => 'JoinPlan';
}
