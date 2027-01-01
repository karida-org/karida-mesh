import 'dart:convert';

import 'waypoint.dart';

/// A point of a plan. [id] stays the same when the point is changed.
class PlanPoint {
  const PlanPoint(
    this.id, {
    required this.lat,
    required this.lon,
    required this.name,
    required this.note,
    required this.kind,
  });
  final String id;
  final double lat, lon;

  /// Empty: the word of the icon is shown.
  final String name, note;
  final WaypointKind kind;
}

enum PlanColor { pink, orange, blue, purple, black }

/// A line, or an area if it is [closed].
class PlanShape {
  const PlanShape(this.way, {required this.color, required this.closed});
  final List<({double lat, double lon})> way;
  final PlanColor color;
  final bool closed;
}

/// A trip somebody has drawn in Karida Cloud. The app only shows it. Never
/// gets into the log.
class Plan {
  Plan({
    required this.id,
    required this.name,
    required this.note,
    required this.day,
    required this.revision,
    required this.content,
  });

  /// A row of the table in Karida Cloud.
  factory Plan.of(Map<String, dynamic> row) => switch (row) {
    {
      'id': final String id,
      'name': final String name,
      'note': final String note,
      'planned_on': final String? day,
      'revision': final int revision,
      'content': final Map<String, dynamic> content,
    } =>
      Plan(
        id: id,
        name: name,
        note: note,
        day: day,
        revision: revision,
        content: jsonEncode(content),
      ),
    _ => throw const FormatException('Plan'),
  };

  final String id, name, note;

  /// Like 2027-01-16. A day, without a time zone.
  final String? day;

  /// Grows with every change.
  final int revision;

  /// The drawing as GeoJSON.
  final String content;

  List<PlanPoint> get points => _drawn.points;
  List<PlanShape> get shapes => _drawn.shapes;

  /// Read only when somebody looks at it: all plans together can have several
  /// MB, and the app also starts without a screen.
  late final _drawn = _Drawing(content);

  bool get isEmpty => points.isEmpty && shapes.isEmpty;
  late final DateTime? date = switch (DateTime.tryParse(day ?? '')) {
    null => null,
    final d => DateTime(d.year, d.month, d.day),
  };

  PlanPoint? point(String? id) => points.where((p) => p.id == id).firstOrNull;

  @override
  String toString() => 'Plan';
}

class _Drawing {
  _Drawing(String content) {
    final entries = switch (jsonDecode(content)) {
      {'features': final List<Object?> all} => all,
      _ => const <Object?>[],
    };
    final ids = <String>{};
    for (final e in entries) {
      _add(e, ids);
    }
  }
  final points = <PlanPoint>[];
  final shapes = <PlanShape>[];

  /// What this version does not know is left out.
  void _add(Object? e, Set<String> ids) {
    if (e
        case {
          'id': final String id,
          'geometry': {
            'type': final String type,
            'coordinates': final Object at,
          },
        }
        when id.isNotEmpty && !ids.contains(id)) {
      final saved = switch (e['properties']) {
        final Map<String, dynamic> p => p,
        _ => const <String, dynamic>{},
      };
      switch (type) {
        case 'Point':
          final spot = _spot(at);
          if (spot == null) return;
          points.add(
            PlanPoint(
              id,
              lat: spot.lat,
              lon: spot.lon,
              name: _text(saved['name']),
              note: _text(saved['description']),
              kind: _kind(saved['symbol']),
            ),
          );
        case 'LineString':
          if (!_shape(at, saved, closed: false)) return;
        case 'Polygon':
          // Areas have no holes.
          if (at is! List || at.length != 1) return;
          if (!_shape(at.first, saved, closed: true)) return;
        default:
          return;
      }
      ids.add(id);
    }
  }

  bool _shape(Object? at, Map<String, dynamic> saved, {required bool closed}) {
    if (at is! List) return false;
    final way = [for (final x in at) ?_spot(x)];
    if (way.length != at.length || way.length < (closed ? 4 : 2)) return false;
    shapes.add(
      PlanShape(
        way,
        color: PlanColor.values.asNameMap()[saved['color']] ?? PlanColor.pink,
        closed: closed,
      ),
    );
    return true;
  }

  static String _text(Object? o) => o is String ? o.trim() : '';

  /// The longitude comes first.
  static ({double lat, double lon})? _spot(Object? at) => switch (at) {
    [final num lon, final num lat, ...]
        when lon.abs() <= 180 && lat.abs() <= 90 =>
      (lat: lat.toDouble(), lon: lon.toDouble()),
    _ => null,
  };

  /// Two icons have other names in Karida Cloud.
  static WaypointKind _kind(Object? symbol) => symbol == 'parking'
      ? WaypointKind.car
      : WaypointKind.values.asNameMap()[symbol] ?? WaypointKind.place;
}
