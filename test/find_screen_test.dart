import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/find_screen.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ble/universal_ble.dart';

/// A phone whose Bluetooth is not allowed for this app.
class _NoBluetooth extends Fake implements UniversalBlePlatform {
  @override
  Stream<AvailabilityState> get availabilityStream => const Stream.empty();

  @override
  Future<void> requestPermissions({
    bool withAndroidFineLocation = false,
  }) async => throw Exception('not allowed');
}

/// An iPhone with Bluetooth off: searching is no error, it finds nothing.
class _Off extends Fake implements UniversalBlePlatform {
  final power = StreamController<AvailabilityState>.broadcast();
  int scans = 0;

  @override
  Stream<AvailabilityState> get availabilityStream => power.stream;

  @override
  // Without its own "cancel" the end would come outside the clock of the test.
  Stream<BleDevice> get scanStream =>
      StreamController<BleDevice>(onCancel: () async {}).stream;

  @override
  void setSkipDuplicates(bool enabled) {}

  @override
  void resetScanDeduplication() {}

  @override
  Future<void> requestPermissions({
    bool withAndroidFineLocation = false,
  }) async {}

  @override
  Future<void> startScan({
    ScanFilter? scanFilter,
    PlatformConfig? platformConfig,
  }) async => scans++;

  @override
  Future<void> stopScan() async {}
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

  testWidgets(
    'Bluetooth off on an iPhone: says so, and searches when it is on',
    (t) async {
      final phone = _Off();
      UniversalBle.setInstance(phone);
      await t.pumpWidget(
        MaterialApp(
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const FindScreen(),
        ),
      );
      final problem = find.text(lookupL10n(const Locale('en')).btProblem);
      await t.pump();
      expect(problem, findsNothing);

      phone.power.add(AvailabilityState.poweredOff);
      await t.pumpAndSettle();
      expect(problem, findsOne);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      // That page cannot turn Bluetooth on.
      expect(find.text('Open settings'), findsNothing);

      final before = phone.scans;
      phone.power.add(AvailabilityState.poweredOn);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 10));
      }
      expect(problem, findsNothing);
      expect(phone.scans, before + 1);
      await t.pumpWidget(const SizedBox());
      await phone.power.close();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
