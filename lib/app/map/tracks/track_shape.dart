import '../../../data/track.dart';
import '../geo.dart';

/// A track as the map draws it. It never changes, a longer one is a new one.
class TrackShape {
  TrackShape(Iterable<List<Spot>> parts)
    : parts = [for (final p in parts) List.unmodifiable(p)];

  factory TrackShape.of(List<TrackPoint> points) {
    final parts = <List<Spot>>[];
    int? part;
    for (final p in points) {
      if (p.part != part) parts.add([]);
      part = p.part;
      parts.last.add(Spot(p.lat, p.lon, accuracy: p.accuracy));
    }
    return TrackShape(parts);
  }

  final List<List<Spot>> parts;

  /// From the end of each part to the beginning of the next one: nothing was
  /// recorded there.
  late final List<List<Spot>> gaps = [
    for (var i = 1; i < parts.length; i++) [parts[i - 1].last, parts[i].first],
  ];

  late final List<Spot> all = [for (final p in parts) ...p];
}
