import '../../l10n/app_localizations.dart';
import '../../radio/place.dart';
import 'geo.dart';

/// How long ago, in full words.
String ageText(L10n t, DateTime time) =>
    _age(time, (t.ageNow, t.ageMinutes, t.ageHours, t.ageDays));

/// The same for the map, where there is little room.
String shortAge(L10n t, DateTime time) =>
    _age(time, (t.ageNow, t.shortMinutes, t.shortHours, t.ageDays));

String _age(
  DateTime time,
  (String, String Function(int), String Function(int), String Function(int))
  words,
) {
  final d = DateTime.now().difference(time);
  if (d.inMinutes < 1) return words.$1;
  if (d.inHours < 1) return words.$2(d.inMinutes);
  if (d.inDays < 1) return words.$3(d.inHours);
  return words.$4(d.inDays);
}

String placeText(L10n t, Place p) => switch (p.time) {
  null => t.placeNoTime,
  final time when DateTime.now().difference(time).inMinutes < 1 => t.placeNow,
  final time => t.placeAge(ageText(t, time)),
};

/// "About 2.4 km northwest of you". Null if the own place is too rough for it.
String? awayText(L10n t, Spot from, Place to) {
  final there = Spot(to.lat, to.lon);
  final metres = distance(from, there);
  // Inside a circle, distance and direction would only be a guess.
  final r = to.radius ?? 0;
  if (metres + from.accuracy < r) return t.insideToo;
  if (metres < r) return null;
  if (from.accuracy > 100 && metres < 2 * from.accuracy) return null;
  if (metres < 30) return t.nearYou;
  return t.away(lengthText(metres), direction(from, there));
}

/// Never more exact than it can be.
String lengthText(double metres) {
  if (metres < 995) return '${(metres / 10).round() * 10} m';
  final km = metres / 1000;
  return '${km.toStringAsFixed(km < 9.95 ? 1 : 0)} km';
}
