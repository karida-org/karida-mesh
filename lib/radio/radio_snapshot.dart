import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pb.dart';
import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import '../proto/meshtastic/telemetry.pb.dart';

/// A person, animal or thing with a radio, as our device knows it.
class Peer {
  const Peer(
    this.num, {
    this.name = '',
    this.lastHeard,
    this.battery,
    this.hasKey = false,
  });
  final int num;

  /// Empty as long as the radio has not told its name.
  final String name;
  final DateTime? lastHeard;
  final int? battery;

  /// Only then a message to this one person is protected from the others.
  final bool hasKey;

  String get label => name.isEmpty ? RadioSnapshot.idOf(num) : name;

  Peer with_({String? name, DateTime? lastHeard, int? battery, bool? hasKey}) =>
      Peer(
        num,
        name: name ?? this.name,
        lastHeard: lastHeard ?? this.lastHeard,
        battery: battery ?? this.battery,
        hasKey: hasKey ?? this.hasKey,
      );
}

class ChannelInfo {
  const ChannelInfo(this.index, this.id, this.name, {required this.isMain});
  final int index;

  /// Stays the same on every device with this channel, whatever its place.
  final String id;

  /// Empty for the standard channel of Meshtastic.
  final String name;
  final bool isMain;
}

/// What the app keeps from a device.
///
/// The device also sends its private key, the admin keys and the channel keys.
/// They are dropped here and must never reach the screen, the log or the disk.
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
  int messages = 0;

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

  /// A short fingerprint of name and key. The key cannot be read from it.
  static String _channelId(ChannelSettings s) => sha256
      .convert([...utf8.encode(s.name), 0, ...s.psk])
      .toString()
      .substring(0, 16);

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
        final c = m.channel;
        if (c.role != Channel_Role.DISABLED) {
          channels[c.index] = ChannelInfo(
            c.index,
            _channelId(c.settings),
            c.settings.name,
            isMain: c.role == Channel_Role.PRIMARY,
          );
        }
      case FromRadio_PayloadVariant.config:
        if (m.config.hasLora()) _addLora(m.config.lora);
      default:
        break; // The security part holds keys: not kept on purpose.
    }
  }

  void _addLora(Config_LoRaConfig c) {
    region = c.region.name;
    preset = c.usePreset ? c.modemPreset.name : null;
    slot = c.channelNum;
    transmits = c.txEnabled;
    if (c.hopLimit > 0) hopLimit = c.hopLimit;
  }

  void _addNode(NodeInfo n) {
    final hasBattery =
        n.hasDeviceMetrics() && n.deviceMetrics.hasBatteryLevel();
    nodes[n.num] = Peer(
      n.num,
      name: n.user.longName,
      lastHeard: timeOf(n.lastHeard),
      battery: hasBattery ? n.deviceMetrics.batteryLevel : null,
      hasKey: n.user.publicKey.length == 32,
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
        case PortNum.NODEINFO_APP:
          final u = User.fromBuffer(p.decoded.payload);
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
