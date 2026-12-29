import 'dart:math';

import '../map/geo.dart';
import 'track_line.dart';

/// An invented walk of this many points, about 10 metres apart, with one gap.
TrackLine sampleLine(int points) {
  final line = TrackLine();
  final time = DateTime(2026);
  for (var i = 0; i < points; i++) {
    if (i == points ~/ 2) line.cut();
    line.add(Fix(time.add(Duration(seconds: 9 * i)), _at(i)));
  }
  return line;
}

/// The next point of the walk, as if somebody went on.
void addStep(TrackLine line) {
  final p = line.parts.last.last;
  line.parts.last.add(Spot(p.lat + 0.0002, p.lon + 0.0002));
}

/// Winding around in the mountains of Tanzawa.
Spot _at(int i) {
  final a = i / 180;
  final r = 0.004 + i * 0.000006 + 0.0012 * sin(i / 25);
  return Spot(35.45 + r * sin(a), 139.16 + r * cos(a));
}
