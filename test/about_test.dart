import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/about_screen.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/report/error_reports.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final lang in ['ja', 'en']) {
    testWidgets('about this app on a small phone, $lang', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('mesh/phone'),
        (_) async => {'version': '1.2.3 (4)'},
      );
      final l = lookupL10n(Locale(lang));
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: AboutScreen(ErrorReports.none()),
        ),
      );
      await t.pumpAndSettle();
      for (final text in [
        l.version('1.2.3 (4)'),
        'github.com/karida-org/karida-mesh',
        l.allLicences,
        'github.com/meshtastic/protobufs',
        l.trademark,
        l.independent,
      ]) {
        await t.scrollUntilVisible(find.text(text), 100);
      }
    });
  }

  test('the trademark notice is the one Meshtastic asks for', () {
    expect(
      lookupL10n(const Locale('en')).trademark,
      'Meshtastic® is a registered trademark of Meshtastic LLC. Meshtastic '
      'software components are released under various licenses, see GitHub for '
      'details. No warranty is provided - use at your own risk.',
    );
  });

  test('licences of the Android libraries have the form Flutter reads', () {
    final parts = File('third_party/LICENCES.txt')
        .readAsStringSync()
        .split('\n${'-' * 80}\n');
    final names = [for (final p in parts) p.split('\n\n').first.split('\n')];
    expect(names, [
      containsAll(['ZXing', 'ZXing Android Embedded', 'AndroidX', 'Tink']),
      ['Protocol Buffers'],
      ['desugar_jdk_libs'],
      ['Meshtastic message definitions'],
    ]);
  });
}
