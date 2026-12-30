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

  testWidgets('the list has the map, its parts and the font', (t) async {
    await t.runAsync(() async {
      registerLicences();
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
