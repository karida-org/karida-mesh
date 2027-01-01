import 'dart:convert';

import '../../../data/track.dart';
import '../../../data/waypoint.dart';

/// A track as a GPX 1.1 file, which other map apps can read. Each part of the
/// track is its own segment, so that they draw no line through a pause.
String gpxOfTrack(String name, List<TrackPoint> points) {
  final s = StringBuffer('<trk><name>${_text(name)}</name>\n');
  int? part;
  for (final p in points) {
    if (p.part != part) {
      s.write('${part == null ? '' : '</trkseg>\n'}<trkseg>\n');
    }
    part = p.part;
    s
      ..write('<trkpt ${_place(p.lat, p.lon)}>')
      // Only a height above the sea belongs here. What satellites measure is
      // something else.
      ..write(
        p.seaHeight == null
            ? ''
            : '<ele>${p.seaHeight!.toStringAsFixed(1)}</ele>',
      )
      ..write('<time>${_time(p.time)}</time></trkpt>\n');
  }
  if (part != null) s.write('</trkseg>\n');
  s.write('</trk>\n');
  return _file(s);
}

/// All waypoints in one file. [title] is what the app calls them, also when
/// they have no name.
String gpxOfWaypoints(
  List<Waypoint> waypoints, {
  required String Function(Waypoint w) title,
  required String Function(Waypoint w) kind,
}) => _file(
  [
    for (final w in waypoints)
      '<wpt ${_place(w.lat, w.lon)}><time>${_time(w.made)}</time>'
          '<name>${_text(title(w))}</name>'
          '${w.note.isEmpty ? '' : '<desc>${_text(w.note)}</desc>'}'
          '<sym>${_text(kind(w))}</sym></wpt>\n',
  ].join(),
);

String _file(Object content) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<gpx version="1.1" creator="Karida Mesh" '
    'xmlns="http://www.topografix.com/GPX/1/1">\n'
    '$content</gpx>\n';

/// About 10 centimetres.
String _place(double lat, double lon) =>
    'lat="${lat.toStringAsFixed(6)}" lon="${lon.toStringAsFixed(6)}"';

/// In UTC, as the format asks.
String _time(DateTime t) => '${t.toUtc().toIso8601String().split('.').first}Z';

/// Characters that no XML file can hold.
final _never = RegExp('[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]');

String _text(String s) =>
    const HtmlEscape(HtmlEscapeMode.element).convert(s.replaceAll(_never, ''));
