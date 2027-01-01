import 'package:flutter/widgets.dart';

import '../../data/plan.dart';
import '../../data/team_waypoint.dart';
import '../../data/waypoint.dart';
import 'geo.dart';
import 'map_kind.dart';
import 'tracks/track_shape.dart';

/// A person on the map.
class Mark {
  const Mark(
    this.num,
    this.at, {
    required this.letter,
    required this.name,
    required this.age,
    required this.old,
  });
  final int num;
  final Spot at;
  final String letter;

  final String name;

  /// How old the position is, if that is known.
  final String? age;
  String get text => [name, ?age].join(' ');

  /// Too old to rely on. Shown pale.
  final bool old;
}

/// A waypoint on the map.
class Pin {
  const Pin(
    this.id,
    this.at, {
    required this.name,
    required this.kind,
    this.team = false,
    this.plan = false,
    this.spoken,
  });

  /// One of ours. [team]: it was sent.
  Pin.of(Waypoint w, {bool team = false})
    : this(w.id, Spot(w.lat, w.lon), name: w.name, kind: w.kind, team: team);

  /// From somebody else.
  Pin.ofTeam(TeamWaypoint w)
    : this(
        teamId(w.id),
        Spot(w.lat, w.lon),
        name: w.name,
        kind: w.kind,
        team: true,
      );

  /// The point of the plan on the map with this place in its list.
  Pin.ofPlan(int place, PlanPoint p, {bool team = false})
    : this(
        planId(place),
        Spot(p.lat, p.lon),
        name: p.name,
        kind: p.kind,
        team: team,
        plan: true,
      );

  /// Far below those from others.
  static int planId(int place) => -0x10000000000 - place;

  /// Those from others are below 0, so that no two pins have the same number.
  static int teamId(int id) => -id;

  /// The team has it too.
  final bool team;

  /// From a plan of the user.
  final bool plan;

  /// For a screen reader, if the name alone is not enough.
  final String? spoken;
  final int id;
  final Spot at;

  /// Empty: the word of the icon is shown. Null: nothing.
  final String? name;
  final WaypointKind kind;
}

/// Everything the map has to show and to report. The map itself is made by the
/// phone and not by Flutter, so tests use a simple one instead.
class MapInput {
  const MapInput({
    required this.kind,
    required this.names,
    required this.threeD,
    required this.language,
    required this.empty,
    required this.start,
    required this.marks,
    required this.selected,
    this.pins = const [],
    this.selectedPin,
    this.found,
    required this.area,
    this.saved = const [],
    this.tracks = const [],
    this.plan,
    this.frame,
    required this.shown,
    required this.showOwn,
    required this.mover,
    required this.onMark,
    this.onPin,
    this.onHold,
    required this.onGround,
    required this.onOwn,
    required this.onMoved,
    required this.onFailed,
    required this.onAgain,
  });
  final MapKind kind;
  final bool names;

  /// Tilted, with mountains, and it can be turned.
  final bool threeD;
  final String language;

  /// The map could not be loaded: only show the people.
  final bool empty;
  final MapCamera start;
  final List<Mark> marks;
  final int? selected;

  /// Waypoints, the newest first.
  final List<Pin> pins;
  final int? selectedPin;

  /// The place somebody searched for, with its name.
  final (Spot, String)? found;

  /// The circle around a rough position.
  final List<Spot>? area;

  /// The corners of the areas that are on the phone.
  final List<List<Spot>> saved;

  /// Ways that were or are being recorded.
  final List<TrackShape> tracks;

  /// Its lines and areas. The points are in [pins].
  final Plan? plan;

  /// Shows a square in the middle with sides of this many metres.
  final double? frame;

  /// The map is on the screen.
  final bool shown;

  /// The phone may be asked for its own place, and the map is on the screen.
  final bool showOwn;
  final MapMover mover;
  final void Function(int num) onMark;
  final void Function(int id)? onPin;

  /// Somebody pressed this place for a while.
  final void Function(Spot at)? onHold;
  final VoidCallback onGround;

  /// Null when the own place is not known any more.
  final void Function(Spot? at) onOwn;

  final void Function(MapCamera camera) onMoved;
  final VoidCallback onFailed;

  /// Worth another try: the phone is online again, for example.
  final VoidCallback onAgain;

  String get style => empty ? emptyStyle : styleOf(kind, language);
}

typedef MapBuilder = Widget Function(MapInput input);

/// Moves the map. The map connects itself.
class MapMover {
  void Function(MapCamera camera)? onGo;

  /// Where the map is at this moment, also while it moves.
  MapCamera? Function()? now;
  VoidCallback? onNorth;

  /// Direction and tilt stay as they are.
  void go(MapCamera camera) => onGo?.call(camera);
  void north() => onNorth?.call();
}
