import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/karida_colors.dart';
import '../geo.dart';
import 'track_shape.dart';

/// Tracks on the real map, a dotted line where nothing was recorded. The map
/// lays them over the mountains in 3D.
List<Layer> trackLayers(List<TrackShape> tracks) {
  if (tracks.isEmpty) return const [];
  final all = [for (final t in tracks) _features[t] ??= _Features(t)];
  return [
    for (final (i, f) in all.indexed) ...[
      PolylineLayer(
        id: 'mesh-track-$i-gaps',
        polylines: f.gaps,
        color: const .literal(Color(0xFF5B6478)),
        width: const .literal(3),
        dashArray: const .literal([1, 2]),
      ),
      PolylineLayer(
        id: 'mesh-track-$i-edge',
        polylines: f.parts,
        color: const .literal(Color(0xFFFFFFFF)),
        width: const .literal(8),
      ),
      PolylineLayer(
        id: 'mesh-track-$i-line',
        polylines: f.parts,
        color: const .literal(KaridaLightColors.action),
        width: const .literal(5),
      ),
    ],
  ];
}

/// The map package compares the lists themselves, and sends a line to the map
/// again when it gets a new list. So each track keeps its own.
final _features = Expando<_Features>();

class _Features {
  _Features(TrackShape t)
    : parts = [for (final p in t.parts) _line(p)],
      gaps = [for (final g in t.gaps) _line(g)];
  final List<Feature<LineString>> parts, gaps;

  /// A line needs two points.
  static Feature<LineString> _line(List<Spot> spots) => Feature(
    geometry: LineString.from([
      for (final s in [...spots, if (spots.length == 1) spots.first])
        Geographic(lon: s.lon, lat: s.lat),
    ]),
  );
}
