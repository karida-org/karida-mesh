import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../proto/meshtastic/mesh.pb.dart' hide Waypoint;
import '../proto/meshtastic/mesh.pb.dart' as mesh show Waypoint;
import '../proto/meshtastic/portnums.pbenum.dart';
import '../radio/radio_session.dart';
import '../radio/radio_snapshot.dart';
import 'mesh_store.dart';
import 'message.dart';
import 'team_waypoint.dart';

/// Turns packets of one device into messages, and messages into packets.
class Messenger {
  Messenger(
    this.session,
    this.store,
    this.onChange, {
    this.onReceived,
    this.onEndUnheard,
  }) {
    _subs = [
      session.packetStream.listen(_onPacket),
      session.queueStream.listen(_onQueue),
    ];
  }

  static const _everybody = 0xffffffff;

  /// A little less than what fits into one packet (233 bytes).
  static const maxBytes = 200;

  final RadioSession session;
  final MeshStore store;
  final VoidCallback onChange;

  /// Called once for each new message in a conversation, not for those of
  /// blocked people.
  final void Function(String talk)? onReceived;

  /// Nobody was heard when this waypoint was deleted for the team.
  final void Function(TeamWaypoint w)? onEndUnheard;

  /// Deletions on their way, by the number of the packet.
  final _ending = <int, TeamWaypoint>{};
  late final List<StreamSubscription<Object?>> _subs;
  final _random = Random.secure();

  RadioSnapshot? get _data => session.snapshot;

  Future<void> sendToTeam(String text) =>
      _send(text, _everybody, Talk.channel(_data!.main!.id));

  /// Only if the device has their key. Without a key the firmware would send it so that
  /// everybody in the channel can read it.
  Future<void> sendToPerson(Peer peer, String text) {
    // Only what the device says now counts, not what the phone remembers.
    if (_data!.nodes[peer.num]?.hasKey != true) {
      throw StateError('No key for this person');
    }
    return _send(text, peer.num, Talk.person(_data!.nodeNum!, peer.num));
  }

  /// New, or changed: with the same number it takes the place of the old one.
  Future<void> sendWaypoint(TeamWaypoint w) {
    if (w.talk != Talk.channel(_data!.main!.id)) {
      throw StateError('Another team');
    }
    store.teamWaypoints.save(w);
    return _send(w.text, _everybody, w.talk, waypoint: w);
  }

  /// Deletes it for everybody the radio reaches. Fails if our device does not
  /// take the message.
  Future<void> endWaypoint(TeamWaypoint w) async {
    if (w.talk != Talk.channel(_data!.main!.id)) {
      throw StateError('Another team');
    }
    final number = _newNumber();
    _remember(number);
    _ending[number] = w;
    final again = store.teamWaypoints.isEnding(w);
    store.teamWaypoints.setEnding(w, ending: true);
    try {
      await session.send(
        _packet(
          to: _everybody,
          number: number,
          port: PortNum.WAYPOINT_APP,
          payload: w.message(over: true).writeToBuffer(),
        ),
      );
    } catch (_) {
      _ending.remove(number);
      // An earlier try may have reached the team, so it does not come back.
      if (!again) store.teamWaypoints.setEnding(w, ending: false);
      rethrow;
    }
  }

  /// Another device of the user may hear a waypoint of ours, and give it to
  /// the phone later. Then it is not new.
  void _remember(int number) =>
      store.teamWaypoints.isNew(from: _data!.nodeNum!, packetId: number);

  /// For packets and waypoints. Never 0.
  int _newNumber() => 1 + _random.nextInt(0x7ffffffe);

  MeshPacket _packet({
    required int to,
    required int number,
    required PortNum port,
    required List<int> payload,
  }) => MeshPacket(
    to: to,
    channel: _data!.main!.index,
    id: number,
    wantAck: true,
    hopLimit: _data!.hopLimit,
    decoded: Data(portnum: port, payload: payload),
  );

  Future<void> _send(
    String text,
    int to,
    String talk, {
    TeamWaypoint? waypoint,
  }) async {
    final payload = waypoint?.message().writeToBuffer() ?? utf8.encode(text);
    if (payload.isEmpty || payload.length > maxBytes) {
      throw ArgumentError('The text is empty or too long');
    }
    final own = _data!.nodeNum!;
    final number = _newNumber();
    if (waypoint != null) _remember(number);
    store.addMessage(
      Message(
        id: 0,
        packetId: number,
        talk: talk,
        from: own,
        text: text,
        time: DateTime.now(),
        delivery: Delivery.sending,
        waypoint: waypoint?.id,
      ),
    );
    onChange();
    try {
      await session.send(
        _packet(
          to: to,
          number: number,
          port: waypoint == null
              ? PortNum.TEXT_MESSAGE_APP
              : PortNum.WAYPOINT_APP,
          payload: payload,
        ),
      );
      _raise(own, number, Delivery.sent);
    } catch (_) {
      _raise(own, number, Delivery.failed);
    }
  }

  void _onQueue(QueueStatus q) {
    final own = _data?.nodeNum;
    if (own == null || q.meshPacketId == 0) return;
    if (q.res != 0) _endAnswered(q.meshPacketId, heard: false);
    _raise(own, q.meshPacketId, q.res == 0 ? Delivery.sent : Delivery.failed);
  }

  void _onPacket(MeshPacket p) {
    final data = _data!;
    // Name, battery or last contact of the sender may be new.
    if (data.nodes[p.from] case final peer?) {
      final known = store.peers(data.nodeNum!)[p.from];
      store.savePeer(data.nodeNum!, peer.after(known));
    }
    switch (p.decoded.portnum) {
      case PortNum.TEXT_MESSAGE_APP:
        _onText(p, data);
      case PortNum.WAYPOINT_APP:
        _onWaypoint(p, data);
      case PortNum.ROUTING_APP:
        _onRouting(p, data.nodeNum!);
      default:
        break;
    }
    onChange();
  }

  void _onText(MeshPacket p, RadioSnapshot data) {
    if (p.decoded.emoji != 0) return; // A reaction, not a message.
    final own = data.nodeNum!;
    final String talk;
    if (p.to == _everybody) {
      final team = _teamOf(p, data);
      if (team == null) return;
      talk = team;
    } else if (p.to == own) {
      talk = Talk.person(own, p.from);
    } else {
      return;
    }
    final isNew = store.addMessage(
      Message(
        id: 0,
        packetId: p.id,
        talk: talk,
        from: p.from,
        text: utf8.decode(p.decoded.payload, allowMalformed: true),
        time: RadioSnapshot.timeOf(p.rxTime) ?? DateTime.now(),
      ),
    );
    if (isNew && !store.blocked.has(p.from)) onReceived?.call(talk);
  }

  /// The conversation of the team this was sent to.
  String? _teamOf(MeshPacket p, RadioSnapshot data) {
    // We do not know which channel this is. Better none than the wrong team.
    if (session.changing && !(session.mainStays && p.channel == 0)) return null;
    final channel = data.channels[p.channel];
    return channel == null ? null : Talk.channel(channel.id);
  }

  /// New, changed or deleted. Only the first two are worth a message.
  void _onWaypoint(MeshPacket p, RadioSnapshot data) {
    if (p.to != _everybody || p.from == data.nodeNum) return;
    final talk = _teamOf(p, data);
    if (talk == null) return;
    final mesh.Waypoint sent;
    try {
      sent = mesh.Waypoint.fromBuffer(p.decoded.payload);
    } catch (_) {
      return;
    }
    if (!store.teamWaypoints.isNew(from: p.from, packetId: p.id)) return;
    final time = RadioSnapshot.timeOf(p.rxTime) ?? DateTime.now();
    final w = store.teamWaypoints.receive(
      sent,
      talk: talk,
      from: p.from,
      time: time,
    );
    if (w == null) return;
    final isNew = store.addMessage(
      Message(
        id: 0,
        packetId: p.id,
        talk: talk,
        from: p.from,
        text: w.text,
        time: time,
        waypoint: w.id,
      ),
    );
    if (isNew && !store.blocked.has(p.from)) onReceived?.call(talk);
  }

  void _onRouting(MeshPacket p, int own) {
    final Routing routing;
    try {
      routing = Routing.fromBuffer(p.decoded.payload);
    } catch (_) {
      return;
    }
    if (!routing.hasErrorReason()) return;
    _endAnswered(
      p.decoded.requestId,
      heard: routing.errorReason == Routing_Error.NONE,
    );
    final m = store.sentMessage(own, p.decoded.requestId);
    if (m == null) return;
    if (routing.errorReason != Routing_Error.NONE) {
      _raise(own, m.packetId, Delivery.failed);
    } else if (m.talk.startsWith('c:')) {
      _raise(own, m.packetId, Delivery.passedOn);
    } else if (m.talk == Talk.person(own, p.from)) {
      // Only the person's own device can say this, not one on the way.
      _raise(own, m.packetId, Delivery.received);
    }
  }

  /// The radio has not answered yet.
  bool isEnding(TeamWaypoint w) =>
      _ending.values.any((x) => x.talk == w.talk && x.id == w.id);

  void _endAnswered(int number, {required bool heard}) {
    final w = _ending.remove(number);
    if (w == null) return;
    heard ? store.teamWaypoints.remove(w) : onEndUnheard?.call(w);
  }

  /// Reports can come in any order, so a message never goes back a step. A
  /// late confirmation does correct "failed".
  void _raise(int own, int number, Delivery next) {
    final m = store.sentMessage(own, number);
    if (m == null) return;
    final now = m.delivery!;
    final confirmed = now == Delivery.passedOn || now == Delivery.received;
    final ok = switch (next) {
      Delivery.sending => false,
      Delivery.sent => now == Delivery.sending,
      Delivery.failed => !confirmed,
      Delivery.passedOn || Delivery.received => true,
    };
    if (!ok) return;
    store.setDelivery(m.id, next);
    onChange();
  }

  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
  }
}
