import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/team_link.dart';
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
    Size size = const Size(375, 667),
    String language = 'en',
  }) async {
    t.view.physicalSize = size;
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
      expect(inSheet('Not connected'), findsOneWidget);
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
      await t.tap(line('接続済み'));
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

  for (final language in ['en', 'ja']) {
    testWidgets('very large letters on a very small phone, $language', (
      t,
    ) async {
      await t.runAsync(() async {
        final c = AppController(
          folder,
          makeLink: (_) =>
              SimulatedLink(delay: const Duration(milliseconds: 1)),
        );
        await c.begin();
        await c.connect(device);
        await until(() => c.isReady);
        await c.disconnect();
        await until(() => c.mayConnect);
        await show(
          t,
          c,
          scale: 2,
          language: language,
          size: const Size(320, 568),
        );
        expect(t.takeException(), isNull);
        await t.tap(line(language == 'en' ? 'not connected' : '未接続'));
        await settle(t);
        // An iPhone has even larger ones. Only the sheet is looked at.
        final sheet = find.byType(BottomSheet);
        await c.connect(device);
        await until(() => c.isReady);
        t.platformDispatcher.textScaleFactorTestValue = 3;
        final errors = <String>[];
        final before = FlutterError.onError;
        FlutterError.onError = (e) => errors.add('$e');
        await settle(t);
        FlutterError.onError = before;
        expect(errors.where((e) => e.contains('device_sheet')), isEmpty);
        expect(errors.where((e) => e.contains('device_line')), isEmpty);
        final rows = find.descendant(of: sheet, matching: find.byType(Wrap));
        expect(rows, findsNWidgets(4));
        for (final row in rows.evaluate()) {
          expect(row.size!.width, lessThanOrEqualTo(280));
        }
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }

  testWidgets('calling off the first device leaves no empty sheet', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) =>
            SimulatedLink(delay: const Duration(milliseconds: 1))
              ..inRange = false,
      );
      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'New one'));
      await until(() => c.state != RadioState.off);
      await show(t, c);
      expect(c.mayConnect, isFalse);
      expect(find.text('Connect'), findsNothing);
      await t.tap(line('New one'));
      await settle(t);
      expect(find.byType(BottomSheet), findsOneWidget);
      await t.tap(find.text('Disconnect').last);
      await until(() => c.state == RadioState.off);
      await settle(t);
      expect(find.byType(BottomSheet), findsNothing);
      expect(line('No device yet'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('an invitation says which device the button connects', (t) async {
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
      final saved = c.current!.name;
      await c.connect(const MyDevice('AA:BB', 'New one'));
      await until(() => c.state == RadioState.failed);
      await show(t, c);
      c.openLink.value = TeamLink([
        ChannelSettings(name: 'Hike', psk: 'SECRETKEY-OF-NEW'.codeUnits),
      ]).toUri().toString();
      await settle(t);
      await settle(t);
      expect(line('New one  could not connect').hitTestable(), findsOneWidget);
      await t.tap(find.text('Connect $saved'));
      await until(() => c.isReady);
      expect(c.shown!.name, saved);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('disconnect calls off a change to another device', () async {
    final c = AppController(folder, makeLink: _SlowToClose.new);
    await c.begin();
    await c.connect(device);
    await until(() => c.isReady);
    // What the screen was told last.
    (RadioState, bool)? told;
    c.addListener(() => told = (c.state, c.mayConnect));
    final change = c.connect(const MyDevice('AA:BB', 'New one'));
    // The old connection is closing, the new one is not there yet.
    await until(() => c.session == null);
    expect(c.mayConnect, isFalse);
    await c.disconnect();
    await change;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.state, RadioState.off);
    expect(c.mayConnect, isTrue);
    expect(c.shown!.id, SimulatedLink.id);
    expect(told, (RadioState.off, true));
    c.dispose();
  });

  testWidgets('a long name leaves room for the state', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) =>
            SimulatedLink(delay: const Duration(milliseconds: 1))
              ..inRange = false,
      );
      await c.begin();
      await c.connect(MyDevice(SimulatedLink.id, 'Long name ' * 3));
      await until(() => c.state != RadioState.off);
      await show(t, c, size: const Size(320, 568));
      expect(line('Long name Long name…'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });
}

/// Like a real one: closing takes a moment.
class _SlowToClose extends SimulatedLink {
  _SlowToClose(String id)
    : super(deviceId: id, delay: const Duration(milliseconds: 1));

  @override
  Future<void> close() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await super.close();
  }
}
