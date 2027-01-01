import 'dart:convert';

import 'package:characters/characters.dart';

import '../proto/meshtastic/mesh.pb.dart' as mesh;
import 'waypoint.dart';

/// A waypoint of the team, as it went over the radio. From somebody else, or
/// one of ours that we have sent. Never gets into the log.
class TeamWaypoint {
  const TeamWaypoint({
    required this.talk,
    required this.id,
    required this.lat,
    required this.lon,
    required this.name,
    required this.note,
    required this.kind,
    required this.from,
    required this.time,
    this.lockedTo = 0,
    this.until,
    this.hidden = false,
    this.own,
  });

  /// The team, see [Talk]. The same number can exist in two teams.
  final String talk;

  /// Chosen by the app that made it. Never 0.
  final int id;
  final double lat, lon;
  final String name, note;
  final WaypointKind kind;

  /// Who set it or changed it last, and when that came.
  final int from;
  final DateTime time;

  /// The only device that may change it, or 0: everybody may.
  final int lockedTo;

  /// Null: no end.
  final DateTime? until;

  /// Only on this phone, and only on the map.
  final bool hidden;

  /// Ours: the number of the waypoint on this phone that was sent. Below 0: a
  /// point of a plan, see `PlanStore`.
  final int? own;

  bool isOver(DateTime now) => until != null && !until!.isAfter(now);

  /// Without a place, for lists of messages and notifications.
  String get text => '${kind.emoji} $name'.trim();

  /// What fits into the message, in bytes. The devices cut off the rest.
  static const maxName = 29, maxNote = 99;

  /// One of ours for the team. Only [from] may change it later.
  TeamWaypoint.ours(
    Waypoint w, {
    required this.talk,
    required this.id,
    required this.from,
    required this.time,
    required this.until,
  }) : own = w.id,
       lat = _whole(w.lat) / 1e7,
       lon = _whole(w.lon) / 1e7,
       name = fitting(w.name, maxName),
       note = fitting(w.note, maxNote),
       kind = w.kind,
       lockedTo = from,
       hidden = false;

  static int _whole(double degrees) => (degrees * 1e7).round();

  /// The beginning of [text] that fits. Never half a character.
  static String fitting(String text, int bytes) {
    final all = text.trim();
    if (utf8.encode(all).length <= bytes) return all;
    var left = bytes;
    return all.characters
        .takeWhile((c) => (left -= utf8.encode(c).length) >= 0)
        .string
        .trim();
  }

  bool get isOfPlan => own != null && own! < 0;

  /// The team sees it at another place than [w].
  bool isElsewhere(Waypoint w) =>
      _whole(lat) != _whole(w.lat) || _whole(lon) != _whole(w.lon);

  /// The team sees something else than what is on this phone now.
  bool differs(Waypoint w) =>
      isElsewhere(w) ||
      kind != w.kind ||
      name != fitting(w.name, maxName) ||
      note != fitting(w.note, maxNote);

  /// The message for the radio. [over]: delete it for everybody.
  mesh.Waypoint message({bool over = false}) => mesh.Waypoint(
    id: id,
    latitudeI: _whole(lat),
    longitudeI: _whole(lon),
    name: name,
    description: note,
    icon: kind.rune,
    lockedTo: lockedTo,
    // Some devices take 0 for "has ended".
    expire: over
        ? 1
        : until == null
        ? _never
        : until!.millisecondsSinceEpoch ~/ 1000,
  );
  static const _never = 0x7fffffff;

  /// Null if there is no usable place.
  static TeamWaypoint? of(
    mesh.Waypoint w, {
    required String talk,
    required int from,
    required DateTime time,
  }) {
    final y = w.latitudeI, x = w.longitudeI;
    if (w.id == 0 || (y == 0 && x == 0)) return null;
    if (y.abs() > 900000000 || x.abs() > 1800000000) return null;
    return TeamWaypoint(
      talk: talk,
      id: w.id,
      lat: y / 1e7,
      lon: x / 1e7,
      name: _oneLine(w.name),
      note: w.description.trim(),
      kind: kindOfEmoji(w.icon),
      from: from,
      time: time,
      lockedTo: w.lockedTo,
      until: endOf(w),
    );
  }

  /// Without an end the apps send nothing, or the largest number there is.
  static DateTime? endOf(mesh.Waypoint w) => w.expire == 0 || w.expire >= _never
      ? null
      : DateTime.fromMillisecondsSinceEpoch(w.expire * 1000);

  static String _oneLine(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  String toString() => 'TeamWaypoint';
}

/// The icon in the message is one emoji. The official apps show it as it is.
extension WaypointEmoji on WaypointKind {
  int get rune => switch (this) {
    WaypointKind.place => 0x1f4cd,
    WaypointKind.meeting => 0x1f6a9,
    WaypointKind.car => 0x1f17f,
    WaypointKind.hut => 0x1f3e0,
    WaypointKind.camp => 0x26fa,
    WaypointKind.water => 0x1f4a7,
    WaypointKind.toilet => 0x1f6bb,
    WaypointKind.summit => 0x26f0,
    WaypointKind.view => 0x1f4f7,
    WaypointKind.danger => 0x26a0,
    WaypointKind.trap => 0x1faa4,
    WaypointKind.animal => 0x1f43e,
  };
  String get emoji => String.fromCharCode(rune);
}

/// What people in other apps may choose for the same thing.
const _others = {
  WaypointKind.meeting: '🏁🚩🏳🏴🤝',
  WaypointKind.car: '🚗🚙🚐🚚🛻🅿',
  WaypointKind.water: '💧💦🚰🌊🏞',
  WaypointKind.danger: '⚠🚨⛔🚫☠💀🔥',
  WaypointKind.hut: '🏠🏡🛖🏚🛏',
  WaypointKind.camp: '⛺🏕',
  WaypointKind.toilet: '🚻🚽🚹🚺🚾',
  WaypointKind.summit: '⛰🏔🗻',
  WaypointKind.view: '📷📸👀🔭',
  WaypointKind.animal: '🐾🦌🐗🐻🐒🦊🐇🦆🐕',
};

WaypointKind kindOfEmoji(int rune) =>
    WaypointKind.values.where((k) => k.rune == rune).firstOrNull ??
    _others.entries
        .where((e) => e.value.runes.contains(rune))
        .firstOrNull
        ?.key ??
    WaypointKind.place;
