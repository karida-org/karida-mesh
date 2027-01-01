import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/map_kind.dart';
import 'package:karida_mesh/app/map/saved_areas.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

AreaPlan plan(String name, {Spot at = const Spot(35.45, 139.16)}) => AreaPlan(
  key: name,
  name: name,
  centre: at,
  km: 10,
  made: DateTime(2026, 12, 20),
);

/// Everything that belongs to a complete area.
List<StoredPart> whole(String name, int id, {Spot? at}) => [
  for (final (i, l) in ['ja', 'en'].indexed)
    StoredPart(
      id + i,
      plan(name, at: at ?? const Spot(35.45, 139.16)),
      l,
      complete: true,
      bytes: 21400000,
      share: 1,
    ),
];

void main() {
  test('a square has its size', () {
    final s = square(const Spot(35.45, 139.16), 10000);
    expect(distance(s[0], s[1]), closeTo(10000, 20));
    expect(distance(s[1], s[2]), closeTo(10000, 20));
    expect(
      inSquare(const Spot(35.49, 139.16), const Spot(35.45, 139.16), 10000),
      isTrue,
    );
    expect(
      inSquare(const Spot(35.50, 139.16), const Spot(35.45, 139.16), 10000),
      isFalse,
    );
    final zoom = zoomFor(10000, 35.45, 250);
    expect(pointsFor(10000, 35.45, zoom), closeTo(250, 0.1));
  });

  group('saving', () {
    late SimpleAreas phone;
    late SavedAreas areas;
    setUp(() async {
      phone = SimpleAreas();
      areas = SavedAreas(phone);
      await areas.refresh();
    });

    test('ready only when both languages are complete', () async {
      areas.save(plan('A'), language: 'en');
      await phone.arrives(0.5, bytes: 9000000);
      final a = areas.all.single;
      expect((a.state, a.share, a.megabytes), (AreaState.saving, 0.5, 9));
      await phone.arrives(1, bytes: 18000000);
      await Future<void>.delayed(Duration.zero);
      expect(phone.asked, ['save A en', 'save A ja']);
      expect(a.ready, isFalse);
      await phone.arrives(1, bytes: 18100000);
      await Future<void>.delayed(Duration.zero);
      expect(a.state, AreaState.ready);
      // The data is there once, not twice.
      expect(areas.megabytes, 19);
      expect(phone.running, isEmpty);
    });

    test('one after the other', () async {
      areas
        ..save(plan('A'), language: 'ja')
        ..save(plan('B'), language: 'ja');
      final (b, a) = (areas.all[0], areas.all[1]);
      expect((a.state, b.state), (AreaState.saving, AreaState.waiting));
      expect(phone.asked, ['save A ja']);
      await areas.pause(a);
      await Future<void>.delayed(Duration.zero);
      expect((a.state, b.state), (AreaState.stopped, AreaState.saving));
      expect(phone.asked, ['save A ja', 'save B ja']);
    });

    test('a pause keeps what is there, and going on begins there', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(1, bytes: 1000000);
      await Future<void>.delayed(Duration.zero);
      await phone.arrives(0.3);
      final a = areas.all.single;
      await areas.pause(a);
      expect(a.state, AreaState.stopped);
      areas.resume(a, language: 'ja');
      await Future<void>.delayed(Duration.zero);
      expect(phone.asked.last, 'resume A en');
      await phone.arrives(1);
      await Future<void>.delayed(Duration.zero);
      expect(a.ready, isTrue);
    });

    test('no internet for a while', () async {
      areas.save(plan('A'), language: 'ja');
      final a = areas.all.single;
      await phone.fails(const PartProblem(noInternet: true));
      expect(a.state, AreaState.noInternet);
      await phone.arrives(0.4);
      expect(a.state, AreaState.saving);
      await phone.fails(const PartProblem(noInternet: false));
      expect(a.state, AreaState.trouble);
      // The phone is full, for example.
      await phone.fails(StateError('full'));
      await Future<void>.delayed(Duration.zero);
      expect(a.state, AreaState.stuck);
      areas.resume(a, language: 'ja');
      expect(a.state, AreaState.saving);
    });

    test('delete while saving', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(0.4);
      await areas.delete(areas.all.single);
      expect(areas.all, isEmpty);
      expect(phone.deleted, ['A']);
      expect(phone.parts, isEmpty);
      expect(phone.running, isEmpty);
    });

    test('the server refuses some parts: never "ready"', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(0.9, bytes: 9000000);
      await phone.ends();
      await Future<void>.delayed(Duration.zero);
      final a = areas.all.single;
      expect(a.state, AreaState.missing);
      expect(phone.asked, ['save A ja']);
      areas.resume(a, language: 'ja');
      // It counts again from the beginning. The user does not see that.
      await phone.arrives(0.01, bytes: 1000);
      expect((a.megabytes, a.share), (9, 0.9));
    });

    test('the second language does not keep "No internet"', () async {
      Future<void> wait(int ms) => Future.delayed(Duration(milliseconds: ms));
      areas = SavedAreas(phone, patience: const Duration(milliseconds: 1500))
        ..save(plan('A'), language: 'ja');
      final a = areas.all.single;
      await wait(20);
      phone.online = false;
      await wait(150);
      expect(a.state, AreaState.noInternet);
      await phone.arrives(1);
      phone.online = true;
      await wait(150);
      expect(a.state, AreaState.saving);
    });

    test('a full phone says nothing, so the app looks at the clock', () async {
      Future<void> wait(int ms) => Future.delayed(Duration(milliseconds: ms));
      areas = SavedAreas(phone, patience: const Duration(milliseconds: 450))
        ..save(plan('A'), language: 'ja')
        ..save(plan('B'), language: 'ja');
      final a = areas.all[1];
      await wait(250);
      await phone.arrives(0.5);
      await wait(250);
      expect(a.state, AreaState.saving);
      phone.online = false;
      await wait(450);
      expect(a.state, AreaState.noInternet);
      // A late report does not hide it.
      await phone.arrives(0.6);
      expect(a.state, AreaState.noInternet);
      await wait(450);
      phone.online = true;
      await wait(100);
      expect(a.state, AreaState.saving);
      await wait(600);
      expect(a.state, AreaState.stuck);
      expect(areas.all[0].state, AreaState.saving);
    });

    test('pause and continue in the same moment', () async {
      areas.save(plan('A'), language: 'ja');
      final a = areas.all.single;
      unawaited(areas.pause(a));
      areas
        ..resume(a, language: 'ja')
        ..resume(a, language: 'ja');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(a.state, AreaState.saving);
      expect(phone.running, hasLength(1));
      await areas.delete(a);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect((phone.running.length, areas.all.length), (0, 0));
    });

    test('a failed delete does not hide the area', () async {
      phone = SimpleAreas(whole('A', 1));
      areas = SavedAreas(phone);
      await areas.refresh();
      phone.broken = true;
      expect(await areas.delete(areas.all.single), isFalse);
      expect(areas.all.single.state, AreaState.stopped);
      expect(areas.unknown, isTrue);
      phone.broken = false;
      await areas.refresh();
      expect(areas.all.single.ready, isTrue);
      expect(await areas.delete(areas.all.single), isTrue);
      expect(areas.all, isEmpty);
    });

    Future<void> soon() => Future.delayed(const Duration(milliseconds: 5));

    test('half deleted while the phone is being read', () async {
      phone = SimpleAreas(whole('A', 1));
      areas = SavedAreas(phone);
      await areas.refresh();
      final a = areas.all.single;
      final slow = phone.slow = Completer<void>();
      final reading = areas.refresh();
      phone.half = true;
      expect(await areas.delete(a), isFalse);
      slow.complete();
      await reading;
      phone.slow = null;
      expect(a.ready, isFalse);
      areas.resume(a, language: 'ja');
      await soon();
      // The phone is asked. Nothing is ready from memory.
      expect(phone.asked, ['save A ja']);
      expect(a.state, AreaState.saving);
    });

    test('half deleted, and the phone was read meanwhile', () async {
      phone = SimpleAreas(whole('A', 1));
      areas = SavedAreas(phone);
      await areas.refresh();
      final a = areas.all.single;
      phone.half = true;
      final waits = phone.deleting = Completer<void>();
      final deleting = areas.delete(a);
      await soon();
      final slow = phone.slow = Completer<void>();
      final reading = areas.refresh();
      phone.slow = null;
      waits.complete();
      expect(await deleting, isFalse);
      slow.complete();
      await reading;
      expect(a.state, AreaState.stopped);
      areas.resume(a, language: 'ja');
      await soon();
      expect(phone.asked, hasLength(1));
    });

    test('half deleted while the end is checked', () async {
      areas.save(plan('A'), language: 'ja');
      final a = areas.all.single;
      await phone.arrives(1);
      await soon();
      final slow = phone.slow = Completer<void>();
      await phone.arrives(1);
      await soon();
      phone
        ..slow = null
        ..half = true;
      expect(await areas.delete(a), isFalse);
      slow.complete();
      await soon();
      expect(a.state, AreaState.stopped);
      phone.asked.clear();
      areas.resume(a, language: 'ja');
      await soon();
      expect(phone.asked, hasLength(1));
    });

    test('a language that is there twice', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(1);
      await soon();
      phone.parts[9] = StoredPart(9, plan('A'), 'ja', share: 0.1);
      await phone.arrives(1);
      await soon();
      expect(areas.all.single.ready, isTrue);
    });

    test('one language becomes incomplete while the other loads', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(1);
      await soon();
      phone.parts[1] = StoredPart(1, plan('A'), 'ja', share: 0.8);
      await phone.arrives(1);
      await soon();
      expect(areas.all.single.state, AreaState.stopped);
    });

    test('the phone cannot be read at the end: not "ready"', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(1);
      await soon();
      phone.broken = true;
      await phone.arrives(1);
      await soon();
      expect(areas.all.single.state, AreaState.stopped);
    });

    test('an old answer does not undo "ready"', () async {
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(1);
      await soon();
      final slow = phone.slow = Completer<void>();
      final reading = areas.refresh();
      phone.slow = null;
      await phone.arrives(1);
      await soon();
      expect(areas.all.single.ready, isTrue);
      slow.complete();
      await reading;
      expect(areas.all.single.ready, isTrue);
    });

    test('what the phone makes after a delete is deleted too', () async {
      areas.save(plan('A'), language: 'ja');
      await areas.delete(areas.all.single);
      phone.parts[9] = StoredPart(9, plan('A'), 'ja');
      await areas.refresh();
      await soon();
      expect(areas.all, isEmpty);
      expect(phone.parts, isEmpty);
    });

    test('a cancel that fails does not block the delete', () async {
      phone.cancelFails = true;
      areas.save(plan('A'), language: 'ja');
      await phone.arrives(0.4);
      expect(await areas.delete(areas.all.single), isTrue);
      expect(areas.all, isEmpty);
    });

    test('the map on the server has changed', () async {
      phone = SimpleAreas(whole('A', 1));
      areas = SavedAreas(phone);
      await areas.refresh();
      expect(areas.all.single.ready, isTrue);
      phone.parts[1] = StoredPart(1, plan('A'), 'ja', share: 0.7);
      await areas.refresh();
      expect(areas.all.single.state, AreaState.stopped);
    });

    test('after a restart', () async {
      phone = SimpleAreas([
        ...whole('A', 1),
        whole('B', 3).first,
        StoredPart(5, plan('C'), 'ja', bytes: 5000000, share: 0.2),
      ]);
      areas = SavedAreas(phone);
      await areas.refresh();
      expect(
        {for (final a in areas.all) a.plan.name: a.state},
        {'A': AreaState.ready, 'B': AreaState.stopped, 'C': AreaState.stopped},
      );
    });
  });

  group('screens', () {
    late Directory folder;
    late AppController c;
    setUp(() => folder = Directory.systemTemp.createTempSync());
    tearDown(() => folder.deleteSync(recursive: true));

    Future<void> open(
      WidgetTester t,
      SimpleAreas phone, {
      String lang = 'en',
      double scale = 1,
    }) async {
      t.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      c = AppController(
        folder,
        makeLink: (_) => SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
      for (var i = 0; i < 1500 && !c.isReady; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      await t.pumpWidget(
        KaridaMesh(c, locale: Locale(lang), map: SimpleMap.new, areas: phone),
      );
      await t.pump();
      await t.pump();
    }

    Future<void> settle(WidgetTester t) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    Future<void> close(WidgetTester t) async {
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    }

    for (final (lang, scale) in [('en', 1.0), ('ja', 1.0), ('ja', 2.0)]) {
      testWidgets('save, look and delete, $lang, letters $scale', (t) async {
        final ja = lang == 'ja';
        await t.runAsync(() async {
          final phone = SimpleAreas();
          await open(t, phone, lang: lang, scale: scale);
          await t.tap(find.byTooltip(ja ? '地図の種類' : 'Map type'));
          await settle(t);
          final offline = find.text(ja ? 'オフライン地図' : 'Offline maps');
          await t.ensureVisible(offline);
          await t.tap(offline);
          await settle(t);
          await t.tap(find.text(ja ? '地図を保存する' : 'Save a map'));
          await settle(t);
          expect(SimpleMap.last.frame, 10000);
          final km = find.text('5 km');
          await t.ensureVisible(km);
          await t.tap(km);
          await t.pump();
          expect(SimpleMap.last.frame, 5000);
          SimpleMap.last.onMoved(const MapCamera(Spot(35.3, 139.2), 12));
          await t.pump();
          final save = find.text(ja ? 'この範囲を保存' : 'Save this area');
          await t.ensureVisible(save);
          await t.tap(save);
          await settle(t);
          final p = phone.parts.values.single.plan;
          expect((p.centre.lat, p.km), (35.3, 5));
          expect(p.name, ja ? 'エリア1' : 'Area 1');
          expect(phone.asked, ['save ${p.name} $lang']);

          await phone.arrives(0.5, bytes: 4000000);
          await t.pump();
          expect(
            find.textContaining(ja ? '4MB / 約13MB' : '4 of about 13 MB'),
            findsOneWidget,
          );
          expect(
            find.text(ja ? '圏外でも使えます' : 'Works without a connection'),
            findsNothing,
          );
          await phone.arrives(1, bytes: 9000000);
          await settle(t);
          await phone.arrives(1, bytes: 9000000);
          await settle(t);
          expect(
            find.text(ja ? '圏外でも使えます' : 'Works without a connection'),
            findsOneWidget,
          );
          expect(t.takeException(), isNull);

          await t.tap(find.byTooltip(ja ? '削除: エリア1' : 'Delete: Area 1'));
          await settle(t);
          await t.tap(find.text(ja ? '削除' : 'Delete').last);
          await settle(t);
          expect(phone.parts, isEmpty);
          await close(t);
        });
      });
    }

    testWidgets('without internet', (t) async {
      await t.runAsync(() async {
        final phone = SimpleAreas(whole('Tanzawa', 1));
        await open(t, phone);
        expect(SimpleMap.last.saved, isEmpty);

        phone.online = false;
        SimpleMap.last.onMoved(const MapCamera(Spot(35.45, 139.16), 13));
        await t.pump(const Duration(seconds: 3));
        await t.pump();
        expect(find.textContaining('Showing your saved map'), findsOneWidget);
        expect(SimpleMap.last.saved, hasLength(1));

        SimpleMap.last.onMoved(const MapCamera(Spot(36, 139.16), 13));
        await t.pump();
        expect(find.textContaining('only inside your saved'), findsOneWidget);

        // The way to the saved map.
        await t.tap(find.byTooltip('Map type'));
        await settle(t);
        await t.tap(find.text('Aerial photo'));
        await t.pump();
        await t.tap(find.text('Offline maps'));
        await settle(t);
        MapCamera? to;
        SimpleMap.last.mover.onGo = (x) => to = x;
        await t.tap(find.text('Show on map'));
        await settle(t);
        expect(to!.at.lat, 35.45);
        expect(SimpleMap.last.kind, MapKind.karida);
        await close(t);
      });
    });

    testWidgets('a photo that cannot load leads to the saved map', (t) async {
      await t.runAsync(() async {
        final phone = SimpleAreas(whole('Tanzawa', 1))..online = false;
        await open(t, phone);
        await t.tap(find.byTooltip('Map type'));
        await settle(t);
        await t.tap(find.text('Aerial photo'));
        await settle(t);
        await t.tap(find.byTooltip('Close'));
        await settle(t);

        // Outside the saved area there is nothing better to show.
        SimpleMap.last.onMoved(const MapCamera(Spot(36, 139.16), 13));
        SimpleMap.last.onFailed();
        await t.pump();
        expect(find.text('The map cannot be loaded'), findsOneWidget);
        expect(find.textContaining('No internet'), findsNothing);

        SimpleMap.last.onMoved(const MapCamera(Spot(35.45, 139.16), 13));
        await t.pump();
        await t.tap(find.text('Show it'));
        await settle(t);
        expect(SimpleMap.last.kind, MapKind.karida);
        expect(SimpleMap.last.empty, isFalse);
        expect(find.text('The map cannot be loaded'), findsNothing);
        expect(find.textContaining('Showing your saved map'), findsOneWidget);
        await close(t);
      });
    });

    test('Android may tell the app that there is no internet', () {
      expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('"android.permission.ACCESS_NETWORK_STATE"'),
      );
    });

    testWidgets('says when the saved maps cannot be read', (t) async {
      await t.runAsync(() async {
        final phone = SimpleAreas(whole('Tanzawa', 1));
        await open(t, phone);
        phone.broken = true;
        await t.tap(find.byTooltip('Map type'));
        await settle(t);
        await t.tap(find.text('Offline maps'));
        await settle(t);
        expect(find.textContaining('cannot read'), findsOneWidget);
        expect(find.text('Tanzawa'), findsOneWidget);
        phone.broken = false;
        await t.tap(find.text('Try again'));
        await settle(t);
        expect(find.textContaining('cannot read'), findsNothing);
        await close(t);
      });
    });

    testWidgets('nothing can be saved without internet', (t) async {
      await t.runAsync(() async {
        final phone = SimpleAreas()..online = false;
        await open(t, phone);
        expect(find.textContaining('only what was loaded'), findsOneWidget);
        await t.tap(find.byTooltip('Map type'));
        await settle(t);
        await t.tap(find.text('Offline maps'));
        await settle(t);
        await t.tap(find.text('Save a map'));
        await settle(t);
        expect(find.textContaining('need the internet'), findsOneWidget);
        await t.ensureVisible(find.text('Save this area'));
        await t.tap(find.text('Save this area'));
        await settle(t);
        expect(phone.asked, isEmpty);
        await close(t);
      });
    });

    testWidgets('all of Japan is too far away', (t) async {
      await t.runAsync(() async {
        await open(t, SimpleAreas());
        SimpleMap.last.onMoved(const MapCamera(Spot(37, 137), 4));
        await t.tap(find.byTooltip('Map type'));
        await settle(t);
        await t.tap(find.text('Offline maps'));
        await settle(t);
        await t.tap(find.text('Save a map'));
        await settle(t);
        expect(SimpleMap.last.start.zoom, 4);
        final button = find.widgetWithText(FilledButton, 'Save this area');
        expect(find.textContaining('Zoom in'), findsOneWidget);
        expect(t.widget<FilledButton>(button).onPressed, isNull);
        SimpleMap.last.onMoved(const MapCamera(Spot(35.45, 139.16), 11));
        await t.pump();
        expect(t.widget<FilledButton>(button).onPressed, isNotNull);

        // The page behind has a map too.
        final mover = SimpleMap.last.mover;

        // An empty name stays empty when the keyboard changes its height.
        final field = find.byType(TextField);
        await t.ensureVisible(field);
        await t.enterText(field, '');
        for (final height in [300.0, 260.0, 0.0]) {
          t.view.viewInsets = FakeViewPadding(bottom: height);
          await t.pump();
        }
        expect(t.widget<TextField>(field).controller!.text, isEmpty);

        // While the map is still moving, another size stays there.
        MapCamera? to;
        mover
          ..onGo = ((x) => to = x)
          ..now = () => const MapCamera(Spot(35.6, 139.3), 11);
        await settle(t);
        await t.ensureVisible(find.text('20 km'));
        await settle(t);
        await t.tap(find.text('20 km'));
        await t.pump();
        expect(to!.at.lat, 35.6);
        await t.tap(find.text('10 km'));
        await t.pump();
        mover.now = null;

        // The frame fits again after the phone was turned.
        t.view.physicalSize = const Size(720, 360);
        await t.pump();
        await t.pump();
        final map = t.getSize(find.byType(SimpleMap).last);
        expect(map.height, greaterThan(200));
        expect(
          pointsFor(10000, 35.45, to!.zoom),
          lessThan(min(map.width, map.height)),
        );

        // On an upright tablet the form stays below while somebody writes.
        t.view.physicalSize = const Size(744, 1133);
        for (final height in [0.0, 400.0]) {
          t.view.viewInsets = FakeViewPadding(bottom: height);
          await t.pump();
          expect(t.getSize(find.byType(SimpleMap).last).width, 744);
        }
        await close(t);
      });
    });
  });
}
