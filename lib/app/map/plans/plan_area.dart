import 'dart:math';

import '../geo.dart';
import '../saved_areas.dart';

/// The square map that belongs to a plan, and what is saved of it.
class PlanArea {
  PlanArea(this.spots) : assert(spots.isNotEmpty) {
    final lats = spots.map((s) => s.lat), lons = spots.map((s) => s.lon);
    final south = lats.reduce(min), north = lats.reduce(max);
    final west = lons.reduce(min), east = lons.reduce(max);
    centre = Spot((south + north) / 2, (west + east) / 2);
    // Wider on the side that is closer to the equator.
    final wide = south.abs() < north.abs() ? south : north;
    final longest = max(
      distance(Spot(south, west), Spot(north, west)),
      distance(Spot(wide, west), Spot(wide, east)),
    );
    km = max(smallest, (longest / 1000 + 2 * margin).ceilToDouble());
  }

  /// In the map page somebody can choose 5 to 20 km.
  static const smallest = 5.0, largest = 20.0, margin = 1.0;

  final List<Spot> spots;
  late final Spot centre;

  /// How long each side is.
  late final double km;
  bool get isLarge => km > largest;

  bool _covers(AreaPlan a) =>
      spots.every((s) => inSquare(s, a.centre, a.km * 1000));

  /// The saved map that holds all of the plan. One that is ready counts more
  /// than one that is being saved, and that more than one that was stopped.
  SavedArea? find(SavedAreas areas) {
    SavedArea? best;
    int rank(SavedArea a) => a.ready ? 2 : (a.running ? 1 : 0);
    for (final a in areas.all) {
      if (a.state == AreaState.deleting || !_covers(a.plan)) continue;
      if (best == null || rank(a) > rank(best)) best = a;
    }
    return best;
  }

  /// Each spot is in a map that is ready, in one or in several.
  bool isSaved(SavedAreas areas) {
    final ready = [
      for (final a in areas.all)
        if (a.ready) a.plan,
    ];
    return spots.every(
      (s) => ready.any((a) => inSquare(s, a.centre, a.km * 1000)),
    );
  }

  AreaPlan plan(String name) {
    final made = DateTime.now();
    return AreaPlan(
      key: '${made.microsecondsSinceEpoch}',
      name: name,
      centre: centre,
      km: km,
      made: made,
    );
  }
}
