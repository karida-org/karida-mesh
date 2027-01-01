import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/create_team_screen.dart';
import 'package:karida_mesh/app/invite_screen.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/qr_view.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/admin.pb.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/config.pb.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pbenum.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/frequency_slot.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/new_team.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';
import 'team_test.dart' show device, radio, team;

void main() {
  group('name', () {
    test('counts bytes, not characters', () {
      for (final ok in ['A', 'Hikers 2027', '登山隊', '山の会ab', '⛰️ A']) {
        expect(NewTeam.checkName(ok), isNull, reason: ok);
      }
      for (final long in ['Hikers 2027!', '山岳会東', '山の会abc', '👨‍👩‍👧']) {
        expect(NewTeam.checkName(long), NameProblem.tooLong, reason: long);
      }
    });

    test('refuses names the firmware uses itself', () {
      for (final n in ['Default', 'admin', 'Admin', 'gpio', 'serial', 'mqtt']) {
        expect(NewTeam.checkName(n), NameProblem.reserved, reason: n);
      }
    });
  });

  group('new team', () {
    final d = device([team('Old', precision: 32)]);

    test('there and back: the link is read again by the app', () {
      for (final name in ['登山隊', 'Hikers 2027']) {
        final after = JoinPlan(d, NewTeam.create(name, d)).after;
        for (final replace in [false, true]) {
          final uri = TeamLink.invite(after, replace: replace)!.toUri();
          final l = TeamLink.parse('$uri');
          final s = l.channels.single;
          expect(s.name, name);
          expect(s.psk, after.main!.settings.psk);
          expect(DeviceSettings.precisionOf(s), 32);
          expect((l.lora!.region.name, l.lora!.channelNum), ('JP', 12));
          expect(l.replace, replace);
          // Another device then really is in the same team.
          final other = device([team('X', key: 9)], radio(slot: 3));
          final joined = JoinPlan(other, l).after;
          expect(
            DeviceSettings.idOf(joined.main!.settings),
            DeviceSettings.idOf(after.main!.settings),
          );
          expect(joined.slot, after.slot);
        }
      }
    });

    test('a new private key every time', () {
      final keys = {
        for (var i = 0; i < 50; i++)
          NewTeam.create('A', d).channels.single.psk.join(','),
      };
      expect(keys, hasLength(50));
      final s = NewTeam.create('A', d).channels.single;
      expect(s.psk, hasLength(32));
      expect(DeviceSettings.isPublic(s), isFalse);
      expect('${NewTeam.create('A', d)}', 'TeamLink');
    });

    test('keeps the old team, the radio settings and the power', () {
      final p = JoinPlan(d, NewTeam.create('New', d));
      expect(p.after.inUse.map((s) => s.name), ['New', 'Old']);
      expect(p.removed, isEmpty);
      expect(p.changesRadio, isFalse);
      expect(p.after.sameRadio(d), isTrue);
      expect(p.after.lora.txPower, 13);
      expect(p.positionTo!.name, 'New');
    });

    test('an automatic slot does not jump with the new name', () {
      final auto = device([team('Old')], radio(slot: 0));
      expect(JoinPlan(auto, NewTeam.create('New', auto)).after.slot, auto.slot);
    });

    test('a device that was never set up gets Japan', () {
      final fresh = device(
        [
          ChannelSettings(psk: [1]),
        ],
        Config_LoRaConfig(
          usePreset: true,
          txEnabled: true,
          hopLimit: 3,
          txPower: 5,
        ),
      );
      expect(NewTeam.checkDevice(fresh), isNull);
      final after = JoinPlan(fresh, NewTeam.create('New', fresh)).after;
      expect(after.lora.region, Config_LoRaConfig_RegionCode.JP);
      expect(after.slot, slotOf(radio(slot: 0), 'New'));
      expect(after.lora.txPower, 5);
      expect(TeamLink.invite(after)!.lora, isNotNull);
      expect(fresh.lora.region, Config_LoRaConfig_RegionCode.UNSET);
    });

    test('says when it cannot be done', () {
      expect(
        NewTeam.checkDevice(
          device([for (var i = 1; i < 9; i++) team('T$i', key: i)]),
        ),
        NewTeamProblem.noPlace,
      );
      final again = NewTeam.create('New', d);
      final full = device([
        again.channels.single,
        for (var i = 1; i < 8; i++) team('T$i', key: i),
      ]);
      expect(NewTeam.checkDevice(full), NewTeamProblem.noPlace);
      expect(NewTeam.checkDevice(full, again: again), isNull);
      expect(
        NewTeam.checkDevice(
          device([team('A')], radio(region: Config_LoRaConfig_RegionCode.US)),
        ),
        NewTeamProblem.otherCountry,
      );
      for (final c in [
        radio(preset: ModemPreset.LONG_TURBO),
        radio()..usePreset = false,
        radio()..overrideFrequency = 923.9,
        Config_LoRaConfig(),
      ]) {
        expect(
          NewTeam.checkDevice(device([team('A')], c)),
          NewTeamProblem.unusualRadio,
        );
      }
    });
  });

  group('screens', () {
    late Directory folder;
    late SimulatedLink link;
    late AppController c;
    setUp(() => folder = Directory.systemTemp.createTempSync());
    tearDown(() => folder.deleteSync(recursive: true));

    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 2500 && !ok(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      expect(ok(), isTrue, reason: 'too slow');
    }

    /// Opens the team page of the whole app with a connected device.
    Future<void> open(
      WidgetTester t,
      L10n l, {
      HardwareModel model = HardwareModel.TRACKER_T1000_E,
    }) async {
      c = AppController(
        folder,
        makeLink: (_) => link = SimulatedLink(
          delay: const Duration(milliseconds: 1),
          model: model,
        ),
        makeWriter: (s) =>
            SettingsWriter(s, quietTime: const Duration(milliseconds: 100)),
      );
      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
      await until(() => c.isReady);
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: Locale(l.localeName),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pump();
      await t.tap(find.text(l.tabTeam).last);
      await t.pump();
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      c.dispose();
    }

    Future<void> settle(WidgetTester t) async {
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
    }

    Future<void> press(WidgetTester t, String text) async {
      final f = find.ancestor(
        of: find.text(text),
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      await t.scrollUntilVisible(
        f,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await t.pump();
      await t.tap(f);
      await settle(t);
    }

    Future<void> name(WidgetTester t, L10n l, String name) async {
      await t.tap(find.text(l.createTeam));
      await settle(t);
      await t.enterText(find.byType(TextField), name);
      await t.pump();
    }

    TeamLink shown(WidgetTester t) =>
        TeamLink.parse(t.widget<QrView>(find.byType(QrView)).data);

    for (final lang in ['ja', 'en']) {
      for (final dark in [false, true]) {
        testWidgets('from the name to the invitation, $lang, dark: $dark', (
          t,
        ) async {
          t.view.physicalSize = const Size(320, 640);
          t.view.devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = 1.5;
          t.platformDispatcher.platformBrightnessTestValue = dark
              ? Brightness.dark
              : Brightness.light;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearAllTestValues);
          final l = lookupL10n(Locale(lang));
          await t.runAsync(() async {
            await open(t, l);
            await name(t, l, '山岳会東');
            expect(find.text(l.teamNameTooLong), findsOneWidget);
            expect(find.text('12 / 11'), findsOneWidget);
            final next = find.widgetWithText(FilledButton, l.next);
            expect(t.widget<FilledButton>(next).onPressed, isNull);
            await t.enterText(find.byType(TextField), ' 登山隊　');
            await t.pump();
            await press(t, l.next);
            expect(find.text(l.createQuestion('登山隊')), findsOneWidget);
            for (final text in [
              l.newKeyNote,
              l.staysOn('Trial'),
              l.switchBack,
              l.positionExact('登山隊'),
              l.restartNote,
            ]) {
              await t.scrollUntilVisible(
                find.text(text),
                50,
                scrollable: find.byType(Scrollable).last,
              );
            }
            await press(t, l.create);
            await until(() => !c.changing);
            await settle(t);
            expect(find.byType(InviteScreen), findsOneWidget);
            expect(find.text(l.inviteTo('登山隊')), findsOneWidget);
            await t.scrollUntilVisible(
              find.byType(QrView),
              100,
              scrollable: find.byType(Scrollable).last,
            );
            expect(shown(t).channels.single.psk, link.saved.main!.settings.psk);
            expect(link.saved.inUse.map((s) => s.name), ['登山隊', 'Trial']);
            expect(link.saved.lora.txPower, 13);
            // Back leads to the team, not to the question.
            t.state<NavigatorState>(find.byType(Navigator).first).pop();
            await settle(t);
            expect(find.byType(CreateTeamScreen), findsNothing);
            expect(find.text(l.otherTeams), findsOneWidget);
            await close(t);
          });
        });
      }
    }

    List<int> key() => link.sent
        .where((m) => m.hasPacket())
        .map((m) => AdminMessage.fromBuffer(m.packet.decoded.payload))
        .where((a) => a.hasSetChannel() && a.setChannel.settings.name == 'New')
        .last
        .setChannel
        .settings
        .psk;

    Future<void> run(WidgetTester t, String button) async {
      await press(t, button);
      await until(() => !c.changing);
      await settle(t);
    }

    Future<void> back(WidgetTester t) async {
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle(t);
    }

    testWidgets('partly written, then out of reach, then again', (t) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        await press(t, l.next);
        link.loseAfterChanges = 2; // One of the two channels is written.
        await run(t, l.create);
        expect(find.text(l.writePartly), findsOneWidget);
        expect(find.text(l.nowUnsaved('Trial')), findsOneWidget);
        expect(link.saved.main!.settings.name, 'Trial');

        link.leave();
        await until(() => !c.isReady);
        await settle(t);
        expect(find.text(l.nowUnknown), findsOneWidget);
        link.comeBack();
        await until(() => c.isReady);
        await settle(t);

        await run(t, l.tryAgain);
        expect(find.byType(InviteScreen), findsOneWidget);
        expect(link.saved.inUse.map((s) => s.name), ['New', 'Trial']);
        expect(shown(t).channels.single.psk, link.saved.main!.settings.psk);
        await close(t);
      });
    });

    testWidgets('refused twice: the old team is in use, nothing else', (
      t,
    ) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        await press(t, l.next);
        for (final button in [l.create, l.tryAgain]) {
          link.loseAfterChanges = 0;
          await run(t, button);
          expect(find.text(l.writeUnchanged), findsOneWidget);
          expect(find.text(l.nowInUse('Trial')), findsOneWidget);
        }
        await close(t);
      });
    });

    testWidgets('not saved: going back keeps the key and what undo means', (
      t,
    ) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        await press(t, l.next);
        link.ignoreCommits = 2;
        await run(t, l.create);
        expect(find.text(l.writeUnsure), findsOneWidget);
        expect(find.text(l.nowUnsaved('New')), findsOneWidget);
        final first = key();

        await back(t);
        await press(t, l.next);
        link.ignoreCommits = 2;
        await run(t, l.create);
        expect(find.text(l.writeUnsure), findsOneWidget);
        await run(t, l.undo);
        expect(find.text(l.undone), findsOneWidget);
        expect(link.saved.inUse.map((s) => s.name), ['Trial']);

        await back(t);
        await press(t, l.next);
        await run(t, l.create);
        expect(find.byType(InviteScreen), findsOneWidget);
        expect(link.saved.main!.settings.psk, first);
        await close(t);
      });
    });

    testWidgets('saved, but not as wanted: never says "old settings"', (
      t,
    ) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        await press(t, l.next);
        DeviceSettings other(DeviceSettings d) =>
            DeviceSettings(d.channels, d.lora.deepCopy()..hopLimit = 2);
        link.adjust = other;
        await run(t, l.create);
        expect(find.text(l.writePartly), findsOneWidget);
        expect(find.text(l.nowInUse('New')), findsOneWidget);
        link.adjust = null;
        for (final button in [l.tryAgain, l.undo]) {
          link.loseAfterChanges = 0;
          await run(t, button);
          expect(find.text(l.writePartly), findsOneWidget, reason: button);
        }

        await run(t, l.tryAgain); // Still the undo.
        expect(find.text(l.undone), findsOneWidget);
        expect(link.saved.inUse.map((s) => s.name), ['Trial']);
        expect(link.saved.lora.hopLimit, 3);

        // The team is there although a value differs: on to the invitation.
        await back(t);
        await press(t, l.next);
        link.adjust = other;
        await run(t, l.create);
        await back(t);
        await press(t, l.next);
        expect(find.text(l.alreadyIn('New')), findsOneWidget);
        await press(t, l.invite);
        expect(find.byType(InviteScreen), findsOneWidget);
        await close(t);
      });
    });

    testWidgets('an undo that fails does not claim the old settings', (
      t,
    ) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        t
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    JoinConfirmScreen(c, TeamLink([team('Trial', key: 7)])),
              ),
            );
        await settle(t);
        await run(t, l.join);
        link.loseAfterChanges = 0;
        await run(t, l.undo);
        expect(find.text(l.undoFailed), findsOneWidget);
        expect(find.text(l.writeUnchanged), findsNothing);
        // Two teams with this name: says which one.
        expect(find.text(l.nowInUse(l.newOne('Trial'))), findsOneWidget);
        await close(t);
      });
    });

    testWidgets('no key in the log or on the disk', (t) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        await press(t, l.next);
        await press(t, l.create);
        await until(() => !c.changing);
        await settle(t);
        link.receiveText(id: 9);
        await until(() => c.teamMessages.isNotEmpty);
        final key = link.saved.main!.settings.psk;
        final data = '${shown(t).toUri()}'.split('#').last;
        await close(t);
        final files = folder.listSync().whereType<File>().toList();
        expect(files.map((f) => f.path).join(), contains('log.jsonl'));
        for (final f in files) {
          final all = String.fromCharCodes(f.readAsBytesSync());
          expect(all, isNot(contains(String.fromCharCodes(key))));
          expect(all, isNot(contains(key.join(', '))));
          expect(all, isNot(contains(key.join(','))));
          expect(all, isNot(contains(data)));
          expect(all, isNot(contains('meshtastic.org/e/')));
        }
      });
    });

    testWidgets('kana that will become kanji are not too long yet', (t) async {
      final l = lookupL10n(const Locale('ja'));
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'x');
        final next = find.widgetWithText(FilledButton, l.next);
        for (final composing in [true, false]) {
          t.testTextInput.updateEditingValue(
            TextEditingValue(
              text: 'やまなか',
              selection: const TextSelection.collapsed(offset: 4),
              composing: composing
                  ? const TextRange(start: 0, end: 4)
                  : TextRange.empty,
            ),
          );
          await t.pump();
          expect(
            find.text(l.teamNameTooLong),
            composing ? findsNothing : findsOneWidget,
          );
          expect(t.widget<FilledButton>(next).onPressed, isNull);
        }
        // Some keyboards compose every Latin word.
        t.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'admin',
            composing: TextRange(start: 0, end: 5),
          ),
        );
        await t.pump();
        expect(find.text(l.teamNameReserved), findsOneWidget);
        await close(t);
      });
    });

    testWidgets('the team page has room on its side', (t) async {
      t.view.physicalSize = const Size(667, 375);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.runAsync(() async {
        await open(t, lookupL10n(const Locale('ja')));
        expect(t.takeException(), isNull);
        await close(t);
      });
    });

    testWidgets('another model is not changed', (t) async {
      final l = lookupL10n(const Locale('en'));
      await t.runAsync(() async {
        await open(t, l, model: HardwareModel.HELTEC_V3);
        await name(t, l, 'New');
        await press(t, l.next);
        expect(find.text(l.onlyT1000), findsOneWidget);
        final create = find.widgetWithText(FilledButton, l.create);
        expect(t.widget<FilledButton>(create).onPressed, isNull);
        await close(t);
      });
    });

    testWidgets('losing the connection keeps the name', (t) async {
      final l = lookupL10n(const Locale('en'));
      final handle = t.ensureSemantics();
      await t.runAsync(() async {
        await open(t, l);
        await name(t, l, 'New');
        expect(find.bySemanticsLabel(l.teamNameUsed(3, 11)), findsOneWidget);
        link.leave();
        await until(() => !c.isReady);
        await t.pump();
        expect(find.text(l.deviceNeeded), findsOneWidget);
        expect(find.text('New'), findsOneWidget);
        await close(t);
      });
      handle.dispose();
    });
  });
}
