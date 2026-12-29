import '../l10n/app_localizations.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../radio/device_settings.dart';
import '../radio/frequency_slot.dart';

String teamName(L10n t, ChannelSettings s) =>
    s.name.isEmpty ? t.standardChannel : s.name;

String teamNames(L10n t, Iterable<ChannelSettings> list) =>
    list.map((s) => teamName(t, s)).join(', ');

/// Null if this app does not know the settings.
String? radioText(L10n t, DeviceSettings d) {
  final slot = d.slot;
  if (slot == null) return null;
  return t.slotOnly(presets[d.lora.modemPreset]!.name, slot);
}
