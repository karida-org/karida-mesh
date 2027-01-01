import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import '../proto/meshtastic/telemetry.pb.dart';
import 'device_settings.dart';
import 'place.dart';

/// A person, animal or thing with a radio, as our device knows it.
class Peer {
  const Peer(
    this.num, {
    this.name = '',
    this.lastHeard,
    this.battery,
    this.hasKey = false,
    this.place,
  });
  final int num;

  /// Empty as long as the radio has not told its name.
  final String name;
  final DateTime? lastHeard;
  final int? battery;

  /// Only then a message to this one person is protected from the others.
  final bool hasKey;

  /// The last one we know.
  final Place? place;

  String get label => name.isEmpty ? RadioSnapshot.idOf(num) : name;

  /// This one, with a newer time and place from [old]. A device saves its list
  /// only now and then, so after a restart it reports old ones.
  Peer after(Peer? old) => old == null
      ? this
      : with_(
          lastHeard: _newer(old.lastHeard, lastHeard),
          place: Place.newer(old.place, place),
        );

  /// A time from the future comes from a wrong clock and must not stay.
  static DateTime? _newer(DateTime? old, DateTime? fresh) =>
      old == null || old.isAfter(DateTime.now().add(const Duration(minutes: 5)))
      ? fresh
      : fresh == null || old.isAfter(fresh)
      ? old
      : fresh;

  Peer with_({
    String? name,
    DateTime? lastHeard,
    int? battery,
    bool? hasKey,
    Place? place,
  }) => Peer(
    num,
    name: name ?? this.name,
    lastHeard: lastHeard ?? this.lastHeard,
    battery: battery ?? this.battery,
    hasKey: hasKey ?? this.hasKey,
    place: place ?? this.place,
  );
}

class ChannelInfo {
  const ChannelInfo(
    this.index,
    this.id,
    this.name, {
    required this.isMain,
    required this.isPublic,
  });
  final int index;

  /// Stays the same on every device with this channel, whatever its place.
  final String id;

  /// Empty for the standard channel of Meshtastic.
  final String name;
  final bool isMain;

  /// Everybody nearby can read it.
  final bool isPublic;
}

/// What the app keeps from a device.
///
/// The device also sends its private key and the admin keys. They are dropped
/// here. The channel keys are only in [settings], see there.
class RadioSnapshot {
  int? nodeNum;
  String? firmware;
  String? hardware;
  String? region;
  String? preset;
  int? slot;
  bool transmits = false;
  int hopLimit = 3;
  final channels = <int, ChannelInfo>{};
  final nodes = <int, Peer>{};

  /// The channel our device uses for a message to one person.
  final channelOf = <int, int>{};
  int messages = 0;

  /// How often the device looks for its place and sends it.
  Config_PositionConfig? position;

  /// Then the firmware has other defaults.
  bool isRouter = false;

  final _channels = <Channel>[];
  Config_LoRaConfig _lora = Config_LoRaConfig();
  DeviceSettings get settings => DeviceSettings(_channels, _lora);

  Peer? get self => nodeNum == null ? null : nodes[nodeNum];
  int? get battery => self?.battery;
  ChannelInfo? get main => channels.values.where((c) => c.isMain).firstOrNull;

  /// Without a region the device refuses to send.
  bool get canSend =>
      transmits && region != null && region != 'UNSET' && main != null;

  static DateTime? timeOf(int seconds) =>
      seconds == 0 ? null : DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

  static String idOf(int num) =>
      '!${(num & 0xffffffff).toRadixString(16).padLeft(8, '0')}';

  /// Reads one message of the start download.
  void add(FromRadio m) {
    messages++;
    switch (m.whichPayloadVariant()) {
      case FromRadio_PayloadVariant.myInfo:
        nodeNum = m.myInfo.myNodeNum;
      case FromRadio_PayloadVariant.metadata:
        firmware = m.metadata.firmwareVersion;
        hardware = m.metadata.hwModel.name;
      case FromRadio_PayloadVariant.nodeInfo:
        _addNode(m.nodeInfo);
      case FromRadio_PayloadVariant.channel:
        _addChannel(m.channel);
      case FromRadio_PayloadVariant.config:
        if (m.config.hasLora()) _addLora(m.config.lora);
        if (m.config.hasPosition()) position = m.config.position;
        if (m.config.hasDevice()) {
          isRouter = m.config.device.role == Config_DeviceConfig_Role.ROUTER;
        }
      default:
        break; // The security part holds keys: not kept on purpose.
    }
  }

  /// All channels, read again later.
  void takeChannels(List<Channel> all) {
    final before = {for (final c in channels.values) c.index: c.id};
    _channels.clear();
    channels.clear();
    all.forEach(_addChannel);
    // A team can have another number now.
    final now = {for (final c in channels.values) c.id: c.index};
    final moved = channelOf.map((who, i) => MapEntry(who, now[before[i]]));
    channelOf.clear();
    moved.forEach((who, i) {
      if (i != null) channelOf[who] = i;
    });
  }

  void _addChannel(Channel c) {
    _channels.add(c);
    if (c.role == Channel_Role.DISABLED) return;
    final real = settings.channels[c.index].settings;
    channels[c.index] = ChannelInfo(
      c.index,
      DeviceSettings.idOf(real),
      c.settings.name,
      isMain: c.role == Channel_Role.PRIMARY,
      isPublic: DeviceSettings.isPublic(real),
    );
  }

  void _addLora(Config_LoRaConfig c) {
    _lora = c;
    region = c.region.name;
    preset = c.usePreset ? c.modemPreset.name : null;
    slot = c.channelNum;
    transmits = c.txEnabled;
    if (c.hopLimit > 0) hopLimit = c.hopLimit;
  }

  void _addNode(NodeInfo n) {
    final hasBattery =
        n.hasDeviceMetrics() && n.deviceMetrics.hasBatteryLevel();
    channelOf[n.num] = n.channel;
    nodes[n.num] = Peer(
      n.num,
      name: n.user.longName,
      lastHeard: timeOf(n.lastHeard),
      battery: hasBattery ? n.deviceMetrics.batteryLevel : null,
      hasKey: n.user.publicKey.length == 32,
      place: Place.newer(
        nodes[n.num]?.place,
        n.hasPosition() ? Place.of(n.position) : null,
      ),
    );
  }

  /// Updates what we know about the sender. False if it could not be read.
  bool heard(MeshPacket p) {
    var peer = nodes[p.from] ?? Peer(p.from);
    // A message can have waited in the device for hours.
    final time = timeOf(p.rxTime);
    final last = peer.lastHeard;
    if (time != null && (last == null || time.isAfter(last))) {
      peer = peer.with_(lastHeard: time);
    }
    var understood = true;
    try {
      switch (p.decoded.portnum) {
        case PortNum.TELEMETRY_APP:
          final t = Telemetry.fromBuffer(p.decoded.payload);
          if (t.hasDeviceMetrics() && t.deviceMetrics.hasBatteryLevel()) {
            peer = peer.with_(battery: t.deviceMetrics.batteryLevel);
          }
        case PortNum.POSITION_APP:
          final place = Place.of(
            Position.fromBuffer(p.decoded.payload),
            received: time ?? DateTime.now(),
          );
          peer = peer.with_(place: Place.newer(peer.place, place));
        case PortNum.NODEINFO_APP:
          final u = User.fromBuffer(p.decoded.payload);
          channelOf[p.from] = p.channel; // As the firmware does.
          peer = peer.with_(
            name: u.longName.isEmpty ? null : u.longName,
            hasKey: u.publicKey.length == 32 ? true : null,
          );
        default:
          break;
      }
    } catch (_) {
      understood = false;
    }
    nodes[p.from] = peer;
    return understood;
  }
}
