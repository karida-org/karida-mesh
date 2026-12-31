import '../proto/meshtastic/mesh.pb.dart' as mesh;
import 'waypoint.dart';

/// A waypoint from somebody in the team, as it came over the radio. Never gets
/// into the log.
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

  bool isOver(DateTime now) => until != null && !until!.isAfter(now);

  /// Without a place, for lists of messages and notifications.
  String get text => '${kind.emoji} $name'.trim();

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
  static DateTime? endOf(mesh.Waypoint w) =>
      w.expire == 0 || w.expire >= 0x7fffffff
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
    WaypointKind.car => 0x1f697,
    WaypointKind.water => 0x1f4a7,
    WaypointKind.danger => 0x26a0,
    WaypointKind.hut => 0x1f3e0,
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
  WaypointKind.hut: '🏠🏡🛖🏚⛺🏕🛏',
  WaypointKind.animal: '🐾🦌🐗🐻🐒🦊🐇🦆🐕',
};

WaypointKind kindOfEmoji(int rune) =>
    WaypointKind.values.where((k) => k.rune == rune).firstOrNull ??
    _others.entries
        .where((e) => e.value.runes.contains(rune))
        .firstOrNull
        ?.key ??
    WaypointKind.place;
