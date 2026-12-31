import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/invite_screen.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/join_screen.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/qr_view.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pbenum.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';
import 'team_test.dart' show team;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  late Directory folder;
  late SimulatedLink link;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  AppController make() => AppController(
    folder,
    makeLink: (_) =>
        link = SimulatedLink(delay: const Duration(milliseconds: 1)),
  );

  DeviceSettings plan(AppController a) => JoinPlan(
    a.data!.settings,
    TeamLink([ChannelSettings(name: 'New', psk: 'SECRETKEY-OF-NEW'.codeUnits)]),
  ).after;

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  test('after a restart: same device, messages and people', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    await a.send('Hello');
    a.dispose(); // Closed without a chance to say goodbye.

    final b = make();
    await b.begin();
    expect(b.teamMessages.single.text, 'Hello');
    expect(b.others.map((p) => p.label), ['Hana', 'Tanaka']);
    await until(() => b.isReady);
    b.dispose();
  });

  test('no key reaches the disk', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    link.receiveText(id: 3);
    await until(() => a.teamMessages.isNotEmpty);
    a.dispose();
    for (final f in folder.listSync().whereType<File>()) {
      final all = String.fromCharCodes(f.readAsBytesSync());
      expect(all, isNot(contains('SECRETKEY')), reason: f.path);
    }
  });

  test('a device that never answered does not join the list', () async {
    final a = AppController(
      folder,
      makeLink: (_) =>
          SimulatedLink(delay: const Duration(milliseconds: 1))
            ..refusePairing = true,
    );
    await a.begin();
    await a.connect(device);
    await until(() => a.session!.pairingRefused);
    expect(a.devices, isEmpty);
    a.dispose();
  });

  testWidgets('opening the keyboard keeps the text and the focus', (t) async {
    t.view.physicalSize = const Size(375, 667);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      final c = make();
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('ja'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pump();
      await t.tap(find.text('メッセージ').last);
      await t.pump();
      expect(find.text('了解'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'half written');
      t.view.viewInsets = const FakeViewPadding(bottom: 260);
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.text('了解'), findsNothing);
      expect(find.text('half written'), findsOneWidget);
      final field = t.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('another model is not changed', () async {
    final a = AppController(
      folder,
      makeLink: (id) => link = SimulatedLink(
        deviceId: id,
        delay: const Duration(milliseconds: 1),
        model: HardwareModel.HELTEC_V3,
      ),
    );
    await a.begin();
    await a.connect(const MyDevice('AA:BB', 'Real'));
    await until(() => a.isReady);
    expect(a.mayChange, isFalse);
    await expectLater(a.change(a.data!.settings), throwsStateError);
    expect(link.sent.every((m) => m.hasWantConfigId()), isTrue);
    a.dispose();
  });

  test('remembers after a restart that a change was not confirmed', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    link.restarts = false;
    unawaited(a.change(plan(a)));
    await until(() => a.unsaved);
    a.dispose(); // The app was closed.
    final b = make();
    await b.begin();
    expect(b.unsaved, isTrue);
    b.dispose();
  });

  test('a message during a change does not land in the old team', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    final change = a.change(plan(a));
    a.messenger!.session.changing = true;
    link.receiveText(text: 'for the new team', id: 9);
    expect(await change, WriteResult.done);
    expect(a.teamMessages, isEmpty);
    link.receiveText(text: 'after', id: 10);
    await until(() => a.teamMessages.isNotEmpty);
    expect(a.teamMessages.single.text, 'after');
    a.dispose();
  });

  test('a full phone does not block later changes', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    // A folder with the name of the new file: writing it fails.
    final block = Directory('${folder.path}/devices.json.new')..createSync();
    await expectLater(a.change(plan(a)), throwsA(isA<FileSystemException>()));
    expect(a.changing, isFalse);
    expect(link.saved.main!.settings.name, 'Trial');
    block.deleteSync();
    expect(await a.change(plan(a)), WriteResult.done);
    a.dispose();
  });

  test('a change that was cut off: known after the app restarts', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    link.loseAfterChanges = 1; // Right after "begin".
    expect(await a.change(plan(a)), WriteResult.unchanged);
    expect(a.unsaved, isFalse);
    expect(a.removingRestarts(a.data!.settings), isTrue);
    a.dispose();

    final b = make();
    await b.begin();
    await until(() => b.isReady);
    expect(b.removingRestarts(b.data!.settings), isTrue);
    expect(await b.change(plan(b)), WriteResult.done);
    expect(b.removingRestarts(b.data!.settings), isFalse);
    b.dispose();
  });

  test('another team in use, seen while comparing a removal', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    expect(await a.change(plan(a)), WriteResult.done);
    final now = a.data!.settings;
    // Changed with another app, and nobody told us.
    final other = JoinPlan(now, TeamLink([team('Else', key: 5)])).after;
    link.saved = link.current = other;
    final less = JoinPlan.remove(now, now.inUse[1]).after;
    expect(await a.change(less, remove: true), WriteResult.different);
    expect(a.data!.main!.name, 'Else');
    expect(a.current!.channelName, 'Else');
    a.dispose();
  });

  test('joining and removing leave no key on the disk', () async {
    final a = make();
    await a.begin();
    await a.connect(device);
    await until(() => a.isReady);
    expect(await a.change(plan(a)), WriteResult.done);
    expect(a.data!.main!.name, 'New');
    final trial = a.data!.settings.inUse[1];
    final less = JoinPlan.remove(a.data!.settings, trial).after;
    expect(a.removingRestarts(less), isFalse);
    expect(await a.change(less, remove: true), WriteResult.done);
    expect(a.unsaved, isFalse);
    a.dispose();
    for (final f in folder.listSync().whereType<File>()) {
      final all = String.fromCharCodes(f.readAsBytesSync());
      expect(all, isNot(contains('SECRETKEY')), reason: f.path);
    }
  });

  testWidgets('a tap on a notification does not hide the result', (t) async {
    await t.runAsync(() async {
      final c = make();
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('en'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pump();
      t
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  JoinConfirmScreen(c, TeamLink([ChannelSettings(name: 'P')])),
            ),
          );
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.tap(find.text('Join'));
      await t.pump();
      expect(c.changing, isTrue);
      c.openTalk.value = c.teamTalk;
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(JoinConfirmScreen), findsOneWidget);
      await until(() => !c.changing);
      await t.pump();
      expect(find.text('You are in "P"'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('paste: refuses, then opens the confirm page', (t) async {
    var clipboard = 'hello';
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async =>
          call.method == 'Clipboard.getData' ? {'text': clipboard} : null,
    );
    await t.runAsync(() async {
      final c = make();
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await t.pumpWidget(
        MaterialApp(
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: JoinScreen(c),
        ),
      );
      Future<void> paste() async {
        await t.scrollUntilVisible(
          find.text('Paste link'),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await t.tap(find.text('Paste link'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump();
      }

      await paste();
      expect(find.text('This is not an invitation to a team.'), findsOneWidget);
      clipboard =
          '${TeamLink([ChannelSettings(name: 'P', psk: List.filled(32, 7))]).toUri()}';
      await paste();
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Join "P"?'), findsOneWidget);
      link.leave(); // Out of range while the page is open.
      await until(() => !c.isReady);
      await t.pump();
      expect(find.text('Connect your device first.'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  for (final lang in ['ja', 'en']) {
    testWidgets('join, undo and invite on a small phone, $lang', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final l = lookupL10n(Locale(lang));
      await t.runAsync(() async {
        final c = make();
        await c.begin();
        await c.connect(device);
        await until(() => c.isReady);
        final before = c.data!.settings;
        Future<void> show(Widget w) async {
          await t.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: MeshTheme.light,
              locale: Locale(lang),
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              home: w,
            ),
          );
          await t.pump();
          expect(t.takeException(), isNull);
        }

        Future<void> press(String text) async {
          await t.scrollUntilVisible(
            find.text(text),
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pump();
          await t.tap(find.text(text));
          await t.pump();
          expect(t.takeException(), isNull);
        }

        final link = TeamLink([
          ChannelSettings(name: 'New', psk: List.filled(32, 7)),
        ], replace: true);
        await show(JoinConfirmScreen(c, link));
        expect(find.text(l.joinQuestion('New')), findsOneWidget);
        expect(find.text(l.goesAway('Trial')), findsOneWidget);
        await press(l.join);
        expect(find.text(l.changing), findsOneWidget);
        await until(() => !c.changing);
        await t.pump();
        expect(find.text(l.joined('New')), findsOneWidget);
        expect(c.data!.main!.name, 'New');
        await press(l.undo);
        await until(() => !c.changing);
        await t.pump();
        expect(find.text(l.undone), findsOneWidget);
        expect(c.data!.settings.sameAs(before), isTrue);

        await show(InviteScreen(c));
        await t.scrollUntilVisible(
          find.byType(QrView),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        final qr = t.widget<QrView>(find.byType(QrView));
        final invited = TeamLink.parse(qr.data);
        expect(invited.channels.single.name, 'Trial');
        expect(invited.replace, isFalse);
        await press(l.forNewDevice);
        await t.scrollUntilVisible(
          find.byType(QrView),
          -100,
          scrollable: find.byType(Scrollable).first,
        );
        final full = t.widget<QrView>(find.byType(QrView));
        expect(TeamLink.parse(full.data).replace, isTrue);
        expect(find.textContaining('SECRET'), findsNothing);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }

  for (final lang in ['ja', 'en']) {
    for (final dark in [false, true]) {
      testWidgets('small phone, large text, $lang, dark: $dark', (t) async {
        t.view.physicalSize = const Size(320, 640);
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = 1.5;
        t.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        await t.runAsync(() async {
          final c = make();
          await c.begin();
          await t.pumpWidget(
            KaridaMesh(
              c,
              locale: Locale(lang),
              map: SimpleMap.new,
              areas: SimpleAreas(),
            ),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          await c.connect(device);
          await until(() => c.isReady);
          link.receiveText(text: '橋の手前で待っています', id: 4);
          await until(() => c.teamMessages.isNotEmpty);
          await c.send('OK');
          await t.pump();
          expect(t.takeException(), isNull);
          await t.tap(find.text(lang == 'ja' ? 'メッセージ' : 'Messages').last);
          await t.pump();
          await t.enterText(find.byType(TextField), 'half written');
          t.view.viewInsets = const FakeViewPadding(bottom: 300);
          await t.pump();
          expect(find.text('half written'), findsOneWidget);
          expect(
            t
                .widget<EditableText>(find.byType(EditableText))
                .focusNode
                .hasFocus,
            isTrue,
          );
          expect(t.takeException(), isNull, reason: 'keyboard');
          t.view.resetViewInsets();
          await t.pump();
          final tabs = lang == 'ja'
              ? ['地図', 'メッセージ', 'チーム', 'デバイス']
              : ['Map', 'Messages', 'Team', 'Devices'];
          for (final tab in tabs) {
            await t.tap(find.text(tab).last);
            await t.pump(const Duration(milliseconds: 400));
            expect(t.takeException(), isNull, reason: tab);
          }
          expect(find.textContaining('SECRET'), findsNothing);
          await t.pumpWidget(const SizedBox());
          c.dispose();
        });
      });
    }
  }
}
