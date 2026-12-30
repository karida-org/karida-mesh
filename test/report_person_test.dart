import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  late Directory folder;
  late SimulatedLink link;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Future<AppController> ready() async {
    final c = AppController(
      folder,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
    await c.begin();
    await c.connect(device);
    await until(() => c.isReady);
    return c;
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      // The answers of the phone need real time.
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await settle(t);
  }

  /// The app on a small phone with large text, on the messages of the team.
  Future<AppController> open(WidgetTester t, String lang) async {
    t.view.physicalSize = const Size(320, 720);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('mesh/phone'),
      (m) async => m.method == 'info' ? {'version': '1.2.3 (4)'} : null,
    );
    final c = await ready();
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: Locale(lang),
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await t.pump();
    await tap(t, find.text(lookupL10n(Locale(lang)).tabMessages).last);
    return c;
  }

  testWidgets('nothing goes out without the rules, nor to another team', (
    t,
  ) async {
    final l = lookupL10n(const Locale('en'));
    await t.runAsync(() async {
      final c = await open(t, 'en');
      // Room for the quick replies.
      t.platformDispatcher.textScaleFactorTestValue = 1;
      await settle(t);
      int sent() => link.sent.where((m) => m.hasPacket()).length;
      final before = sent();
      c.store.addMessage(
        Message(
          id: 0,
          packetId: 7,
          talk: c.teamTalk!,
          from: SimulatedLink.own,
          text: 'failed',
          time: DateTime.now(),
          delivery: Delivery.failed,
        ),
      );
      c.markSeen(c.teamTalk!); // Draws it.
      await settle(t);
      for (final text in [l.sendAgain, l.quickArrived]) {
        await tap(t, find.text(text));
        expect(find.text(l.rulesAgree), findsOneWidget, reason: text);
        await tap(t, find.text(l.cancel));
      }
      expect(sent(), before);

      await t.enterText(find.byType(TextField), 'For the old team');
      await t.pump();
      await tap(t, find.byIcon(Icons.send_rounded));
      final old = c.teamTalk;
      final link2 = TeamLink([
        ChannelSettings(name: 'New', psk: 'SECRETKEY-OF-NEW'.codeUnits),
      ]);
      await c.change(JoinPlan(c.data!.settings, link2).after);
      await until(() => c.isReady && c.teamTalk != old);
      await settle(t);
      await tap(t, find.text(l.rulesAgree));
      expect(c.teamMessages, isEmpty);
      expect(find.text('For the old team'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  for (final lang in ['ja', 'en']) {
    final l = lookupL10n(Locale(lang));

    testWidgets('the rules come once, before the first message, $lang', (
      t,
    ) async {
      await t.runAsync(() async {
        final c = await open(t, lang);
        await t.enterText(find.byType(TextField), 'Hello');
        await t.pump();
        await tap(t, find.byIcon(Icons.send_rounded));
        expect(find.text(l.ruleThreats), findsOneWidget);
        await tap(t, find.text(l.cancel));
        expect(c.teamMessages, isEmpty);
        expect(find.text('Hello'), findsOneWidget, reason: 'still written');

        await tap(t, find.byIcon(Icons.send_rounded));
        await tap(t, find.text(l.rulesAgree));
        expect(c.teamMessages.single.text, 'Hello');
        final field = t.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, isEmpty);

        await t.enterText(find.byType(TextField), 'Again');
        await t.pump();
        await tap(t, find.byIcon(Icons.send_rounded));
        expect(find.text(l.ruleThreats), findsNothing);
        expect(c.teamMessages.last.text, 'Again');
        await t.pumpWidget(const SizedBox());
        c.dispose();

        final again = await ready();
        expect(again.rules.accepted, isTrue);
        again.dispose();
      });
    });

    for (final works in [true, false]) {
      testWidgets('report by email, $lang, email app: $works', (t) async {
        const pages = MethodChannel('plugins.flutter.io/url_launcher');
        final opened = <String>[];
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(pages, (
          m,
        ) async {
          if (m.method == 'launch') {
            opened.add((m.arguments as Map)['url'] as String);
          }
          return works;
        });
        addTearDown(
          () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            pages,
            null,
          ),
        );
        await t.runAsync(() async {
          final c = await open(t, lang);
          const text = 'unkind & 100% + bad?\n#2';
          link.receiveText(text: text, id: 11);
          await until(() => c.teamMessages.isNotEmpty);
          await settle(t);
          await tap(t, find.byTooltip(l.personMenu));
          await tap(t, find.text(l.reportMessage));
          expect(find.text(l.reportLimit), findsOneWidget);
          expect(opened, isEmpty, reason: 'nothing before the user says so');
          await tap(t, find.text(l.reportWrite));

          final mail = Uri.parse(opened.single);
          expect((mail.scheme, mail.path), ('mailto', 'support@karida.info'));
          expect(opened.single, isNot(contains('+')));
          final body = mail.queryParameters['body']!.replaceAll('\r\n', '\n');
          expect(mail.queryParameters['subject'], l.reportSubject);
          expect(body, contains(l.reportName('Hana')));
          expect(body, contains(text));
          expect(body, endsWith('Karida Mesh 1.2.3 (4)'));
          // Only what the screen says: no team, no number of a device.
          expect(body, isNot(contains(c.current!.channelName)));
          expect(body, isNot(contains(RadioSnapshot.idOf(SimulatedLink.hana))));
          expect(
            find.text(l.noEmailApp),
            works ? findsNothing : findsOneWidget,
          );
          final log = File('${folder.path}/log.jsonl');
          expect(log.readAsStringSync(), isNot(contains('unkind')));

          if (!works) await tap(t, find.text(l.close));
          // Nor instead of a name that is not known.
          c.data!.nodes[SimulatedLink.hana] = const Peer(SimulatedLink.hana);
          c.markSeen(c.teamTalk!);
          await settle(t);
          await tap(t, find.byTooltip(l.personMenu));
          await tap(t, find.text(l.reportMessage));
          await tap(t, find.text(l.reportWrite));
          final second = Uri.parse(opened.last).queryParameters['body']!;
          expect(second, contains(l.reportName(l.reportNoName)));
          expect(second, isNot(contains('!')));
          await t.pumpWidget(const SizedBox());
          c.dispose();
        });
      });
    }
  }
}
