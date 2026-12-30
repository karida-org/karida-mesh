import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _mapNotices = 'packages/maplibre_native/assets/notices/NOTICES';

/// Starts Flutter, with a list of licences that can be read.
///
/// maplibre_native 0.5.0 was published with Windows line ends in its licence
/// file. Its own reader stops there, and then the page shows no licence at
/// all. This reads the file instead. The next version repairs it, then
/// `reset` and the reader below can go:
/// https://github.com/maplibre/flutter-maplibre/pull/806
void startWithLicences() {
  // ignore: invalid_use_of_visible_for_testing_member
  LicenseRegistry.reset();
  // Adds the licences of the packages, so it comes after the empty list.
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final file = await rootBundle.loadString(_mapNotices, cache: false);
    yield* Stream.fromIterable(licencesIn(file));
  });
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'M PLUS Rounded 1c',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
}

/// The names, one per line, an empty line and the text. A line of 80 dashes
/// stands between two licences.
Iterable<LicenseEntry> licencesIn(String file) sync* {
  final text = const LineSplitter().convert(file).join('\n');
  for (final part in text.split('\n${'-' * 80}\n')) {
    final end = part.indexOf('\n\n');
    yield end < 0
        ? LicenseEntryWithLineBreaks(const ['MapLibre Native'], part)
        : LicenseEntryWithLineBreaks(
            part.substring(0, end).split('\n'),
            part.substring(end + 2),
          );
  }
}
