import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'team_test.dart' show device, team;

/// Another app changes the device while our page is open. Undo and trying
/// again must not take that back without a word.
void main() {
  final l = lookupL10n(const Locale('en'));
  final start = device([
    team('Two', key: 7, precision: 32),
    team('Mid', key: 8),
    team('End', key: 9),
  ]);
  final mid = TeamLink([team('Mid', key: 8)]);

  void run(
    String name,
    Future<void> Function(
      WidgetTester t,
      AppController c,
      SimulatedLink link,
      Future<void> Function(Widget) show,
      Future<void> Function(String) press,
    )
    body,
  ) => testWidgets(name, (t) async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    await t.runAsync(() async {
      final link = SimulatedLink(delay: const Duration(milliseconds: 1));
      link.saved = link.current = start;
      final c = AppController(
        folder,
        makeLink: (_) => link,
        makeWriter: (s) =>
            SettingsWriter(s, quietTime: const Duration(milliseconds: 100)),
      );
      Future<void> calm() async {
        for (var i = 0; i < 2500 && (c.changing || !c.isReady); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        expect(c.isReady && !c.changing, isTrue, reason: 'too slow');
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
      }

      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
      await calm();
      await body(
        t,
        c,
        link,
        (page) async {
          await t.pumpWidget(
            MaterialApp(
              theme: MeshTheme.light,
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              home: page,
            ),
          );
          await calm();
        },
        (text) async {
          await t.scrollUntilVisible(
            find.text(text),
            100,
            scrollable: find.byType(Scrollable).last,
          );
          await t.tap(find.text(text).last);
          await t.pump();
          await calm();
        },
      );
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  /// As another app would do it.
  Future<void> elsewhere(
    WidgetTester t,
    AppController c,
    DeviceSettings target,
  ) async {
    expect(await c.change(target), WriteResult.done);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  void refused() {
    expect(find.text(l.changedElsewhere), findsOneWidget);
    expect(find.text(l.undo), findsNothing);
    expect(find.text(l.tryAgain), findsNothing);
  }

  run('the team to remove is in use now', (t, c, link, show, press) async {
    await show(JoinConfirmScreen(c, mid, alreadyThere: true, remove: true));
    link.loseAfterChanges = 0;
    await press(l.remove);
    expect(find.text(l.tryAgain), findsOneWidget);
    await elsewhere(t, c, JoinPlan(c.data!.settings, mid).after);
    refused();
  });

  run('the position is not shared any more', (t, c, link, show, press) async {
    await show(JoinConfirmScreen(c, mid, alreadyThere: true, remove: true));
    await press(l.remove);
    expect(find.text(l.undo), findsOneWidget);
    final now = c.data!.settings;
    await elsewhere(
      t,
      c,
      DeviceSettings([
        for (final x in now.channels)
          x.role == Channel_Role.PRIMARY
              ? (x.deepCopy()..settings.moduleSettings.positionPrecision = 0)
              : x,
      ], now.lora),
    );
    refused();
  });

  run('a team came between two tries', (t, c, link, show, press) async {
    final before = c.data!.settings;
    await elsewhere(
      t,
      c,
      JoinPlan(before, TeamLink([team('Else', key: 5)])).after,
    );
    final link2 = TeamLink([team('New', key: 6)]);
    await show(JoinConfirmScreen(c, link2, before: before));
    await press(l.join);
    await press(l.undo);
    expect(find.text(l.undone), findsOneWidget);
    expect(c.data!.settings.inUse.map((s) => s.name), [
      'Else',
      'Two',
      'Mid',
      'End',
    ]);
  });

  run('cut off, and nobody else was there: undo and try again', (
    t,
    c,
    link,
    show,
    press,
  ) async {
    await show(JoinConfirmScreen(c, mid, alreadyThere: true, remove: true));
    for (final n in [0, 1]) {
      link.loseAfterChanges = n;
      await press(n == 0 ? l.remove : l.tryAgain);
      expect(find.text(l.changedElsewhere), findsNothing, reason: '$n');
      expect(find.text(l.tryAgain), findsOneWidget, reason: '$n');
    }
    link.restart(); // What was written stays.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await t.pump();
    expect(find.text(l.changedElsewhere), findsNothing);
    await press(l.tryAgain);
    expect(find.text(l.removed('Mid')), findsOneWidget);
    await press(l.undo);
    expect(c.data!.settings.sameAs(start), isTrue);
  });
}
