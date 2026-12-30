import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/other_teams_screen.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'team_test.dart' show team;

void main() {
  for (final lang in ['ja', 'en']) {
    testWidgets('remove a team and undo it on a small phone, $lang', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      final l = lookupL10n(Locale(lang));

      late SimulatedLink link;
      await t.runAsync(() async {
        final c = AppController(
          folder,
          makeLink: (_) =>
              link = SimulatedLink(delay: const Duration(milliseconds: 1)),
          makeWriter: (s) =>
              SettingsWriter(s, quietTime: const Duration(milliseconds: 100)),
        );
        Future<void> until(bool Function() ok) async {
          for (var i = 0; i < 2500 && !ok(); i++) {
            await Future<void>.delayed(const Duration(milliseconds: 2));
          }
          expect(ok(), isTrue, reason: 'too slow');
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          expect(t.takeException(), isNull);
        }

        Future<void> press(String text) async {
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
          await t.pump();
        }

        List<String> names() => [
          for (final s in c.data!.settings.inUse) s.name,
        ];

        await c.begin();
        await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
        await until(() => c.isReady);
        await c.change(
          JoinPlan(
            c.data!.settings,
            TeamLink([
              team('Two', key: 7),
              team('Mid', key: 8),
              team('End', key: 9),
            ]),
          ).after,
        );
        await until(() => c.isReady && !c.changing);
        final before = c.data!.settings;
        final all = names();
        expect(all.first, 'Two');
        const gone = 'Mid'; // There are others after it.
        final startsBefore = link.starts;

        Widget app(Widget home, Key key) => MaterialApp(
          key: key,
          theme: MeshTheme.light,
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: home,
        );
        await t.pumpWidget(app(OtherTeamsScreen(c), UniqueKey()));
        await until(() => true);
        expect(find.text('Two'), findsNothing, reason: 'it is in use');
        await t.tap(find.byTooltip(l.removeNamed(gone)));
        await until(() => true);
        expect(find.text(l.removeQuestion(gone)), findsOneWidget);
        expect(find.text(l.goesAway(gone)), findsOneWidget);
        expect(names(), all, reason: 'nothing happens before the yes');

        final button = find.widgetWithText(FilledButton, l.remove);
        await t.scrollUntilVisible(
          button,
          100,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text(l.restartNote), findsNothing);
        await press(l.remove);
        await until(() => !c.changing);
        expect(link.starts, startsBefore, reason: 'no restart');
        expect(find.text(l.removed(gone)), findsOneWidget);
        expect(find.text(l.removedNote), findsOneWidget);
        await t.scrollUntilVisible(
          find.textContaining(l.undoRestarts),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        expect(names(), [...all]..remove(gone));

        await press(l.undo);
        await until(() => !c.changing);
        expect(find.text(l.undone), findsOneWidget);
        expect(c.data!.settings.sameAs(before), isTrue);

        // The connection ends in the middle. Nobody else's key is lost.
        await t.pumpWidget(app(OtherTeamsScreen(c), UniqueKey()));
        await until(() => true);
        await t.tap(find.byTooltip(l.removeNamed(gone)));
        await until(() => true);
        link.loseAfterChanges = 2;
        await press(l.remove);
        await until(() => !c.changing && c.isReady);
        expect(find.text(l.removed(gone)), findsNothing);
        expect(names().toSet(), containsAll([...all]..remove(gone)));
        await press(l.undo);
        await until(() => !c.changing);
        expect(c.data!.settings.sameAs(before), isTrue);

        // Another app adds a team while the page is open: no undo over it.
        await t.pumpWidget(app(OtherTeamsScreen(c), UniqueKey()));
        await until(() => true);
        await t.tap(find.byTooltip(l.removeNamed(gone)));
        await until(() => true);
        await press(l.remove);
        await until(() => !c.changing);
        await c.change(
          JoinPlan(c.data!.settings, TeamLink([team('Else', key: 5)])).after,
        );
        await until(() => c.isReady);
        expect(find.text(l.changedElsewhere), findsOneWidget);
        expect(find.text(l.undo), findsNothing);

        // An earlier change was cut off: only now the device has to restart.
        c.session!.editing = true;
        await t.pumpWidget(
          app(
            JoinConfirmScreen(
              c,
              TeamLink([team('End', key: 9)]),
              alreadyThere: true,
              remove: true,
            ),
            UniqueKey(),
          ),
        );
        await until(() => true);
        await t.scrollUntilVisible(
          find.text(l.restartNote),
          100,
          scrollable: find.byType(Scrollable).last,
        );

        // It is in use now, or gone, although the page still offers it.
        for (final (name, key, text) in [
          ('Else', 5, l.teamInUse('Else')),
          (gone, 8, l.teamGone(gone)),
        ]) {
          await t.pumpWidget(
            app(
              JoinConfirmScreen(
                c,
                TeamLink([team(name, key: key)]),
                alreadyThere: true,
                remove: true,
              ),
              UniqueKey(),
            ),
          );
          await until(() => true);
          expect(find.text(text), findsOneWidget);
          expect(find.text(l.remove), findsNothing);
        }
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }
}
