import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Finder line(String text) => find.textContaining(text, findRichText: true);

  Future<void> show(
    WidgetTester t,
    AppController c, {
    double scale = 1,
    String language = 'en',
  }) async {
    t.view.physicalSize = const Size(375, 667);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: Locale(language),
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await t.pump();
  }

  /// Sheets move for a moment.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('says which device it is, and shows more after a tap', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) => SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await show(t, c);
      final name = c.current!.name;
      expect(line('$name  connected'), findsOneWidget);
      expect(find.text('Connect'), findsNothing);

      await t.tap(line('$name  connected'));
      await settle(t);
      expect(find.text('SenseCAP T1000-E'), findsWidgets);
      expect(find.text('Trial'), findsWidgets);
      // With one device there is no other one to choose.
      expect(find.text('Other device'), findsNothing);

      // The sheet follows what happens.
      final sheet = find.byType(BottomSheet);
      Finder inSheet(String s) =>
          find.descendant(of: sheet, matching: find.text(s));
      await t.tap(inSheet('Disconnect'));
      await until(() => c.state == RadioState.off);
      await settle(t);
      expect(inSheet('not connected'), findsOneWidget);
      expect(inSheet('Firmware'), findsNothing);
      expect(inSheet('Trial'), findsOneWidget);

      await t.tap(inSheet('All details'));
      await settle(t);
      expect(sheet, findsNothing);
      expect(find.text('My devices').hitTestable(), findsOneWidget);

      // One tap in the line is enough to connect again.
      await t.tap(find.text('Connect').first);
      await until(() => c.isReady);
      await t.pump();
      expect(line('$name  connected'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('names the device that is being added, not the old one', (
    t,
  ) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (id) =>
            SimulatedLink(deviceId: id, delay: const Duration(milliseconds: 1))
              ..refusePairing = id == 'AA:BB',
      );
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      final old = c.current!.name;
      await c.connect(const MyDevice('AA:BB', 'New one'));
      await until(() => c.state == RadioState.failed);
      await show(t, c);
      expect(line('New one  could not connect'), findsOneWidget);
      await c.disconnect();
      await t.pump();
      expect(line('$old  not connected'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('fits on a small phone with large letters', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) => SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await show(t, c, scale: 2, language: 'ja');
      await t.tap(line('接続中'));
      await settle(t);
      expect(t.takeException(), isNull);
      expect(find.text('すべての情報'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('without a device and in the demo a tap opens the devices', (
    t,
  ) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) => SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await show(t, c);
      await t.tap(find.text('Map').last);
      await t.pump();
      expect(find.text('Connect'), findsNothing);
      await t.tap(line('No device yet'));
      await settle(t);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('My devices').hitTestable(), findsOneWidget);
      await c.startDemo();
      await until(() => c.isReady);
      await t.pump();
      await t.tap(find.text('Map').last);
      await t.pump();
      await t.tap(line('nothing sent by radio').first);
      await settle(t);
      expect(find.text('My devices').hitTestable(), findsOneWidget);
      await c.endDemo();
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });
}
