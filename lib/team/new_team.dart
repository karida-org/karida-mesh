import 'dart:convert';
import 'dart:math';

import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../radio/device_settings.dart';
import 'team_link.dart';

enum NameProblem {
  tooLong,

  /// The firmware gives this name a meaning of its own.
  reserved,
}

enum NewTeamProblem {
  /// All eight places are in use.
  noPlace,

  /// The device is set to another country.
  otherCountry,

  /// An invitation could not tell others which radio settings they need.
  unusualRadio,
}

/// A team that does not exist yet. It is made as an invitation, so everything
/// after that is the same as for joining.
abstract final class NewTeam {
  /// The space a name needs. Japanese characters need 3 bytes each.
  static int bytesOf(String name) => utf8.encode(name).length;

  /// "Default" is the same as no name. The others are channels with special
  /// rights or for modules.
  static const _reserved = {'default', 'admin', 'gpio', 'serial', 'mqtt'};

  static NameProblem? checkName(String name) =>
      bytesOf(name) > TeamLink.nameBytes
      ? NameProblem.tooLong
      : _reserved.contains(name.toLowerCase())
      ? NameProblem.reserved
      : null;

  /// With [again], a team from an earlier try that may be on the device.
  static NewTeamProblem? checkDevice(DeviceSettings d, {TeamLink? again}) {
    final region = d.lora.region;
    if (region != Config_LoRaConfig_RegionCode.JP &&
        region != Config_LoRaConfig_RegionCode.UNSET) {
      return NewTeamProblem.otherCountry;
    }
    if (_radio(d, '') == null) return NewTeamProblem.unusualRadio;
    final teams = d.inUse.map(DeviceSettings.idOf).toSet();
    final isThere =
        again != null &&
        teams.contains(DeviceSettings.idOf(again.channels.first));
    return isThere || teams.length < DeviceSettings.places
        ? null
        : NewTeamProblem.noPlace;
  }

  /// Makes a new key every time. To try again, use the same link again.
  /// Only for a [name] and a [device] without a problem.
  static TeamLink create(String name, DeviceSettings device) {
    final random = Random.secure();
    return TeamLink([
      ChannelSettings(
        name: name,
        psk: List.generate(32, (_) => random.nextInt(256)),
        // Exact, as in Karida Cloud. The app says so before anything changes.
        moduleSettings: ModuleSettings(positionPrecision: 32),
      ),
    ], lora: _radio(device, name)!);
  }

  /// What the device uses now. One that was never set up gets Japan.
  static Config_LoRaConfig? _radio(DeviceSettings d, String name) {
    if (d.lora.region != Config_LoRaConfig_RegionCode.UNSET) {
      return TeamLink.radioOf(d);
    }
    return TeamLink.radioOf(
      DeviceSettings([
        Channel(
          role: Channel_Role.PRIMARY,
          settings: ChannelSettings(name: name),
        ),
      ], d.lora.deepCopy()..region = Config_LoRaConfig_RegionCode.JP),
    );
  }
}
