import 'package:flutter/widgets.dart';

import '../../data/waypoint.dart';
import 'compass.dart';
import 'geo.dart';
import 'map_kind.dart';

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
  const Pin(this.id, this.at, {required this.name, required this.kind});
  Pin.of(Waypoint w)
    : this(w.id, Spot(w.lat, w.lon), name: w.name, kind: w.kind);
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
    this.frame,
    required this.shown,
    required this.showOwn,
    this.turning = false,
    this.onStopped,
    this.onCompass,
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

  /// Shows a square in the middle with sides of this many metres.
  final double? frame;

  /// The map is on the screen.
  final bool shown;

  /// The phone may be asked for its own place, and the map is on the screen.
  final bool showOwn;

  /// The map follows the own place and turns with the phone.
  final bool turning;

  /// Somebody moved the map while it was [turning].
  final VoidCallback? onStopped;
  final void Function(CompassState compass)? onCompass;
  final MapMover mover;
  final void Function(int num) onMark;
  final void Function(int id)? onPin;

  /// Somebody pressed this place for a while.
  final void Function(Spot at)? onHold;
  final VoidCallback onGround;

  /// Null when the own place is not known any more.
  final void Function(Spot? at) onOwn;

  /// While the map is [turning], also in between.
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
  void Function(MapCamera camera)? onGoNorth;

  /// Direction and tilt stay as they are.
  void go(MapCamera camera) => onGo?.call(camera);
  void north() => onNorth?.call();
  void goNorth(MapCamera camera) => onGoNorth?.call(camera);
}
