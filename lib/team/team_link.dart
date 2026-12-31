import 'dart:convert';

import '../proto/meshtastic/apponly.pb.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../radio/device_settings.dart';
import '../radio/frequency_slot.dart';

enum LinkProblem {
  /// Something else, for example the code of a web page.
  notAnInvitation,

  /// Cut off or changed on the way.
  damaged,

  /// Radio settings for another country.
  otherCountry,

  /// Radio settings this app does not know or does not allow.
  unusualRadio,
}

class LinkRefused implements Exception {
  const LinkRefused(this.problem);
  final LinkProblem problem;

  // Without the link: it contains the key.
  @override
  String toString() => 'LinkRefused: ${problem.name}';
}

/// An invitation: the standard data of Meshtastic behind the address of Karida
/// or of Meshtastic. The app reads both.
///
/// Everything after the "#" holds the key. Browsers never send that part to a
/// server, so it must not go anywhere else in the address.
class TeamLink {
  const TeamLink(this.channels, {this.lora, this.replace = false});

  /// The first one is the team.
  final List<ChannelSettings> channels;

  /// The radio settings of the team, if the link has them.
  final Config_LoRaConfig? lora;

  /// Made for a new device: all other channels go away.
  final bool replace;

  /// The space the firmware has for a name, in UTF-8.
  static const nameBytes = 11;

  /// Opens this app. Without it, a page there explains what to do. Links that
  /// were sent stay in use for years, so this never changes. It is also in
  /// `AndroidManifest.xml` and `Runner.entitlements`.
  static const karida = 'https://karida.jp/join/';

  /// The only address the official Meshtastic app accepts.
  static const meshtastic = 'https://meshtastic.org/e/';

  /// Far more than eight channels need. Links come from anybody.
  static const _longest = 4096;

  static final _pattern = RegExp(
    r'https?://(?:(?:www\.)?meshtastic\.org/e|(?:www\.)?karida\.jp/join)/?(\?[^#\s]*)?#((?:[A-Za-z0-9_+/=-]|%(?:2b|2d|2f|3d|5f))*)(\?\S*)?',
    caseSensitive: false,
  );

  static final _add = RegExp(r'[?&]add=true\b', caseSensitive: false);

  /// Finds the link in [text], also inside a longer message. The page at our
  /// address reads links by the same rules.
  static TeamLink parse(String text) {
    // Searching a pasted book would take minutes.
    if (text.length > 5 * _longest) {
      throw const LinkRefused(LinkProblem.notAnInvitation);
    }
    final m = _pattern.firstMatch(text);
    if (m == null) throw const LinkRefused(LinkProblem.notAnInvitation);
    // Older apps put "?add=true" behind the data.
    final add = _add.hasMatch('${m[1] ?? ''}${m[3] ?? ''}');
    final ChannelSet set;
    try {
      // Some apps write "=" as "%3D", and the like.
      final data = Uri.decodeComponent(m[2]!)
          .replaceAll('-', '+')
          .replaceAll('_', '/');
      if (data.length > _longest) throw const FormatException();
      set = ChannelSet.fromBuffer(
        base64.decode(base64.normalize(data.replaceAll('=', ''))),
      );
      if (set.settings.isEmpty ||
          set.settings.length > DeviceSettings.places ||
          !set.settings.every(_isChannel)) {
        throw const FormatException();
      }
    } catch (_) {
      throw const LinkRefused(LinkProblem.damaged);
    }
    for (final s in set.settings) {
      if (s.name == 'Default') s.name = ''; // As the firmware does.
    }
    if (set.hasLoraConfig()) _check(set.loraConfig);
    return TeamLink(
      set.settings,
      lora: set.hasLoraConfig() ? set.loraConfig : null,
      replace: !add,
    );
  }

  static bool _isChannel(ChannelSettings s) =>
      const [0, 1, 16, 32].contains(s.psk.length) &&
      utf8.encode(s.name).length <= nameBytes;

  static void _check(Config_LoRaConfig c) {
    if (hasUnknownRadio(c)) throw const LinkRefused(LinkProblem.unusualRadio);
    if (c.region != Config_LoRaConfig_RegionCode.JP) {
      throw const LinkRefused(LinkProblem.otherCountry);
    }
    if (slotOf(c, '') == null) {
      throw const LinkRefused(LinkProblem.unusualRadio);
    }
  }

  /// The invitation to the main channel of a device. Null for a channel that
  /// is public anyway, or if there is none.
  static TeamLink? invite(DeviceSettings d, {bool replace = false}) {
    final main = d.main?.settings;
    if (main == null || DeviceSettings.isPublic(main)) return null;
    final radio = radioOf(d);
    // Without them a new device would hear nobody.
    if (replace && radio == null) return null;
    return TeamLink(
      [
        ChannelSettings(
          name: main.name,
          psk: main.psk,
          id: main.id,
          uplinkEnabled: main.uplinkEnabled,
          downlinkEnabled: main.downlinkEnabled,
          moduleSettings: ModuleSettings(
            positionPrecision: DeviceSettings.precisionOf(main),
          ),
        ),
      ],
      lora: radio,
      replace: replace,
    );
  }

  /// The radio settings of a device as they go into an invitation. Null if
  /// this app does not know or does not allow them.
  static Config_LoRaConfig? radioOf(DeviceSettings d) {
    final slot = d.slot;
    if (slot == null) return null;
    return Config_LoRaConfig(
      region: d.lora.region,
      usePreset: true,
      modemPreset: d.lora.modemPreset,
      hopLimit: d.lora.hopLimit,
      // Missing means that the other device may not send.
      txEnabled: true,
      // Never "automatic": that depends on the name of a channel.
      channelNum: slot,
    );
  }

  /// With [official] for the official Meshtastic app, which refuses our address.
  Uri toUri({bool official = false}) {
    final set = ChannelSet(settings: channels, loraConfig: lora);
    final data = base64Url.encode(set.writeToBuffer()).replaceAll('=', '');
    final address = official ? meshtastic : karida;
    return Uri.parse('$address${replace ? '' : '?add=true'}#$data');
  }

  @override
  String toString() => 'TeamLink';
}
