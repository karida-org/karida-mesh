import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/gpx/gpx.dart';
import 'package:karida_mesh/app/map/gpx/share_gpx.dart';
import 'package:karida_mesh/data/track.dart';
import 'package:karida_mesh/data/waypoint.dart';

void main() {
  test('a track: one segment for each part, times in UTC', () {
    TrackPoint at(int part, int minute, {double? sea}) => TrackPoint(
      part: part,
      time: DateTime.utc(2026, 12, 29, 1, minute, 5, 250).toLocal(),
      lat: 30.1234567,
      lon: -139.5,
      accuracy: 5,
      height: 812,
      seaHeight: sea,
    );
    expect(
      gpxOfTrack('Hut & <back>\x01', [
        at(0, 0, sea: 775.04),
        at(0, 1),
        at(2, 9),
      ]),
      '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<gpx version="1.1" creator="Karida Mesh" '
      'xmlns="http://www.topografix.com/GPX/1/1">\n'
      '<trk><name>Hut &amp; &lt;back&gt;</name>\n'
      '<trkseg>\n'
      '<trkpt lat="30.123457" lon="-139.500000"><ele>775.0</ele>'
      '<time>2026-12-29T01:00:05Z</time></trkpt>\n'
      '<trkpt lat="30.123457" lon="-139.500000">'
      '<time>2026-12-29T01:01:05Z</time></trkpt>\n'
      '</trkseg>\n'
      '<trkseg>\n'
      '<trkpt lat="30.123457" lon="-139.500000">'
      '<time>2026-12-29T01:09:05Z</time></trkpt>\n'
      '</trkseg>\n'
      '</trk>\n'
      '</gpx>\n',
    );
  });

  test('waypoints with name, note and icon', () {
    final text = gpxOfWaypoints(
      [
        Waypoint(
          lat: 30,
          lon: 139,
          name: '水場',
          note: 'cold',
          made: DateTime.utc(2026, 12, 29),
        ),
      ],
      title: (w) => w.name,
      kind: (w) => w.kind.name,
    );
    expect(
      text,
      contains(
        '<wpt lat="30.000000" lon="139.000000">'
        '<time>2026-12-29T00:00:00Z</time>'
        '<name>水場</name><desc>cold</desc><sym>place</sym></wpt>',
      ),
    );
  });

  test('a name every phone and computer can store', () {
    expect(gpxFileName('12月26日の軌跡'), '12月26日の軌跡.gpx');
    expect(gpxFileName('a/b: c?'), 'a_b_ c_.gpx');
    expect(gpxFileName(' .. '), 'Karida Mesh.gpx');
  });

  test('what sharing left behind is removed, and nothing else', () {
    final cache = Directory.systemTemp.createTempSync();
    addTearDown(() => cache.deleteSync(recursive: true));
    for (final name in ['share_plus', 'karida-gpxAb1', 'other']) {
      File('${cache.path}/$name/a.gpx')
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
    }
    final now = DateTime.now();
    clearShared(cache, now.subtract(const Duration(hours: 1)));
    expect(cache.listSync(), hasLength(3));
    clearShared(cache, now.add(const Duration(seconds: 5)));
    expect([for (final f in cache.listSync()) f.path], [endsWith('/other')]);
  });
}
