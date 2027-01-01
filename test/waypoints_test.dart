import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/map_input.dart';
import 'package:karida_mesh/app/map/own_place.dart';
import 'package:karida_mesh/app/map/waypoints/waypoint_kinds.dart';
import 'package:karida_mesh/app/map/waypoints/waypoints.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/waypoint.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  Waypoint at(double lat, String name, {int id = 0}) => Waypoint(
    id: id,
    lat: lat,
    lon: 139,
    name: name,
    kind: WaypointKind.trap,
    note: 'cedar',
    made: DateTime(2026, 12, 29, 9),
  );

  group('store', () {
    test('kept, changed and deleted', () {
      final path = '${folder.path}/mesh.db';
      var db = MeshStore(path);
      final id = db.waypoints.save(at(35.1, 'Trap'));
      db.close();
      db = MeshStore(path);
      final w = db.waypoints.all().single;
      expect(
        (w.id, w.lat, w.lon, w.name, w.kind, w.note, w.made),
        (
          id,
          35.1,
          139.0,
          'Trap',
          WaypointKind.trap,
          'cedar',
          DateTime(2026, 12, 29, 9),
        ),
      );
      db.waypoints.save(at(35.2, 'Trap 2', id: id));
      expect(db.waypoints.all().single.name, 'Trap 2');
      db.waypoints.delete(id);
      expect(db.waypoints.all(), isEmpty);
      // An open panel must not show another one later.
      expect(db.waypoints.save(at(35, 'Next')), isNot(id));
      db.close();
      expect('$w', 'Waypoint');
    });

    test('the nearest first', () {
      final db = MeshStore.inMemory();
      final all = Waypoints(db.waypoints)
        ..save(at(35.3, 'far'))
        ..save(at(35.1, 'near'))
        ..save(at(35.2, 'middle'));
      Iterable<String> names(Spot? own) => all.from(own).map((w) => w.name);
      expect(names(const Spot(35, 139)), ['near', 'middle', 'far']);
      expect(names(null), ['middle', 'near', 'far']);
      db.close();
    });
  });

  testWidgets('two maps share the own place', (t) async {
    var listening = 0;
    late MockStreamHandlerEventSink phone;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('mesh/place'),
          MockStreamHandler.inline(
            onListen: (_, sink) {
              listening++;
              phone = sink;
            },
            onCancel: (_) => listening--,
          ),
        );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await t.pump();
      }
    }

    final below = OwnPlace()..wanted = true;
    await settle();
    phone.success([35.1, 139.2, 12.5]);
    await settle();
    final above = OwnPlace()..wanted = true;
    await settle();
    expect(listening, 1);
    expect(above.value!.position.lat, 35.1);
    above.dispose();
    await settle();
    // The one below still hears the phone.
    phone.success([35.3, 139.2, 12.5]);
    await settle();
    expect((listening, below.value!.position.lat), (1, 35.3));
    below.dispose();
    await settle();
    expect(listening, 0);
  });

  group('screens', () {
    late AppController c;
    late String answer;
    setUp(() {
      answer = 'granted';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('mesh/phone'), (
            m,
          ) async {
            if (m.method == 'location') return answer;
            throw MissingPluginException();
          });
    });

    Future<void> open(
      WidgetTester t, {
      String lang = 'en',
      double scale = 1,
      Size size = const Size(360, 720),
    }) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      c = AppController(folder);
      addTearDown(c.dispose);
      await t.runAsync(c.begin);
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: Locale(lang),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pumpAndSettle();
      // Without a device the app opens somewhere else.
      await t.tap(find.text(lang == 'ja' ? '地図' : 'Map').last);
      await t.pumpAndSettle();
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    }

    /// The map on the page that is open. The one below may be drawn later.
    MapInput top(WidgetTester t) =>
        t.widget<SimpleMap>(find.byType(SimpleMap).last).input;

    Future<void> hold(WidgetTester t, Spot at) async {
      SimpleMap.last.onMoved(MapCamera(at, 14));
      SimpleMap.last.onHold!(at);
      await t.pumpAndSettle();
    }

    testWidgets('press, choose, write, change and delete', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      expect(find.text('Choose the place'), findsOneWidget);
      // The map was moved below the pin.
      top(t).onMoved(const MapCamera(Spot(35.46, 139.17), 15));
      await t.pump();
      await tap(t, find.text('Use this place'));
      await t.enterText(find.byType(TextField).first, ' Cedar ');
      await tap(t, find.text('Trap'));
      await tap(t, find.text('Save'));

      final w = c.store.waypoints.all().single;
      expect(
        (w.lat, w.lon, w.name, w.kind),
        (35.46, 139.17, 'Cedar', WaypointKind.trap),
      );
      expect(SimpleMap.last.selectedPin, w.id);
      expect(find.text('Only me'), findsOneWidget);

      await tap(t, find.text('Edit'));
      expect(find.text('Edit waypoint'), findsOneWidget);
      await tap(t, find.text('Change place'));
      top(t).onMoved(const MapCamera(Spot(35.5, 139.2), 15));
      await t.pump();
      await tap(t, find.text('Use this place'));
      await t.enterText(find.byType(TextField).first, '');
      await tap(t, find.text('Water'));
      await tap(t, find.text('Save'));
      final changed = c.store.waypoints.all().single;
      expect((changed.id, changed.lat, changed.name), (w.id, 35.5, ''));
      expect(changed.made, w.made);

      await tap(t, find.text('Delete'));
      await tap(t, find.text('Cancel'));
      expect(c.store.waypoints.all(), hasLength(1));
      await tap(t, find.text('Delete'));
      await tap(t, find.text('Delete').last);
      expect(c.store.waypoints.all(), isEmpty);
      expect(SimpleMap.last.pins, isEmpty);
      expect(find.text('Records'), findsOneWidget);
      await close(t);
    });

    testWidgets('too far away to choose a place', (t) async {
      await open(t);
      SimpleMap.last.onHold!(const Spot(35.45, 139.16));
      await t.pumpAndSettle();
      expect(find.textContaining('Zoom in'), findsOneWidget);
      await tap(t, find.text('Use this place'));
      expect(find.text('Choose the place'), findsOneWidget);
      await close(t);
    });

    for (final (width, scale, inRow) in [
      (360.0, 1.0, 4),
      (700.0, 1.0, 6),
      (360.0, 2.0, 2),
    ]) {
      testWidgets('twelve icons fill their rows, $width wide, x$scale', (
        t,
      ) async {
        t.view
          ..physicalSize = Size(width, 1200)
          ..devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        for (final lang in ['en', 'ja']) {
          await t.pumpWidget(
            MaterialApp(
              theme: MeshTheme.light,
              locale: Locale(lang),
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              home: Scaffold(
                body: KindChoice(WaypointKind.camp, onChosen: (_) {}),
              ),
            ),
          );
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final rows = <double, int>{};
          for (final e in find.byType(InkWell).evaluate()) {
            final y = t.getTopLeft(find.byWidget(e.widget)).dy;
            rows[y] = (rows[y] ?? 0) + 1;
          }
          expect(rows.values.toSet(), {inRow});
          expect(rows.length * inRow, 12);
        }
      });
    }

    testWidgets('here: at once if the place is good', (t) async {
      await open(t);
      // The search sign turns, so nothing settles.
      await t.tap(find.byTooltip('Show where I am'));
      await t.pump();
      await t.pump();
      SimpleMap.last.onOwn(const Spot(35.4, 139.1, accuracy: 10));
      await t.pumpAndSettle();
      await tap(t, find.text('Records'));
      expect(find.text('None yet'), findsNWidgets(2));
      // Otherwise nobody knows any more where "here" is.
      expect(SimpleMap.last.showOwn, isTrue);
      await tap(t, find.text('Set a waypoint here'));
      await tap(t, find.text('Parking'));
      await tap(t, find.text('Save'));
      expect(c.store.waypoints.all().single.lat, 35.4);
      expect(find.text('This position is close to you'), findsOneWidget);

      // Seen again in the list.
      await tap(t, find.byTooltip('Close'));
      SimpleMap.last.onOwn(const Spot(35.41, 139.1, accuracy: 10));
      await t.pump();
      await tap(t, find.text('Records'));
      await tap(t, find.text('Waypoints'));
      expect(find.text('About 1.1 km south of you'), findsOneWidget);
      await tap(t, find.text('Parking'));
      expect(SimpleMap.last.selectedPin, isNotNull);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(SimpleMap.last.selectedPin, isNull);
      await close(t);
    });

    testWidgets('here: a rough place is shown on the map first', (t) async {
      await open(t);
      // The search sign turns, so nothing settles.
      await t.tap(find.byTooltip('Show where I am'));
      await t.pump();
      await t.pump();
      SimpleMap.last.onOwn(const Spot(35.4, 139.1, accuracy: 400));
      await t.pumpAndSettle();
      await tap(t, find.text('Records'));
      await t.tap(find.text('Set a waypoint here'));
      // It still waits for a better place, so nothing settles.
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Choose the place'), findsOneWidget);
      MapCamera? to;
      top(t).mover.onGo = (x) => to = x;
      // Still rough: the pin goes there, but does not stay.
      top(t).onOwn(const Spot(35.42, 139.1, accuracy: 300));
      await t.pump();
      expect(to!.at.lat, 35.42);
      expect(find.textContaining('wrong by about 300 m'), findsOneWidget);
      top(t).onMoved(to!);
      top(t).onOwn(const Spot(35.41, 139.1, accuracy: 15));
      await t.pumpAndSettle();
      expect(to!.at.lat, 35.41);
      expect(find.textContaining('wrong by'), findsNothing);
      // Good enough. Now it stays where it is.
      top(t).onOwn(const Spot(35.43, 139.1, accuracy: 15));
      expect(to!.at.lat, 35.41);
      await close(t);
    });

    testWidgets('here: location is not allowed', (t) async {
      answer = 'denied';
      await open(t);
      await tap(t, find.text('Records'));
      await tap(t, find.text('Set a waypoint here'));
      expect(find.textContaining('not allowed'), findsOneWidget);
      await tap(t, find.text('Close'));
      // The user can still choose the place by hand.
      expect(find.text('Choose the place'), findsOneWidget);
      expect(SimpleMap.last.showOwn, isFalse);
      await close(t);
    });

    testWidgets('a rough place does not follow after the user moved', (
      t,
    ) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      MapCamera? to;
      top(t).mover.onGo = (x) => to = x;
      await t.tap(find.text('Use my place'));
      await t.pump();
      await t.pump();
      top(t).onOwn(const Spot(35.42, 139.1, accuracy: 300));
      top(t).onMoved(const MapCamera(Spot(35.5, 139.1), 16));
      top(t).onOwn(const Spot(35.41, 139.1, accuracy: 10));
      await t.pumpAndSettle();
      expect(to!.at.lat, 35.42);
      await close(t);
    });

    testWidgets('a rough place never pulls the map from under a finger', (
      t,
    ) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      MapCamera? to;
      top(t).mover.onGo = (x) => to = x;
      Future<void> seek() async {
        await t.tap(find.text('Use my place'));
        await t.pump();
        await t.pump();
      }

      await seek();
      top(t).onOwn(const Spot(35.42, 139.1, accuracy: 80));
      await t.pump();
      final finger = await t.startGesture(
        t.getCenter(find.byType(SimpleMap).last),
      );
      top(t).onOwn(const Spot(35.43, 139.1, accuracy: 80));
      expect(to!.at.lat, 35.42);
      await finger.up();
      await t.pump();

      // It does not get better: no hint about the sky, and no more moves.
      await seek();
      expect(to!.at.lat, 35.43);
      await t.pump(const Duration(seconds: 21));
      expect(find.byType(SnackBar), findsNothing);
      top(t).onOwn(const Spot(35.44, 139.1, accuracy: 80));
      expect(to!.at.lat, 35.43);
      await close(t);
    });

    testWidgets('a late rough place moves the map only once', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      MapCamera? to;
      top(t).mover.onGo = (x) => to = x;
      await t.tap(find.text('Use my place'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 21));
      expect(find.byType(SnackBar), findsOneWidget);
      top(t).onOwn(const Spot(35.42, 139.1, accuracy: 80));
      expect(to!.at.lat, 35.42);
      top(t).onOwn(const Spot(35.43, 139.1, accuracy: 80));
      expect(to!.at.lat, 35.42);
      await close(t);
    });

    testWidgets('from the list: never the place from before', (t) async {
      await open(t);
      await t.tap(find.byTooltip('Show where I am'));
      await t.pump();
      await t.pump();
      SimpleMap.last.onOwn(const Spot(35.4, 139.1, accuracy: 10));
      await t.pumpAndSettle();
      await tap(t, find.text('Records'));
      await tap(t, find.text('Waypoints'));
      await t.tap(find.text('Set a waypoint'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Choose the place'), findsOneWidget);
      MapCamera? to;
      top(t).mover.onGo = (x) => to = x;
      top(t).onOwn(const Spot(35.41, 139.1, accuracy: 10));
      await t.pumpAndSettle();
      expect(to!.at.lat, 35.41);
      await close(t);
    });

    testWidgets('the same place again is not a change', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      await tap(t, find.text('Use this place'));
      await tap(t, find.text('Change place'));
      top(t).onMoved(const MapCamera(Spot(35.450000001, 139.16), 15));
      await tap(t, find.text('Use this place'));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsNothing);
      expect(find.text('New waypoint'), findsNothing);
      await close(t);
    });

    test('the words of a pin follow the icon and the language', () {
      Pin pin(String? name) => Pin(
        1,
        const Spot(35.45, 139.16),
        name: name,
        kind: WaypointKind.water,
      );
      final en = lookupL10n(const Locale('en'));
      final ja = lookupL10n(const Locale('ja'));
      expect((pin('').title(en), pin('').label(en)), ('Water', 'Water'));
      expect(pin('').title(ja), ja.kindWater);
      expect(
        (pin('Cedar').title(en), pin('Cedar').label(en)),
        ('Cedar', 'Water, Cedar'),
      );
      expect((pin(null).title(en), pin(null).label(en)), (null, 'Water'));
    });

    testWidgets('without a name it is always called like its icon', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      await tap(t, find.text('Use this place'));
      await tap(t, find.text('Water'));
      await tap(t, find.text('Save'));
      expect(find.text('Water'), findsOneWidget);

      await tap(t, find.text('Edit'));
      await tap(t, find.text('Danger'));
      await tap(t, find.text('Save'));
      expect(find.text('Water'), findsNothing);
      expect(find.text('Danger'), findsOneWidget);
      expect(c.store.waypoints.all().single.name, '');

      await tap(t, find.text('Delete'));
      expect(find.text('Delete "Danger"?'), findsOneWidget);
      await tap(t, find.text('Cancel'));
      await tap(t, find.byTooltip('Close'));
      await tap(t, find.text('Records'));
      await tap(t, find.text('Waypoints'));
      expect(find.text('Danger'), findsOneWidget);
      await close(t);
    });

    testWidgets('after a long press the map does not jump later', (t) async {
      await open(t);
      final below = SimpleMap.last;
      MapCamera? to;
      below.mover.onGo = (x) => to = x;
      await t.tap(find.byTooltip('Show where I am'));
      await t.pump();
      await t.pump();
      below.onHold!(const Spot(35.45, 139.16));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      top(t).onOwn(const Spot(35.4, 139.1, accuracy: 10));
      expect(to, isNull);
      await close(t);
    });

    testWidgets('nothing is lost without a question', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      await tap(t, find.text('Use this place'));
      await t.enterText(find.byType(TextField).first, 'Cedar');
      await t.pump();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.text('Keep editing'));
      expect(find.text('Cedar'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.text('Leave'));
      expect(find.text('New waypoint'), findsNothing);
      expect(c.store.waypoints.all(), isEmpty);
      await close(t);
    });

    testWidgets('writing on a phone on its side', (t) async {
      await open(t, size: const Size(667, 375));
      await hold(t, const Spot(35.45, 139.16));
      await tap(t, find.text('Use this place'));
      await t.ensureVisible(find.byType(TextField).first);
      await t.tap(find.byType(TextField).first);
      t.view.viewInsets = const FakeViewPadding(bottom: 209);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'Cedar');
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(TextField).first);
      expect(field.top, greaterThanOrEqualTo(56));
      expect(field.bottom, lessThanOrEqualTo(375 - 209));
      await tap(t, find.text('Save'));
      expect(c.store.waypoints.all().single.name, 'Cedar');
      await close(t);
    });

    testWidgets('no place and no name in the log', (t) async {
      await open(t);
      await hold(t, const Spot(35.45, 139.16));
      await tap(t, find.text('Use this place'));
      await t.enterText(find.byType(TextField).first, 'Cedar');
      await tap(t, find.text('Save'));
      expect(c.store.waypoints.all(), hasLength(1));
      await close(t);
      final log = String.fromCharCodes(
        File('${folder.path}/log.jsonl').readAsBytesSync(),
      );
      expect(log, isNotEmpty);
      expect(log, isNot(matches(RegExp(r'35\.45|139\.16|Cedar'))));
    });

    for (final lang in ['ja', 'en']) {
      for (final (size, scale) in const [
        (Size(360, 640), 2.0),
        (Size(740, 360), 1.0),
      ]) {
        testWidgets('every page fits, $lang, $size, $scale', (t) async {
          final ja = lang == 'ja';
          await open(t, lang: lang, size: size, scale: scale);
          await tap(t, find.text(ja ? '記録' : 'Records'));
          await tap(t, find.text(ja ? '目印' : 'Waypoints'));
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
          await hold(t, const Spot(35.45, 139.16));
          await tap(t, find.text(ja ? 'ここにする' : 'Use this place'));
          await t.enterText(
            find.byType(TextField).first,
            'A very long name for a small waypoint',
          );
          FocusManager.instance.primaryFocus?.unfocus();
          await t.pumpAndSettle();
          await tap(t, find.text(ja ? 'わな' : 'Trap'));
          await tap(t, find.text(ja ? '保存' : 'Save'));
          await tap(t, find.text(ja ? '編集' : 'Edit'));
          await tap(t, find.text(ja ? '保存' : 'Save'));
          await tap(t, find.byTooltip(ja ? '閉じる' : 'Close'));
          await close(t);
        });
      }
    }
  });
}
