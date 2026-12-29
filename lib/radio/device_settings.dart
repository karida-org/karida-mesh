import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import 'frequency_slot.dart';

/// The channels with their keys, and the radio settings, as the device sent
/// them. Needed to change or share them.
///
/// Only in memory. Nothing of this may reach the log or the disk, and it may
/// leave the app only as an invitation. That is why [toString] says nothing.
class DeviceSettings {
  DeviceSettings(Iterable<Channel> channels, this.lora)
    : channels = List.generate(places, (i) {
        final c = channels.where((c) => c.index == i).firstOrNull;
        return c == null || c.role == Channel_Role.DISABLED
            ? empty(i)
            : c.deepCopy();
      }) {
    // Without a key, a channel uses the one of the main channel, and the main
    // channel is not encrypted. Both would change with the main channel, so
    // the real key is written down here.
    var key = main?.settings.psk ?? const <int>[];
    if (key.isEmpty) key = off;
    for (final c in this.channels) {
      if (c.role == Channel_Role.DISABLED || c.settings.psk.isNotEmpty) {
        continue;
      }
      borrowed.add(c.index);
      c.settings.psk = key;
    }
  }

  /// "Not encrypted", for a channel in any place.
  static const off = [0];

  static const places = 8;
  static Channel empty(int index) =>
      Channel(index: index, role: Channel_Role.DISABLED);

  /// These have no key of their own on the device.
  final borrowed = <int>{};

  /// Always [places] entries, the unused ones are disabled.
  final List<Channel> channels;
  final Config_LoRaConfig lora;

  Channel? get main =>
      channels.where((c) => c.role == Channel_Role.PRIMARY).firstOrNull;

  /// In the order of the device, the main channel first.
  List<ChannelSettings> get inUse => [
    ?main?.settings,
    for (final c in channels)
      if (c.role == Channel_Role.SECONDARY) c.settings,
  ];

  /// The slot the device really uses, or null if we cannot know it.
  int? get slot => slotOf(lora, main?.settings.name ?? '');

  /// Compares what matters for hearing each other. The firmware may tidy up
  /// other fields.
  bool sameAs(DeviceSettings o) {
    for (var i = 0; i < places; i++) {
      if (!sameChannel(channels[i], o.channels[i])) return false;
    }
    return sameRadio(o);
  }

  static bool sameChannel(Channel a, Channel b) =>
      a.role == b.role &&
      (a.role == Channel_Role.DISABLED ||
          (idOf(a.settings) == idOf(b.settings) &&
              _sentPrecision(a.settings) == _sentPrecision(b.settings) &&
              a.settings.uplinkEnabled == b.settings.uplinkEnabled &&
              a.settings.downlinkEnabled == b.settings.downlinkEnabled));

  bool sameRadio(DeviceSettings o) =>
      lora.region == o.lora.region &&
      lora.usePreset == o.lora.usePreset &&
      lora.modemPreset == o.lora.modemPreset &&
      lora.channelNum == o.lora.channelNum &&
      lora.hopLimit == o.lora.hopLimit &&
      lora.txEnabled == o.lora.txEnabled &&
      lora.overrideFrequency == o.lora.overrideFrequency;

  /// A short fingerprint of name and key. The key cannot be read from it.
  static String idOf(ChannelSettings s) => sha256
      .convert([
        ...utf8.encode(s.name),
        0,
        if (s.psk.length != 1 || s.psk[0] != 0) ...s.psk,
      ])
      .toString()
      .substring(0, 16);

  /// 0: the position is not sent to this channel. 32: exact.
  static int precisionOf(ChannelSettings s) =>
      s.hasModuleSettings() ? s.moduleSettings.positionPrecision : 0;

  /// Firmware 2.8 does not send a more exact position to a public channel.
  static const publicPrecision = 15;
  static int _sentPrecision(ChannelSettings s) =>
      isPublic(s) ? min(precisionOf(s), publicPrecision) : precisionOf(s);

  /// Without a key, or with one of the keys everybody knows: the short form,
  /// or the same key written out. Only its last byte differs.
  static bool isPublic(ChannelSettings s) {
    if (s.psk.length < 16) return true;
    if (s.psk.length != 16) return false;
    for (var i = 0; i < _knownKey.length; i++) {
      if (s.psk[i] != _knownKey[i]) return false;
    }
    return true;
  }

  /// "defaultpsk" in the firmware, without the last byte. Not a secret.
  static const _knownKey = [
    0xd4, 0xf1, 0xbb, 0x3a, 0x20, 0x29, 0x07, 0x59, //
    0xf0, 0xbc, 0xff, 0xab, 0xcf, 0x4e, 0x69,
  ];

  @override
  String toString() => 'DeviceSettings';
}
