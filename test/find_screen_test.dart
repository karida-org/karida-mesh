import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/find_screen.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ble/universal_ble.dart';

/// A phone whose Bluetooth is off or not allowed for this app.
class _NoBluetooth extends Fake implements UniversalBlePlatform {
  @override
  Stream<AvailabilityState> get availabilityStream => const Stream.empty();

  @override
  Future<void> requestPermissions({
    bool withAndroidFineLocation = false,
  }) async => throw Exception('not allowed');
}

void main() {
  setUp(() => UniversalBle.setInstance(_NoBluetooth()));

  testWidgets(
    'no Bluetooth: only an iPhone needs the way to its settings',
    (t) async {
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('mesh/phone'),
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      await t.pumpWidget(
        MaterialApp(
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const FindScreen(),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(lookupL10n(const Locale('en')).btProblem), findsOne);
      final button = find.text('Open settings');
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await t.tap(button);
        expect(calls, ['openSettings']);
      } else {
        expect(button, findsNothing);
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
