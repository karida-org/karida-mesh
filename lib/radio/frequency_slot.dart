import 'dart:convert';

import '../proto/meshtastic/config.pb.dart';

typedef ModemPreset = Config_LoRaConfig_ModemPreset;

/// The presets this app accepts, with the name an unnamed channel gets, and
/// the bandwidth in kHz. From modemPresetToParams() and
/// getModemPresetDisplayName() in the firmware (2.7.15 to 2.8.4).
///
/// The "Turbo" presets with 500 kHz are left out: nobody at Karida has checked
/// them for Japan.
const presets = <ModemPreset, ({String name, int khz})>{
  ModemPreset.LONG_FAST: (name: 'LongFast', khz: 250),
  ModemPreset.LONG_SLOW: (name: 'LongSlow', khz: 125),
  ModemPreset.LONG_MODERATE: (name: 'LongMod', khz: 125),
  ModemPreset.MEDIUM_SLOW: (name: 'MediumSlow', khz: 250),
  ModemPreset.MEDIUM_FAST: (name: 'MediumFast', khz: 250),
  ModemPreset.SHORT_SLOW: (name: 'ShortSlow', khz: 250),
  ModemPreset.SHORT_FAST: (name: 'ShortFast', khz: 250),
};

/// 920.5 to 923.5 MHz.
const _japanKhz = 3000;

/// How many slots there are in Japan, or null for a preset we do not accept.
int? slotsFor(ModemPreset preset) => switch (presets[preset]) {
  null => null,
  final p => _japanKhz ~/ p.khz,
};

/// A newer firmware may have a preset or region this app does not know. The
/// field then reads as if it were LongFast, or not set.
bool hasUnknownRadio(Config_LoRaConfig lora) =>
    lora.unknownFields.hasField(2) || lora.unknownFields.hasField(7);

/// The slot from 1 on. With 0 in the settings the firmware takes it from the
/// name of the main channel. Null if this app does not know the settings.
int? slotOf(Config_LoRaConfig lora, String mainName) {
  if (lora.region != Config_LoRaConfig_RegionCode.JP || !lora.usePreset) {
    return null;
  }
  if (lora.overrideFrequency != 0 || hasUnknownRadio(lora)) return null;
  final slots = slotsFor(lora.modemPreset);
  if (slots == null || lora.channelNum > slots) return null;
  if (lora.channelNum > 0) return lora.channelNum;
  final name = mainName.isEmpty ? presets[lora.modemPreset]!.name : mainName;
  var hash = 5381;
  for (final b in utf8.encode(name)) {
    hash = (hash * 33 + b) & 0xffffffff;
  }
  return hash % slots + 1;
}
