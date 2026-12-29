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

  /// Two marks with the same look need only one picture.
  (String, String, bool) get look => (letter, text, old);
}

/// Everything the map has to show and to report. The map itself is made by the
/// phone and not by Flutter, so tests use a simple one instead.
class MapInput {
  const MapInput({
    required this.kind,
    required this.names,
    required this.language,
    required this.empty,
    required this.start,
    required this.marks,
    required this.selected,
    required this.area,
    required this.showOwn,
    required this.mover,
    required this.onMark,
    required this.onGround,
    required this.onOwn,
    required this.onMoved,
    required this.onFailed,
  });
  final MapKind kind;
  final bool names;
  final String language;

  /// The map could not be loaded: only show the people.
  final bool empty;
  final MapCamera start;
  final List<Mark> marks;
  final int? selected;

  /// The circle around a rough position.
  final List<Spot>? area;

  /// The phone may be asked for its own place, and the map is on the screen.
  final bool showOwn;
  final MapMover mover;
  final void Function(int num) onMark;
  final VoidCallback onGround;
  final void Function(Spot at) onOwn;
  final void Function(MapCamera camera) onMoved;
  final VoidCallback onFailed;

  String get style => empty ? emptyStyle : styleOf(kind, language);
}

typedef MapBuilder = Widget Function(MapInput input);

/// Moves the map. The map connects itself to [onGo].
class MapMover {
  void Function(MapCamera camera)? onGo;
  void go(MapCamera camera) => onGo?.call(camera);
}
