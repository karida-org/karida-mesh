import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/device_line.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/map_buttons.dart';
import 'package:karida_mesh/app/map/waypoints/send_waypoint.dart';
import 'package:karida_mesh/app/map/waypoints/waypoint_panel.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/side_tabs.dart';
import 'package:karida_mesh/data/waypoint.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

/// A phone or a tablet held sideways: tabs and panels at the sides.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late AppController c;
  late L10n l;
  late Waypoint w;
  late SimulatedLink link;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  const phone = Size(844, 390), upright = Size(390, 844);

  Future<void> open(
    WidgetTester t, {
    Size size = phone,
    String lang = 'en',
    double scale = 1,
    FakeViewPadding padding = const FakeViewPadding(left: 58, top: 24),
  }) async {
    t.view
      ..physicalSize = size
      ..padding = padding
      ..viewPadding = padding
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('mesh/phone'),
          (m) async => throw MissingPluginException(),
        );
    l = lookupL10n(Locale(lang));
    c = AppController(
      folder,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
    addTearDown(c.dispose);
    await t.runAsync(() async {
      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
      for (var i = 0; i < 1500 && !c.isReady; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    });
    c.rules.accept();
    final n = c.waypoints.save(
      Waypoint(
        lat: 35.45,
        lon: 139.16,
        name: 'Big cedar',
        note: 'Water is behind it',
        kind: WaypointKind.meeting,
        made: DateTime.now(),
      ),
    );
    w = c.waypoints.all().firstWhere((w) => w.id == n);
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: Locale(lang),
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> choose(WidgetTester t) async {
    SimpleMap.last.onPin!(w.id);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Rect rect(WidgetTester t, Finder f) => t.getRect(f);

  testWidgets('tabs at the side, and every one opens', (t) async {
    await open(t);
    expect(find.byType(NavigationBar), findsNothing);
    final tabs = rect(t, find.byType(SideTabs));
    // Next to the camera of the phone, over the whole height.
    expect((tabs.left, tabs.top, tabs.bottom), (0, 0, 390));
    expect(tabs.width, inInclusiveRange(58 + 74, 58 + 90));
    expect(rect(t, find.byType(SimpleMap)).left, tabs.right);
    expect(rect(t, find.byType(SimpleMap)).height, greaterThan(300));
    for (final tab in [l.tabMessages, l.tabTeam, l.tabDevices, l.tabMap]) {
      await tap(t, find.text(tab).first);
      expect(find.byType(DeviceLine), findsOneWidget);
    }
    await close(t);
  });

  for (final (size, side) in const [
    (Size(667, 375), true),
    (Size(1133, 744), true),
    // Too narrow for something beside the map.
    (Size(568, 320), false),
    (Size(744, 1133), false),
  ]) {
    testWidgets('at the side or not: $size', (t) async {
      await open(t, size: size, padding: FakeViewPadding.zero);
      expect(find.byType(SideTabs), side ? findsOneWidget : findsNothing);
      await choose(t);
      final panel = rect(t, find.byType(WaypointPanel));
      if (side) {
        expect((panel.top, panel.height), (0, size.height));
        expect(
          (panel.width, panel.right),
          (size.width < 672 ? size.width / 2 : 336, size.width),
        );
      } else {
        expect((panel.left, panel.width), (0, size.width));
      }
      await close(t);
    });
  }

  for (final (lang, scale) in [('en', 1.0), ('ja', 1.0), ('en', 2.0)]) {
    testWidgets('a panel beside the map, $lang $scale', (t) async {
      await open(t, lang: lang, scale: scale);
      MapCamera? to;
      SimpleMap.last.mover.onGo = (x) => to = x;
      await choose(t);
      final panel = rect(t, find.byType(WaypointPanel));
      expect(panel, const Rect.fromLTRB(844 - 336, 0, 844, 390));
      // The line at the top and the buttons stay, next to the panel.
      expect(
        rect(t, find.byType(DeviceLine)).right,
        lessThanOrEqualTo(panel.left),
      );
      for (final name in [l.mapType, l.showOwn, l.view3d]) {
        final button = rect(t, find.byTooltip(name));
        expect(button.right, lessThan(panel.left));
        expect(button.bottom, lessThanOrEqualTo(390));
      }
      expect(find.text(l.records), findsOneWidget);
      // The button is there without scrolling.
      final send = rect(t, find.text(l.sendToTeam));
      expect(send.bottom, lessThan(390));
      expect(send.top, greaterThan(390 / 2));
      // The point is in the middle of the free part.
      final map = rect(t, find.byType(SimpleMap));
      final metres = distance(to!.at, Spot(to!.at.lat, 139.16));
      final left = pointsFor(metres, 35.45, to!.zoom);
      expect(map.center.dx - left, closeTo((map.left + panel.left) / 2, 1));
      expect(to!.at.lat, closeTo(35.45, 1e-6));

      // The question takes the same place.
      await tap(t, find.text(l.sendToTeam));
      expect(find.text(l.sendToTeamAsk), findsOneWidget);
      final options = rect(t, find.byType(SendOptions));
      expect(options.left, greaterThan(panel.left));
      final go = rect(t, find.text(l.send));
      expect(go.bottom, lessThan(390));
      expect(rect(t, find.text(l.cancel)).right, lessThan(go.left));
      await tap(t, find.text(l.cancel));
      expect(find.text(l.sendToTeamAsk), findsNothing);
      expect(find.byType(WaypointPanel), findsOneWidget);
      await close(t);
    });
  }

  testWidgets('writing a message: the whole field is there', (t) async {
    await open(t);
    await tap(t, find.text(l.tabMessages).first);
    await t.tap(find.byType(TextField));
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final field = rect(t, find.byType(TextField));
    expect(field.top, greaterThanOrEqualTo(24));
    expect(field.bottom, lessThanOrEqualTo(390 - 260));
    expect(t.testTextInput.isVisible, isTrue);
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    expect(find.byType(DeviceLine), findsOneWidget);
    await close(t);
  });

  testWidgets('the camera on the right: nothing is below it', (t) async {
    await open(t, padding: const FakeViewPadding(right: 58, top: 24));
    expect(
      rect(t, find.byTooltip(l.mapType)).right,
      lessThanOrEqualTo(844 - 58),
    );
    expect(rect(t, find.byType(SimpleMap)).right, 844);
    await choose(t);
    final panel = rect(t, find.byType(WaypointPanel));
    expect((panel.left, panel.right), (844 - 58 - 336, 844));
    final close_ = rect(
      t,
      find.descendant(
        of: find.byType(WaypointPanel),
        matching: find.byTooltip(l.close),
      ),
    );
    expect(close_.right, lessThan(844 - 58));
    expect(close_.top, greaterThan(24));
    await close(t);
  });

  testWidgets('turned while a question is open', (t) async {
    await open(t);
    await choose(t);
    await tap(t, find.text(l.sendToTeam));
    await tap(t, find.text(l.untilNone));
    MapCamera? to;
    SimpleMap.last.mover.onGo = (x) => to = x;
    bool never() =>
        t.widget<SendOptions>(find.byType(SendOptions)).until ==
        ShowUntil.never;
    t.view
      ..physicalSize = upright
      ..padding = const FakeViewPadding(top: 58);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(never(), isTrue);
    expect(find.byType(SideTabs), findsNothing);
    expect(rect(t, find.byType(SendOptions)).left, lessThan(40));
    // The point is above the panel now, and no longer beside it.
    expect(to!.at.lon, closeTo(139.16, 1e-6));
    expect(to!.at.lat, lessThan(35.45));
    t.view
      ..physicalSize = phone
      ..padding = const FakeViewPadding(left: 58, top: 24);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(never(), isTrue);
    expect(rect(t, find.byType(SendOptions)).left, greaterThan(844 - 336));
    expect(to!.at.lat, closeTo(35.45, 1e-6));
    await close(t);
  });

  testWidgets('the page beside a sheet can still be used', (t) async {
    await open(t);
    await tap(t, find.text(l.records));
    expect(find.text(l.setHere), findsOneWidget);
    // Its own button is not needed now.
    expect(
      find.descendant(
        of: find.byType(MapButtons),
        matching: find.text(l.records),
      ),
      findsNothing,
    );
    // Moving the map leaves it open.
    final map = rect(t, find.byType(SimpleMap));
    await t.dragFrom(
      Offset(map.left + 200, map.center.dy),
      const Offset(80, 0),
    );
    await t.pumpAndSettle();
    expect(find.text(l.setHere), findsOneWidget);
    // Another button closes it and opens its own.
    await tap(t, find.byTooltip(l.mapType));
    expect(find.text(l.setHere), findsNothing);
    expect(find.text(l.mapKarida), findsOneWidget);
    // So does another tab.
    await tap(t, find.text(l.tabTeam).first);
    expect(find.text(l.mapKarida), findsNothing);
    await tap(t, find.text(l.tabMap).first);
    // And "back".
    await tap(t, find.text(l.records));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text(l.setHere), findsNothing);
    expect(find.text(l.records), findsOneWidget);
    await close(t);
  });

  testWidgets('a tap next to the question closes only that', (t) async {
    await open(t);
    await choose(t);
    await tap(t, find.text(l.sendToTeam));
    final map = rect(t, find.byType(SimpleMap));
    await t.tapAt(Offset(map.left + 200, map.center.dy));
    SimpleMap.last.onGround();
    await t.pumpAndSettle();
    expect(find.text(l.sendToTeamAsk), findsNothing);
    expect(find.byType(WaypointPanel), findsOneWidget);
    expect(link.sent.any((m) => m.hasPacket()), isFalse);
    await close(t);
  });

  testWidgets('the device sheet is beside the map too', (t) async {
    await open(t);
    await tap(t, find.byType(DeviceLine));
    final more = rect(t, find.text(l.allDetails));
    expect(more.left, greaterThan(844 - 336));
    expect(rect(t, find.byTooltip(l.mapType)).right, lessThan(844 - 336));
    await tap(t, find.text(l.allDetails));
    expect(find.text(l.allDetails), findsNothing);
    await close(t);
  });

  testWidgets('the device sheet over a panel, twice, and a tap next to it', (
    t,
  ) async {
    await open(t);
    await choose(t);
    await tap(t, find.byType(DeviceLine));
    // Chosen without a finger on the screen: not hidden below the sheet.
    await choose(t);
    expect(find.text(l.allDetails), findsNothing);
    await tap(t, find.byType(DeviceLine));
    // The tap closes it, and opens it again.
    await tap(t, find.byType(DeviceLine));
    expect(find.text(l.allDetails), findsOneWidget);
    expect(rect(t, find.byTooltip(l.mapType)).right, lessThan(844 - 336));
    final map = rect(t, find.byType(SimpleMap));
    await t.tapAt(Offset(map.left + 200, map.center.dy));
    SimpleMap.last.onGround();
    await t.pumpAndSettle();
    expect(find.text(l.allDetails), findsNothing);
    expect(find.byType(WaypointPanel), findsOneWidget);
    await close(t);
  });

  testWidgets('with a screen reader', (t) async {
    final handle = t.ensureSemantics();
    await open(t);
    await tap(t, find.text(l.records));
    final sheet = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.scopesRoute == true &&
          w.properties.label == 'Dialog',
    );
    expect(
      find.ancestor(of: find.text(l.setHere), matching: sheet),
      findsOneWidget,
    );
    // It taps without a finger on the screen.
    t.semantics.tap(
      find.semantics.byPredicate((n) => n.tooltip == l.searchPlace),
    );
    await t.pumpAndSettle();
    expect(find.byType(DeviceLine), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(DeviceLine), findsOneWidget);
    expect(find.text(l.setHere), findsNothing);
    handle.dispose();
    await close(t);
  });

  testWidgets('turned after the map was moved: it stays there', (t) async {
    await open(t);
    await choose(t);
    final map = rect(t, find.byType(SimpleMap));
    await t.dragFrom(
      Offset(map.left + 150, map.center.dy),
      const Offset(60, 20),
    );
    MapCamera? to;
    SimpleMap.last.mover.onGo = (x) => to = x;
    t.view
      ..physicalSize = upright
      ..padding = const FakeViewPadding(top: 58);
    await t.pumpAndSettle();
    expect(to, isNull);
    await close(t);
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('all of "Records" fits, $lang', (t) async {
      await open(t, lang: lang, size: const Size(923, 411));
      await tap(t, find.text(l.records));
      expect(rect(t, find.text(l.waypoints)).bottom, lessThan(411));
      // Not moved by the camera on the other side.
      expect(
        rect(t, find.byIcon(Icons.place_outlined)).left,
        closeTo(923 - 336 + 20, 1),
      );
      expect(rect(t, find.text(l.setHere)).top, greaterThan(24));
      await close(t);
    });

    testWidgets('very low and very large letters, $lang', (t) async {
      await open(
        t,
        lang: lang,
        size: const Size(640, 340),
        scale: 2,
        padding: const FakeViewPadding(top: 24),
      );
      await choose(t);
      await tap(t, find.text(l.sendToTeam));
      await tap(t, find.text(l.cancel));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.text(l.records));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.byTooltip(l.mapType));
      await close(t);
    });
  }
}
