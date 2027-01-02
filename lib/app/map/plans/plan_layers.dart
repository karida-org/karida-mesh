import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/plan.dart';
import '../../../theme/karida_colors.dart';

/// The same colours as in Karida Cloud.
extension PlanColorView on PlanColor {
  Color get color => switch (this) {
    PlanColor.pink => const Color(0xFFD81B60),
    PlanColor.orange => const Color(0xFFEF6C00),
    PlanColor.blue => const Color(0xFF1565C0),
    PlanColor.purple => const Color(0xFF7B1FA2),
    PlanColor.black => const Color(0xFF212121),
  };
}

/// Lines and areas of a plan on the real map. Areas lie below the lines.
List<Layer> planLayers(Plan? plan) {
  if (plan == null) return const [];
  final f = _features[plan] ??= _Features(plan);
  return [
    for (final MapEntry(key: color, value: areas) in f.areas.entries)
      PolygonLayer(
        id: 'mesh-plan-${color.name}-fill',
        polygons: areas,
        color: .literal(color.color),
        opacity: const .literal(0.18),
        outlineColor: const .literal(Color(0x00000000)),
      ),
    for (final MapEntry(key: color, value: edges) in f.edges.entries)
      PolylineLayer(
        id: 'mesh-plan-${color.name}-edge',
        polylines: edges,
        color: .literal(color.color),
        width: const .literal(2.5),
      ),
    if (f.lines.isNotEmpty)
      PolylineLayer(
        id: 'mesh-plan-paper',
        polylines: f.allLines,
        color: const .literal(KaridaLightColors.surface),
        width: const .literal(7),
      ),
    for (final MapEntry(key: color, value: lines) in f.lines.entries)
      PolylineLayer(
        id: 'mesh-plan-${color.name}-line',
        polylines: lines,
        color: .literal(color.color),
        width: const .literal(4),
      ),
  ];
}

/// The map package compares the lists themselves, so each plan keeps its own.
final _features = Expando<_Features>();

class _Features {
  _Features(Plan plan) {
    for (final s in plan.shapes) {
      final way = [for (final x in s.way) Geographic(lon: x.lon, lat: x.lat)];
      final line = Feature(geometry: LineString.from(way));
      if (s.closed) {
        (areas[s.color] ??= []).add(Feature(geometry: Polygon.from([way])));
        (edges[s.color] ??= []).add(line);
      } else {
        (lines[s.color] ??= []).add(line);
        allLines.add(line);
      }
    }
  }
  final areas = <PlanColor, List<Feature<Polygon>>>{};
  final edges = <PlanColor, List<Feature<LineString>>>{};
  final lines = <PlanColor, List<Feature<LineString>>>{};
  final allLines = <Feature<LineString>>[];
}
