import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/licences.dart';

void main() {
  test('names and text, with both kinds of line ends', () {
    final file = 'A\nB\n\nText\n\nmore\n${'-' * 80}\nC\n\nOther';
    for (final text in [file, file.replaceAll('\n', '\r\n')]) {
      final all = licencesIn(text).toList();
      expect(
        [for (final l in all) l.packages],
        [
          ['A', 'B'],
          ['C'],
        ],
      );
      expect(all.first.paragraphs.map((p) => p.text), ['Text', 'more']);
    }
  });

  test('the app starts with this list', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(
      main,
      contains('Future<void> main() async {\n  startWithLicences();'),
    );
  });

  // The other way round would lose the licences of all packages. A test cannot
  // see that in the list, because Flutter adds none in tests.
  test('Flutter starts after the list was emptied', () {
    final code = File('lib/app/licences.dart').readAsStringSync();
    final empty = code.indexOf('LicenseRegistry.reset();');
    expect(empty, greaterThan(0));
    expect(
      code.indexOf('WidgetsFlutterBinding.ensureInitialized();'),
      greaterThan(empty),
    );
  });

  testWidgets('the list has the map, its parts and the font', (t) async {
    await t.runAsync(() async {
      // What the map package does before the app starts.
      LicenseRegistry.addLicense(
        () => Stream.error(const FormatException('Windows line ends')),
      );
      startWithLicences();
      final names = {
        await for (final l in LicenseRegistry.licenses) ...l.packages,
      };
      expect(
        names,
        containsAll(['Rust standard library', 'M PLUS Rounded 1c']),
      );
      expect(names.length, greaterThan(50));
    });
  });
}
