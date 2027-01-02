import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:karida_mesh/app/account/account_controller.dart';
import 'package:karida_mesh/app/account/account_scope.dart';
import 'package:karida_mesh/app/account/cloud_settings.dart';
import 'package:karida_mesh/app/account/session_store.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/map_input.dart';
import 'package:karida_mesh/app/map/plans/plan_bar.dart';
import 'package:karida_mesh/app/map/plans/plan_point_panel.dart';
import 'package:karida_mesh/app/map/waypoints/waypoint_kinds.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/plans/plans_controller.dart';
import 'package:karida_mesh/app/plans/plans_scope.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart' as mesh;
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_cloud.dart';
import 'plan_cloud.dart';
import 'simple_areas.dart';
import 'simple_map.dart';

class _Store implements SessionStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String text, {bool fresh = false}) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late AppController c;
  late PlanCloud cloud;
  late Login login;
  late PlansController plans;
  late AccountController account;
  late SimulatedLink link;
  late SimpleAreas areas;
  late L10n l;

  Future<void> wait(WidgetTester t, bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await t.pump();
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Future<void> settle(WidgetTester t) async {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> tap(WidgetTester t, String text) async {
    final f = find.text(text).last;
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await settle(t);
  }

  /// A small phone with large letters.
  Future<void> open(
    WidgetTester t, {
    String lang = 'en',
    bool device = false,
    String? person = 'a',
  }) async {
    t.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('mesh/phone'),
          (m) async => throw MissingPluginException(),
        );
    l = lookupL10n(Locale(lang));
    folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    areas = SimpleAreas();
    c = AppController(
      folder,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
    await t.runAsync(c.begin);
    login = Login()..person = person;
    account = AccountController(
      const CloudSettings(
        url: 'https://cloud.test',
        key: 'k',
        site: 'https://site.test',
      ),
      folder: folder,
      log: AppLog(null),
      store: _Store(),
      client: MockClient(FakeCloud().call),
    );
    plans = plansOf(c.kept, cloud, login, log: c.log);
    for (final state in [
      if (t.binding.lifecycleState == AppLifecycleState.paused)
        AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(state);
    }
    await t.pumpWidget(
      AccountScope(
        account,
        child: PlansScope(
          plans,
          child: KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: areas,
          ),
        ),
      ),
    );
    await t.runAsync(account.begin);
    plans.begin();
    await settle(t);
    if (device) {
      await t.runAsync(
        () => c.connect(const MyDevice(SimulatedLink.id, 'Simulated')),
      );
      await wait(t, () => c.isReady);
      c.rules.accept();
    }
    await tap(t, l.tabMap);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(state);
    }
    plans.dispose();
    account.dispose();
    c.dispose();
    await t.pump(const Duration(seconds: 1));
  }

  MapInput map(WidgetTester t) =>
      t.widget<SimpleMap>(find.byType(SimpleMap).first).input;

  /// The bar with the plan covers the buttons of the simple map.
  Future<void> tapPin(WidgetTester t, String name) async {
    map(t).onPin!(map(t).pins.firstWhere((p) => p.name == name).id);
    await settle(t);
  }

  List<mesh.Waypoint> onAir() => [
    for (final m in link.sent)
      if (m.hasPacket() &&
          m.packet.decoded.portnum == PortNum.WAYPOINT_APP &&
          m.packet.to == 0xffffffff)
        mesh.Waypoint.fromBuffer(m.packet.decoded.payload),
  ];

  void drawRidge({double lat = 35.45, bool hut = true}) => cloud.draw(
    '1',
    'Ridge walk',
    day: '2999-01-16',
    note: 'Take water.',
    entries: [
      PlanCloud.point('car', 35.44, 139.15, name: 'Car', symbol: 'parking'),
      if (hut)
        PlanCloud.point('hut', lat, 139.16, name: 'Lunch', symbol: 'hut'),
      PlanCloud.line('way', [(35.44, 139.15), (lat, 139.16)]),
    ],
  );

  setUp(() {
    cloud = PlanCloud();
    drawRidge();
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('from the list to the map, $lang', (t) async {
      cloud.draw('2', 'Empty');
      await open(t, lang: lang);
      await tap(t, l.records);
      expect(find.text(l.recordsAndPlans), findsOneWidget);
      expect(find.textContaining('Ridge walk'), findsOneWidget);
      await tap(t, l.plans);
      expect(find.text(l.plansComing), findsOneWidget);
      expect(find.text(l.plansOther), findsOneWidget);

      await tap(t, 'Empty');
      final show = find.widgetWithText(FilledButton, l.planShow);
      expect(t.widget<FilledButton>(show).onPressed, isNull);
      await t.binding.handlePopRoute();
      await settle(t);

      await tap(t, 'Ridge walk');
      expect(find.text('Take water.'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text(l.planMapSave(13)),
        80,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(l.planMapMissing), findsOneWidget);
      await tap(t, l.planMapSave(13));
      expect(areas.asked.first, startsWith('save Ridge walk'));
      await t.runAsync(() => areas.arrives(1));
      await settle(t);
      await t.runAsync(() => areas.arrives(1));
      await settle(t);
      expect(find.text(l.planMapHere), findsOneWidget);

      await tap(t, l.planShow);
      expect(find.text('Ridge walk'), findsOneWidget);
      expect(map(t).plan!.id, '1');
      expect(map(t).pins.map((p) => (p.name, p.plan, p.team)), [
        ('Car', true, false),
        ('Lunch', true, false),
      ]);
      await tapPin(t, 'Lunch');
      expect(map(t).selectedPin, map(t).pins.last.id);
      expect(find.text(l.kindHut), findsOneWidget);
      // Without a device nobody can send.
      expect(find.text(l.sendToTeam), findsNothing);

      // First the panel goes, then the plan.
      await t.binding.handlePopRoute();
      await settle(t);
      expect(map(t).plan, isNotNull);
      await t.binding.handlePopRoute();
      await settle(t);
      expect(map(t).plan, isNull);
      expect(map(t).pins, isEmpty);
      await close(t);
    });

    testWidgets('not signed in, $lang', (t) async {
      await open(t, lang: lang, person: null);
      await tap(t, l.records);
      expect(find.text(l.plansSignIn), findsOneWidget);
      await tap(t, l.plans);
      expect(find.text(l.plansIntro), findsOneWidget);
      await tap(t, l.signIn);
      expect(find.text(l.accountIntro), findsOneWidget);
      expect(cloud.requests, isEmpty);
      await close(t);
    });
  }

  Future<void> showRidge(WidgetTester t) async {
    await tap(t, l.records);
    await tap(t, l.plans);
    await tap(t, 'Ridge walk');
    await tap(t, l.planShow);
  }

  testWidgets('send a point, move it in the plan, send it again', (t) async {
    await open(t, device: true);
    await showRidge(t);
    await tapPin(t, 'Lunch');
    expect(find.text(l.planNotSent), findsOneWidget);
    await tap(t, l.sendToTeam);
    expect(find.text(l.planSendRest), findsOneWidget);
    expect(onAir(), isEmpty);
    await tap(t, l.send);
    await wait(t, () => onAir().isNotEmpty);
    final first = onAir().single;
    expect((first.name, first.latitudeI), ('Lunch', 354500000));
    await settle(t);
    expect(map(t).pins.where((p) => p.team), hasLength(1));
    expect(find.text(l.planNotSent), findsNothing);

    // Changed in Karida Cloud. Nothing goes out by itself.
    drawRidge(lat: 35.46);
    plans.refresh();
    await settle(t);
    expect(find.text(l.planMoved), findsOneWidget);
    expect(map(t).pins.map((p) => (p.name, p.team)), [
      ('Car', false),
      ('Lunch', false),
      (l.planOldPlace, true),
    ]);
    // The pin has little room, a screen reader says which one it is.
    expect(map(t).pins.last.label(l), contains('Lunch'));
    expect(onAir(), hasLength(1));
    await t.binding.handlePopRoute(); // The panel covers the bar.
    await settle(t);
    await tap(t, l.close);
    expect(map(t).plan, isNull);

    // The team's place, also with the plan closed.
    SimpleMap.last.onPin!(map(t).pins.last.id);
    await settle(t);
    expect(find.text(l.planMoved), findsOneWidget);
    await tap(t, l.sendAgain);
    await tap(t, l.send);
    await wait(t, () => onAir().length == 2);
    expect((onAir().last.id, onAir().last.latitudeI), (first.id, 354600000));
    await settle(t);
    expect(map(t).pins.where((p) => p.team).single.name, 'Lunch');

    // No longer in the plan, and still with the team.
    drawRidge(hut: false);
    plans.refresh();
    await settle(t);
    SimpleMap.last.onPin!(map(t).pins.last.id);
    await settle(t);
    expect(find.text(l.planPointGone), findsOneWidget);
    expect(find.text(l.sendAgain), findsNothing);
    await tap(t, l.deleteForTeam);
    await tap(t, l.deleteForTeam);
    await wait(t, () => onAir().length == 3);
    expect((onAir().last.id, onAir().last.expire), (first.id, 1));
    await settle(t);
    expect(map(t).pins, isEmpty);

    final log = File('${folder.path}/log.jsonl').readAsStringSync();
    expect(log, isNot(contains('Lunch')));
    expect(log, isNot(contains('Ridge')));
    await close(t);
  });

  testWidgets('the panel stays with its point', (t) async {
    await open(t, device: true);
    await showRidge(t);
    await tapPin(t, 'Lunch');
    await tap(t, l.sendToTeam);
    await tap(t, l.send);
    await wait(t, () => onAir().isNotEmpty);
    drawRidge(lat: 35.46);
    plans.refresh();
    await settle(t);

    // Sent again from the old place, which is then gone.
    await tapPin(t, l.planOldPlace);
    expect(map(t).selectedPin, map(t).pins.last.id);
    await tap(t, l.sendAgain);
    await tap(t, l.send);
    await wait(t, () => onAir().length == 2);
    await settle(t);
    expect(find.text(l.planMoved), findsNothing);
    expect(find.text(l.waypointSent), findsOneWidget);
    expect(map(t).selectedPin, map(t).pins.last.id);

    // Closed means closed, also when the plan changes once more.
    await t.binding.handlePopRoute();
    await settle(t);
    drawRidge(lat: 35.47);
    plans.refresh();
    await settle(t);
    expect(map(t).selectedPin, isNull);

    // Removed from the plan while its panel is open.
    await tapPin(t, 'Lunch');
    drawRidge(hut: false);
    plans.refresh();
    await settle(t);
    expect(find.text(l.planPointGone), findsOneWidget);
    cloud.rows.clear();
    plans.refresh();
    await settle(t);
    expect(map(t).plan, isNull);
    expect(find.text(l.planNotHere), findsOneWidget);

    // One that was never sent has nothing left to show.
    drawRidge();
    plans.refresh();
    await settle(t);
    expect(map(t).plan, isNull);
    await t.binding.handlePopRoute();
    await settle(t);
    await showRidge(t);
    await tapPin(t, 'Car');
    cloud.draw('1', 'Ridge walk', day: '2999-01-16');
    plans.refresh();
    await settle(t);
    expect(map(t).selectedPin, isNull);
    drawRidge();
    plans.refresh();
    await settle(t);
    expect(map(t).selectedPin, isNull);
    await close(t);
  });

  testWidgets('held sideways, nothing covers the chosen point', (t) async {
    await open(t);
    await showRidge(t);
    await tapPin(t, 'Lunch');
    expect(find.byType(PlanBar), findsOneWidget);
    t.platformDispatcher.textScaleFactorTestValue = 1;
    MapCamera? to;
    map(t).mover.onGo = (x) => to = x;
    t.view.physicalSize = const Size(844, 390);
    await settle(t);
    expect(map(t).selectedPin, isNotNull);
    // The bar stays, and the panel is beside the map.
    final bar = t.getRect(find.byType(PlanBar));
    final panel = t.getRect(find.byType(PlanPointPanel));
    expect((panel.top, panel.right, panel.height), (0, 844, 390));
    expect(bar.right, lessThan(panel.left));
    // The map went there again, because the free part is another one.
    expect(to, isNotNull);
    await t.binding.handlePopRoute();
    await settle(t);
    expect(map(t).selectedPin, isNull);
    expect(find.byType(PlanBar), findsOneWidget);
    await close(t);
  });

  testWidgets('signed out with a sent point and an open plan', (t) async {
    await open(t, device: true);
    await showRidge(t);
    await tapPin(t, 'Lunch');
    await tap(t, l.sendToTeam);
    await tap(t, l.send);
    await wait(t, () => onAir().isNotEmpty);
    login.become(null, out: true);
    await settle(t);
    expect(map(t).plan, isNull);
    // The team still sees it, so it can still be deleted there.
    expect(map(t).pins.single.name, 'Lunch');
    c.openWaypoint.value = onAir().single.id;
    await settle(t);
    expect(find.text('Ridge walk'), findsNothing);
    expect(find.text(l.planNotHere), findsOneWidget);
    expect(find.text(l.deleteForTeam), findsOneWidget);
    // Back again: it is the same point.
    login.become('a');
    await settle(t);
    expect(find.text('Ridge walk'), findsOneWidget);
    await close(t);
  });

  testWidgets('a build without an account does not mention plans', (t) async {
    await open(t);
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: const Locale('en'),
        map: SimpleMap.new,
        areas: areas,
      ),
    );
    await settle(t);
    await tap(t, l.tabMap);
    await tap(t, l.records);
    expect(find.text(l.recordsAndPlans), findsNothing);
    expect(find.text(l.plans), findsNothing);
    await close(t);
  });
}
