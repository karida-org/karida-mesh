import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../geo.dart';
import '../map_kind.dart';

/// A place in Japan with a name, from Karida Maps. The person searched for it,
/// so it never goes to the log.
class FoundPlace {
  const FoundPlace(
    this.at, {
    required this.name,
    required this.kind,
    this.kana,
    this.english,
    this.height,
    this.size = 0,
    this.prefecture = const {},
  });

  /// Null if something important is missing.
  static FoundPlace? of(Object? answer) {
    if (answer
        case {
          'name': final String name,
          'kind': final String kind,
          'lat': final num lat,
          'lon': final num lon,
        }
        when lat.abs() <= 90 && lon.abs() <= 180) {
      String? text(String key) => switch (answer[key]) {
        final String s when s.isNotEmpty => s,
        _ => null,
      };
      double? number(String key) => switch (answer[key]) {
        final num n when n.isFinite => n.toDouble(),
        _ => null,
      };
      return FoundPlace(
        Spot(lat.toDouble(), lon.toDouble()),
        name: name,
        kind: kind,
        kana: text('kana'),
        english: text('en'),
        height: number('ele'),
        size: number('size') ?? 0,
        prefecture: switch (answer['prefecture']) {
          {'ja': final String ja, 'en': final String en} => {
            'ja': ja,
            'en': en,
          },
          _ => const {},
        },
      );
    }
    return null;
  }

  final Spot at;
  final String name, kind;
  final String? kana, english;

  /// In metres above the sea.
  final double? height;

  /// How far it reaches, in degrees. 0 for a point.
  final double size;

  /// Its name in Japanese and English.
  final Map<String, String> prefecture;

  /// More than about 2 km. Then [at] is only somewhere in the middle.
  bool get large => size > 0.02 || kind == 'town';

  /// In the language of the app, if there is a name in it.
  String title(L10n t) => _japanese(t) ? name : english ?? name;

  /// Another name that helps to recognise the place.
  String? second(L10n t) {
    final other = _japanese(t)
        ? kana ?? english
        : (english == null ? kana : name);
    return other == title(t) ? null : other;
  }

  /// "Mountain, 3,180 m, Nagano"
  String details(L10n t) => [
    t.placeKind(kind),
    if (height case final h?)
      '${NumberFormat.decimalPattern(t.localeName).format(h.round())} m',
    ?prefecture[_japanese(t) ? 'ja' : 'en'],
  ].join(_japanese(t) ? '、' : ', ');

  static bool _japanese(L10n t) => t.localeName == 'ja';

  /// How long it is at most, if the map should show all of it. A town is shown
  /// by its middle instead.
  double? get metres => size > 0.02 && kind != 'town' ? size * 111320 : null;

  /// Close enough to recognise a place without [metres].
  double get zoom => switch (kind) {
    'town' => 12,
    'peak' => 13,
    'hamlet' => 14,
    'station' || 'hut' => 14.5,
    _ => 13.5,
  };

  @override
  String toString() => 'FoundPlace';
}

/// What the search answered.
class FoundPlaces {
  const FoundPlaces(this.all, {this.similar = false});
  final List<FoundPlace> all;

  /// Nothing has this name. These are called something like it.
  final bool similar;
}

/// Looks for [words] near what the map shows. Throws without internet.
typedef PlaceSearch = Future<FoundPlaces> Function(
  String words,
  MapCamera near,
);

/// Longer words are never a name.
const longestSearch = 60;

/// Only the words and a rough place go out, no name and no key of anybody.
Uri searchAddress(String words, MapCamera near) =>
    Uri.parse('$mapServer/search').replace(
      queryParameters: {
        'q': words,
        // About 10 km. Good enough to show close places first, and it does not
        // tell where exactly somebody looks. Further out the middle of the map
        // means nothing.
        if (near.zoom > 8)
          'near':
              '${near.at.lat.toStringAsFixed(1)},'
              '${near.at.lon.toStringAsFixed(1)}',
      },
    );

Future<FoundPlaces> searchPlaces(
  String words,
  MapCamera near, {
  http.Client? client,
}) async {
  final c = client ?? http.Client();
  try {
    final a = await c
        .get(
          searchAddress(words, near),
          headers: const {'User-Agent': 'karida-mesh'},
        )
        .timeout(const Duration(seconds: 10));
    // The words are part of the address, so they must not be in the error.
    if (a.statusCode != 200) throw FormatException('${a.statusCode}');
    if (jsonDecode(utf8.decode(a.bodyBytes))
        case {'results': final List<Object?> results} && final answer) {
      return FoundPlaces([
        for (final r in results) ?FoundPlace.of(r),
      ], similar: answer['fuzzy'] == true);
    }
    throw const FormatException('answer');
  } finally {
    c.close();
  }
}
