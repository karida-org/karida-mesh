import 'package:flutter/widgets.dart';

import 'geo.dart';
import 'map_kind.dart';

/// A person on the map.
class Mark {
  const Mark(
    this.num,
    this.at, {
    required this.letter,
    required this.text,
    required this.old,
  });
  final int num;
  final Spot at;
  final String letter;

  /// The name and how old the position is.
  final String text;

  /// Too old to rely on. Shown pale.
  final bool old;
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
    required this.area,
    required this.shown,
    required this.showOwn,
    required this.plainOwn,
    required this.onPlainOwn,
    required this.mover,
    required this.onMark,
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

  /// The circle around a rough position.
  final List<Spot>? area;

  /// The map is on the screen.
  final bool shown;

  /// The phone may be asked for its own place, and the map is on the screen.
  final bool showOwn;

  /// Android: without the help of Google, because the user said no to it.
  final bool plainOwn;
  final VoidCallback onPlainOwn;
  final MapMover mover;
  final void Function(int num) onMark;
  final VoidCallback onGround;
  final void Function(Spot at) onOwn;
  final void Function(MapCamera camera) onMoved;
  final VoidCallback onFailed;

  /// The phone is online again, so the map can be loaded now.
  final VoidCallback onAgain;

  String get style => empty ? emptyStyle : styleOf(kind, language);
}

typedef MapBuilder = Widget Function(MapInput input);

/// Moves the map. The map connects itself.
class MapMover {
  void Function(MapCamera camera)? onGo;
  VoidCallback? onNorth;

  /// Direction and tilt stay as they are.
  void go(MapCamera camera) => onGo?.call(camera);
  void north() => onNorth?.call();
}
