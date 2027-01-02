import 'dart:math';

/// A point on the map.
class Spot {
  const Spot(this.lat, this.lon, {this.accuracy = 0});
  final double lat, lon;

  /// How many metres it can be wrong, as far as that is known.
  final double accuracy;
}

/// What the map shows. [bearing] is the direction at the top, and [pitch]
/// how much the map is tilted. Both are 0 without 3D.
class MapCamera {
  const MapCamera(this.at, this.zoom, {this.bearing = 0, this.pitch = 0});
  final Spot at;
  final double zoom, bearing, pitch;

  /// How much the map is tilted when 3D begins.
  static const tilt = 60.0;

  /// All of Japan, as long as nothing better is known.
  static const japan = MapCamera(Spot(37.2, 137.5), 4.3);
}

const _earth = 6371008.8;
double _rad(double degrees) => degrees * pi / 180;

/// In metres.
double distance(Spot a, Spot b) {
  final y = sin(_rad(b.lat - a.lat) / 2), x = sin(_rad(b.lon - a.lon) / 2);
  final h = y * y + cos(_rad(a.lat)) * cos(_rad(b.lat)) * x * x;
  return 2 * _earth * asin(min(1, sqrt(h)));
}

/// One of eight directions from [a] to [b]: n, ne, e, se, s, sw, w or nw.
String direction(Spot a, Spot b) {
  final d = _rad(b.lon - a.lon);
  final angle = atan2(
    sin(d) * cos(_rad(b.lat)),
    cos(_rad(a.lat)) * sin(_rad(b.lat)) -
        sin(_rad(a.lat)) * cos(_rad(b.lat)) * cos(d),
  );
  const all = ['n', 'ne', 'e', 'se', 's', 'sw', 'w', 'nw'];
  return all[(angle * 4 / pi).round() % 8];
}

/// Good enough to set a waypoint without a look at the map.
bool isExact(Spot own) => own.accuracy <= 50;

/// Did somebody move the map since [from]? Small steps do not count.
bool movedAway(MapCamera from, MapCamera now) =>
    distance(from.at, now.at) > 2000000 / pow(2, now.zoom) ||
    (from.zoom - now.zoom).abs() > 0.2;

/// Points around [centre], the last one is the first one again.
List<Spot> circle(Spot centre, double metres, {int points = 64}) => [
  for (var i = 0; i <= points; i++)
    Spot(
      centre.lat + metres / _earth * 180 / pi * cos(2 * pi * i / points),
      centre.lon +
          metres /
              _earth *
              180 /
              pi *
              sin(2 * pi * i / points) /
              cos(_rad(centre.lat)),
    ),
];

/// A square with sides of this many metres: south west, south east, north east
/// and north west.
List<Spot> square(Spot centre, double metres) {
  final y = metres / 2 / _earth * 180 / pi;
  final x = y / cos(_rad(centre.lat));
  return [
    Spot(centre.lat - y, centre.lon - x),
    Spot(centre.lat - y, centre.lon + x),
    Spot(centre.lat + y, centre.lon + x),
    Spot(centre.lat + y, centre.lon - x),
  ];
}

bool inSquare(Spot at, Spot centre, double metres) {
  final s = square(centre, metres);
  return at.lat >= s[0].lat &&
      at.lat <= s[2].lat &&
      at.lon >= s[0].lon &&
      at.lon <= s[2].lon;
}

// The map is a square of 512 points at zoom 0, twice as wide at zoom 1.
double _world(double zoom) => 512 * pow(2, zoom).toDouble();
double _yOf(double lat) =>
    0.5 - log(tan(pi / 4 + _rad(lat.clamp(-85, 85).toDouble()) / 2)) / 2 / pi;
double _latOf(double y) =>
    (2 * atan(exp((0.5 - y) * 2 * pi)) - pi / 2) * 180 / pi;

/// The camera that shows [spot] this many points [up] from the middle and to
/// the [left] of it, with the direction and tilt of [now]. In 3D that is only
/// about right.
MapCamera beside(
  Spot spot,
  double zoom,
  MapCamera now, {
  double up = 0,
  double left = 0,
}) {
  final down = up / cos(_rad(min(now.pitch, 65))) / _world(zoom);
  final right = left / _world(zoom);
  final turned = _rad(now.bearing);
  return MapCamera(
    Spot(
      _latOf(_yOf(spot.lat) + down * cos(turned) + right * sin(turned)),
      spot.lon + (right * cos(turned) - down * sin(turned)) * 360,
    ),
    zoom,
  );
}

/// How close the map can be so that [metres] are not longer than [points].
double zoomFor(double metres, double lat, double points) =>
    log(points / 512 * 2 * pi * _earth * cos(_rad(lat)) / metres) / ln2;

/// How long [metres] are on the screen, in points.
double pointsFor(double metres, double lat, double zoom) =>
    metres / (2 * pi * _earth * cos(_rad(lat))) * _world(zoom);

/// Shows all [spots] in a map of this size.
MapCamera around(List<Spot> spots, double width, double height) {
  final lons = [for (final s in spots) s.lon];
  final ys = [for (final s in spots) _yOf(s.lat)];
  final (west, east) = (lons.reduce(min), lons.reduce(max));
  final (north, south) = (ys.reduce(min), ys.reduce(max));
  final zoom = min(
    log(width / 512 * 360 / max(east - west, 1e-9)) / ln2,
    log(height / 512 / max(south - north, 1e-9)) / ln2,
  );
  return MapCamera(
    Spot(_latOf((north + south) / 2), (west + east) / 2),
    zoom.clamp(4, 14).toDouble(),
  );
}
