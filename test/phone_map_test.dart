import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/phone_map.dart';
import 'package:maplibre/maplibre.dart';

void main() {
  test('a new move brings the unfinished one to its end', () {
    const place = CameraUpdatePosition(
      center: Geographic(lon: 139, lat: 35),
      zoom: 14,
      bearing: 0,
    );
    final tilted = joinMoves(place, const CameraUpdatePosition(pitch: 60));
    expect(
      (tilted.center, tilted.zoom, tilted.bearing, tilted.pitch),
      (place.center, 14, 0, 60),
    );
    final other = joinMoves(tilted, const CameraUpdatePosition(zoom: 9));
    expect((other.zoom, other.pitch), (9, 60));
    expect(joinMoves(null, place).pitch, isNull);
  });
}
