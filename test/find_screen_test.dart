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
  int asked = 0;
  AvailabilityState now = AvailabilityState.poweredOn;

  void turn(AvailabilityState s) {
    now = s;
    power.add(s);
  }

  @override
  Future<AvailabilityState> getBluetoothAvailabilityState() async {
    asked++;
    return now;
  }

  @override
  Stream<AvailabilityState> get availabilityStream => power.stream;

  @override
  // Without its own "cancel" the end would come outside the clock of the test.
  Stream<BleDevice> get scanStream =>
      (found = StreamController<BleDevice>(onCancel: () async {})).stream;
  late StreamController<BleDevice> found;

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

  for (final fromTheStart in [false, true]) {
    testWidgets('Bluetooth off on an iPhone: says so, and searches when it is '
        'on, off from the start: $fromTheStart', (t) async {
      final phone = _Off();
      UniversalBle.setInstance(phone);
      // Nothing comes from the stream then: a connection already listens.
      if (fromTheStart) phone.now = AvailabilityState.resetting;
      await t.pumpWidget(
        MaterialApp(
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const FindScreen(),
        ),
      );
      final problem = find.text(lookupL10n(const Locale('en')).btProblem);
      if (!fromTheStart) {
        await t.pump();
        await t.pump();
        expect(problem, findsNothing);
        phone.found.add(BleDevice(deviceId: 'AA', name: 'Trail'));
        await t.pump();
        await t.pump();
        expect(find.text('Trail'), findsOne);
        phone.turn(AvailabilityState.poweredOff);
      }
      await t.pumpAndSettle();
      expect(find.text('Trail'), findsNothing);
      expect(phone.scans, fromTheStart ? 0 : 1);
      expect(problem, findsOne);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      // That page cannot turn Bluetooth on.
      expect(find.text('Open settings'), findsNothing);

      final before = phone.scans;
      phone.turn(AvailabilityState.poweredOn);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 10));
      }
      expect(problem, findsNothing);
      expect(phone.scans, before + 1);
      await t.pumpWidget(const SizedBox());
      await phone.power.close();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('Android: as before, no question and no hint', (t) async {
    final phone = _Off()..now = AvailabilityState.poweredOff;
    UniversalBle.setInstance(phone);
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: const FindScreen(),
      ),
    );
    phone.turn(AvailabilityState.poweredOff);
    await t.pump();
    await t.pump();
    final hint = lookupL10n(const Locale('en')).btProblem;
    expect(find.text(hint), findsNothing);
    expect((phone.asked, phone.scans), (0, 1));
    await t.pumpWidget(const SizedBox());
    await phone.power.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
