import 'dart:io';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/compass.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/map_input.dart';
import 'package:karida_mesh/app/map/map_kind.dart';
import 'package:karida_mesh/app/map/map_settings.dart';
import 'package:karida_mesh/app/map/map_text.dart';
import 'package:karida_mesh/app/map/mark_view.dart';
import 'package:karida_mesh/app/map/own_place.dart';
import 'package:karida_mesh/app/map/people_layer.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/radio/place.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));
  final now = DateTime(2026, 12, 29, 12);
  int seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  group('Place', () {
    Position at(int y, int x, {int? time, int? stamp, int? bits}) => Position(
      latitudeI: y,
      longitudeI: x,
      time: time,
      timestamp: stamp,
      precisionBits: bits,
    );

    test('no position is not a place in the sea', () {
      expect(Place.of(Position()), isNull);
      expect(Place.of(at(0, 0)), isNull);
      expect(Place.of(at(950000000, 10)), isNull);
    });

    test('takes the time of the satellites, but no impossible one', () {
      final old = now.subtract(const Duration(hours: 2));
      Place read({int? time, int? stamp}) => Place.of(
        at(354561230, 1391647890, time: time, stamp: stamp),
        received: now,
      )!;
      expect(read(time: seconds(now), stamp: seconds(old)).time, old);
      expect(read(time: 1000).time, now);
      final future = now.add(const Duration(days: 1));
      expect(read(time: seconds(old), stamp: seconds(future)).time, old);
    });

    test('rough or exact', () {
      expect(Place.of(at(354561230, 1391647890, bits: 32))!.radius, isNull);
      expect(Place.of(at(354561230, 1391647890))!.radius, isNull);
      const half = 1 << 16;
      final rough = Place.of(
        at((354450000 >> 17 << 17) + half, (1391400000 >> 17 << 17) + half),
      )!;
      expect(rough.precision, 15);
      // The circle holds the corners of the square.
      expect(rough.radius, greaterThan(Place.halfSquare(15)));
      expect(rough.radius, lessThan(Place.halfSquare(15) * sqrt2));
    });

    test('an older position does not replace a newer one', () {
      final a = Place(35, 139, time: now);
      final b = Place(36, 139, time: now.add(const Duration(minutes: 1)));
      expect(Place.newer(a, b), same(b));
      expect(Place.newer(b, a), same(b));
      expect(Place.newer(a, null), same(a));
      expect(Place.newer(a, const Place(1, 1)), same(a));
      expect('$a', 'Place');
    });

    test('is kept when the device forgets it', () {
      final db = MeshStore('${folder.path}/mesh.db');
      final p = Place(35.4561, 139.1647, time: now, precision: 15);
      db
        ..savePeers(1, [Peer(2, name: 'Hana', place: p)])
        ..savePeers(1, const [Peer(2, name: 'Hana')]);
      final got = db.peers(1)[2]!.place!;
      expect(
        (got.lat, got.lon, got.time, got.precision),
        (35.4561, 139.1647, now, 15),
      );
      db.close();
    });
  });

  group('geo', () {
    const a = Spot(35.4561, 139.1648);

    test('distance and direction', () {
      expect(distance(a, const Spot(35.4661, 139.1648)), closeTo(1112, 2));
      expect(direction(a, const Spot(36, 139.1648)), 'n');
      expect(direction(a, const Spot(35.4561, 139)), 'w');
      expect(direction(a, const Spot(35.4, 139.25)), 'se');
    });

    test('a circle has its radius', () {
      for (final s in circle(a, 1000)) {
        expect(distance(a, s), closeTo(1000, 5));
      }
    });

    test('above: the middle of the map moves towards the viewer', () {
      final flat = above(a, 100, 14, MapCamera.japan).at;
      expect(flat.lat, lessThan(a.lat));
      expect(flat.lon, a.lon);
      // East is at the top, so the middle is further west.
      const east = MapCamera(a, 14, bearing: 90, pitch: 60);
      final turned = above(a, 100, 14, east).at;
      expect(turned.lat, closeTo(a.lat, 1e-6));
      expect(turned.lon, lessThan(a.lon));
      expect(distance(a, turned), closeTo(2 * distance(a, flat), 5));
    });

    test('everybody fits', () {
      expect(around([a], 300, 300).zoom, 14);
      final c = around([a, const Spot(35.9, 139.9)], 300, 300);
      expect(c.zoom, inInclusiveRange(4, 9));
      expect(c.at.lon, closeTo(139.5324, 0.001));
    });

    test('nobody behind the viewer is shown in 3D', () {
      bool front(double lat, {double pitch = 60, double bearing = 0}) =>
          inFront(
            lat,
            a.lon,
            lat: a.lat,
            lon: a.lon,
            zoom: 14,
            bearing: bearing,
            pitch: pitch,
            distance: 900,
          );
      expect(front(35.60), isTrue);
      expect(front(35.30), isFalse);
      expect(front(35.30, bearing: 180), isTrue);
      expect(front(35.30, pitch: 0), isTrue);
    });
  });

  test('every map has the heights for 3D, and names its sources', () {
    expect(styleOf(MapKind.gsi, 'ja'), contains('"relief":{"type"'));
    Iterable<String> names(MapKind k, {required bool threeD}) =>
        sourcesOf(k, 'ja', threeD: threeD).map((s) => s.$1);
    expect(names(MapKind.gsi, threeD: false), ['地理院タイル']);
    expect(names(MapKind.gsi, threeD: true), contains('© Mapterhorn'));
    expect(names(MapKind.photo, threeD: false), contains('© Mapterhorn'));
    expect(names(MapKind.photo, threeD: false), contains('地理院タイル'));
  });

  test('the map is as the user left it', () {
    MapSettings(folder)
      ..kind = MapKind.photo
      ..names = false
      ..threeD = true
      ..seeSources(MapKind.photo)
      ..camera = const MapCamera(Spot(35, 139), 12);
    final s = MapSettings(folder);
    expect(
      (s.kind, s.names, s.threeD, s.own),
      (MapKind.photo, false, true, false),
    );
    expect(s.camera!.zoom, 12);
    expect(s.sourcesSeen(MapKind.photo), isTrue);
    expect(s.sourcesSeen(MapKind.karida), isFalse);
    File('${folder.path}/map.json').writeAsStringSync('{"kind":');
    expect(MapSettings(folder).kind, MapKind.karida);
    // One damaged value does not cost the others.
    File('${folder.path}/map.json')
        .writeAsStringSync('{"sources":1,"camera":[35,139,12]}');
    expect(MapSettings(folder).camera!.zoom, 12);
  });

  testWidgets('a mark is in the middle of its letter', (t) async {
    const m = Mark(
      1,
      Spot(0, 0),
      letter: 'H',
      name: 'Hana with a very long name, much too long',
      age: '25 min ago',
      old: true,
    );
    await t.pumpWidget(const MaterialApp(home: Center(child: MarkView(m))));
    final top = t.getTopLeft(find.byType(MarkView)).dy;
    expect(t.getCenter(find.text('H')).dy - top, closeTo(MarkView.middle, 1));
    // A long name is cut, the age is not.
    final age = t.renderObject<RenderParagraph>(find.text('25 min ago'));
    expect(age.size.width, age.getMaxIntrinsicWidth(double.infinity));
    expect(t.takeException(), isNull);
  });

  testWidgets('inside a rough circle nobody is called close', (t) async {
    final l = lookupL10n(const Locale('en'));
    final rough = Place(35, 139, precision: 10);
    expect(awayText(l, const Spot(35.1, 139), rough), l.insideToo);
    expect(awayText(l, const Spot(35, 139), Place(35, 139)), l.nearYou);
    // The own place can be wrong by 2 km: nothing exact to say.
    const own = Spot(35, 139, accuracy: 2000);
    expect(awayText(l, own, Place(35.01, 139)), isNull);
    expect(awayText(l, own, Place(35.01, 139, precision: 14)), isNull);
    expect(awayText(l, own, rough), l.insideToo);
    expect(awayText(l, own, Place(35.5, 139)), startsWith('About 56 km'));
  });

  group('OwnPlace', () {
    const channel = EventChannel('mesh/place');
    late MockStreamHandlerEventSink phone;
    late int listening;
    void state(AppLifecycleState s) =>
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(s);
    testWidgets('only while somebody looks, and never an old place', (t) async {
      listening = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
            channel,
            MockStreamHandler.inline(
              onListen: (_, sink) {
                listening++;
                phone = sink;
              },
              onCancel: (_) => listening--,
            ),
          );

      // An event takes a few turns to arrive.
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await t.pump();
        }
      }

      final own = OwnPlace();
      await settle();
      expect(listening, 0);
      own.wanted = true;
      await settle();
      expect(listening, 1);
      phone.success([35.1, 139.2, 12.5]);
      await settle();
      expect((own.value!.position.lat, own.value!.accuracy), (35.1, 12.5));

      // Switched off, and on again.
      phone.success(null);
      await settle();
      expect(own.value, isNull);
      expect(listening, 1);
      phone.success([35.1, 139.2, 12.5]);
      await settle();
      expect(own.value, isNotNull);

      state(AppLifecycleState.inactive);
      state(AppLifecycleState.hidden);
      await settle();
      expect((listening, own.value), (0, null));
      state(AppLifecycleState.inactive);
      state(AppLifecycleState.resumed);
      await settle();
      expect(listening, 1);

      // No news for a while: not known any more. A rough place stays longer.
      phone.success([35.1, 139.2, 12.5]);
      await settle();
      await t.pump(const Duration(seconds: 61));
      expect(own.value, isNull);
      phone.success([35.1, 139.2, 2000.0]);
      await settle();
      await t.pump(const Duration(minutes: 20));
      expect(own.value, isNotNull);

      own.wanted = false;
      await settle();
      expect((listening, own.value), (0, null));
      own.dispose();
    });
  });

  group('map page', () {
    late AppController c;
    late SimulatedLink link;
    String? answer;
    setUp(() {
      answer = 'denied';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('mesh/phone'), (
            m,
          ) async {
            if (m.method == 'location') return answer;
            throw MissingPluginException();
          });
    });

    Future<void> open(
      WidgetTester t,
      String lang, {
      double scale = 1,
      Size size = const Size(360, 720),
    }) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      c = AppController(
        folder,
        makeLink: (_) =>
            link = SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await c.connect(const MyDevice(SimulatedLink.id, 'Simulated'));
      for (var i = 0; i < 1500 && !c.isReady; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: Locale(lang),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pump();
    }

    Future<void> close(WidgetTester t) async {
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    }

    testWidgets('the sources are written out only the first time', (t) async {
      await t.runAsync(() => open(t, 'en'));
      // Once more, with the clock of the test.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('en'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pump();
      final line = find.textContaining('OpenStreetMap');
      Future<void> toMap() async {
        await t.tap(find.text('Map').last);
        await t.pump();
      }

      // Not while nobody looks at the map, and not without a map.
      await toMap();
      await t.tap(find.text('Messages').last);
      await t.pump();
      await t.pump(const Duration(seconds: 9));
      await toMap();
      expect(line, findsOneWidget);
      SimpleMap.last.onFailed();
      await t.pump();
      expect(line, findsNothing);
      await t.pump(const Duration(seconds: 9));
      SimpleMap.last.onAgain();
      await t.pump();
      expect(line, findsOneWidget);
      await t.pump(const Duration(seconds: 7));
      expect(line, findsOneWidget);
      // The time in the background does not count.
      void life(List<AppLifecycleState> states) =>
          states.forEach(t.binding.handleAppLifecycleStateChanged);
      life([
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      await t.pump(const Duration(seconds: 9));
      life([
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await t.pump();
      expect(line, findsOneWidget);
      await t.pump(const Duration(seconds: 7));
      expect(line, findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      expect(line, findsNothing);

      // The photo has others.
      final photo = find.textContaining('GSI Tiles,');
      await t.tap(find.byTooltip('Map type'));
      await t.pumpAndSettle();
      await t.tap(find.text('Aerial photo'));
      await t.pump();
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
      expect(photo, findsOneWidget);
      await t.pump(const Duration(seconds: 9));
      expect(photo, findsNothing);

      // The button has a name and opens the whole list.
      expect(find.bySemanticsLabel('Map sources'), findsOneWidget);
      await t.tap(find.byIcon(Icons.info_outline_rounded).last);
      await t.pumpAndSettle();
      expect(find.text('Map sources'), findsOneWidget);
      expect(line, findsOneWidget);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(line, findsNothing);
      await close(t);
    });

    testWidgets('a touch on the map hides the sources', (t) async {
      await t.runAsync(() => open(t, 'en'));
      await t.tap(find.text('Map').last);
      await t.pump();
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      await t.tapAt(t.getCenter(find.byType(SimpleMap)));
      await t.pump();
      expect(find.textContaining('OpenStreetMap'), findsNothing);
      await close(t);
    });

    testWidgets('people, a rough position and 3D', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        expect(find.text('Hana 2 min ago'), findsOneWidget);
        expect(SimpleMap.last.marks.map((m) => m.old), [false, true]);
        expect(SimpleMap.last.showOwn, isFalse);

        await t.tap(find.text('Tanaka 25 min ago'));
        await t.pump();
        expect(SimpleMap.last.selected, SimulatedLink.tanaka);
        expect(SimpleMap.last.area, isNotNull);
        expect(find.textContaining('rough position'), findsOneWidget);
        await t.tap(find.byTooltip('Close'));
        await t.pump();
        expect(SimpleMap.last.area, isNull);

        await t.tap(find.byTooltip('Show in 3D'));
        await t.pump();
        expect(SimpleMap.last.threeD, isTrue);
        expect(find.byTooltip('Turn north up'), findsNothing);
        final at = SimpleMap.last.start.at;
        SimpleMap.last.onMoved(MapCamera(at, 13, bearing: 40, pitch: 60));
        await t.pump();
        var north = 0;
        SimpleMap.last.mover.onNorth = () => north++;
        await t.tap(find.byTooltip('Turn north up'));
        expect(north, 1);
        SimpleMap.last.onMoved(MapCamera(at, 13, bearing: 359.9, pitch: 60));
        await t.pump();
        expect(find.byTooltip('Turn north up'), findsNothing);
        await close(t);
      });
    });

    testWidgets('no map: the people are still there', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        SimpleMap.last.onFailed();
        await t.pump();
        expect(SimpleMap.last.style, emptyStyle);
        expect(find.text('Hana 2 min ago'), findsOneWidget);
        expect(find.byTooltip('Show in 3D'), findsNothing);
        await t.tap(find.text('Try again'));
        await t.pump();
        expect(SimpleMap.last.empty, isFalse);
        await close(t);
      });
    });

    testWidgets('the own place only after a yes', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        Future<void> press() async {
          await t.tap(find.byTooltip('Show where I am'));
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await t.pump();
          await t.pump(const Duration(milliseconds: 400));
        }

        await press();
        expect(find.textContaining('not allowed'), findsOneWidget);
        expect(SimpleMap.last.showOwn, isFalse);
        await t.tap(find.text('Close'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));

        answer = 'granted';
        await press();
        expect(SimpleMap.last.showOwn, isTrue);
        MapCamera? to;
        SimpleMap.last.mover.onGo = (x) => to = x;
        SimpleMap.last.onOwn(const Spot(35.44, 139.18));
        await t.pump();
        expect(to!.at.lat, 35.44);
        await t.tap(find.text('Hana 2 min ago'));
        await t.pump();
        expect(find.textContaining('About 2.3 km northwest'), findsOneWidget);
        await t.tap(find.byTooltip('Close'));
        await t.pump();

        // Not known any more: no distance from an old place.
        SimpleMap.last.onOwn(null);
        await t.pump();

        // A place that comes late moves the map, but not after the user did.
        final now = SimpleMap.last.start;
        for (final moved in [false, true]) {
          to = null;
          await press();
          SimpleMap.last.onMoved(
            MapCamera(Spot(now.at.lat + (moved ? 1 : 0), now.at.lon), now.zoom),
          );
          SimpleMap.last.onOwn(const Spot(35.44, 139.18));
          await t.pump();
          expect(to, moved ? isNull : isNotNull);
          SimpleMap.last.onOwn(null);
          SimpleMap.last.onMoved(now);
          await t.pump();
        }
        await t.tap(find.text('Hana 2 min ago'));
        await t.pump();
        expect(find.textContaining('About 2.3 km'), findsNothing);
        await t.tap(find.byTooltip('Close'));
        await t.pump();

        // Nobody looks at the map: the place is not needed.
        await t.tap(find.text('Devices').last);
        await t.pump();
        expect(SimpleMap.last.showOwn, isFalse);
        expect(SimpleMap.last.shown, isFalse);
        await close(t);
      });
    });

    /// The own place is on the map, and the next tap lets it turn.
    Future<Spot> atOwn(WidgetTester t) async {
      const own = Spot(35.44, 139.18);
      answer = 'granted';
      await t.tap(find.byTooltip('Show where I am'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
      SimpleMap.last
        ..onCompass!(CompassState.good)
        ..onOwn(own)
        ..onMoved(const MapCamera(own, 14));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      return own;
    }

    testWidgets('the map turns, and north comes back', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        final own = await atOwn(t);
        expect(SimpleMap.last.turning, isFalse);
        MapCamera? north;
        SimpleMap.last.mover.onGoNorth = (x) => north = x;

        for (final back in ['Stop turning the map', 'Turn north up']) {
          await t.tap(find.byTooltip('Turn the map with me'));
          await t.pump();
          expect(SimpleMap.last.turning, isTrue);
          SimpleMap.last.onMoved(MapCamera(own, 14, bearing: 120));
          await t.pump();
          // In 2D as well.
          expect(find.byTooltip('Turn north up'), findsOneWidget);
          north = null;
          await t.tap(find.byTooltip(back));
          await t.pump();
          expect(SimpleMap.last.turning, isFalse);
          expect((north!.at.lat, north!.zoom), (own.lat, 14));
          SimpleMap.last.onMoved(MapCamera(own, 14));
          await t.pump();
          expect(find.byTooltip('Turn north up'), findsNothing);
        }
        await close(t);
      });
    });

    testWidgets('what stops the turning', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        final own = await atOwn(t);
        Future<void> turn() async {
          await t.tap(find.byTooltip('Turn the map with me'));
          await t.pump();
          expect(SimpleMap.last.turning, isTrue);
        }

        // Moved by a finger: it stays as it is, and the next tap goes back.
        await turn();
        SimpleMap.last.onStopped!();
        SimpleMap.last.onMoved(
          MapCamera(Spot(own.lat + 0.1, own.lon), 14, bearing: 120),
        );
        await t.pump();
        expect(SimpleMap.last.turning, isFalse);
        expect(find.byTooltip('Show where I am'), findsOneWidget);
        expect(find.byTooltip('Turn north up'), findsOneWidget);
        await atOwn(t);

        // A person is opened.
        await turn();
        await t.tap(find.text('Hana 2 min ago'));
        await t.pump();
        expect(SimpleMap.last.turning, isFalse);
        await t.tap(find.byTooltip('Close'));
        await t.pump();
        SimpleMap.last.onMoved(MapCamera(own, 14));
        await t.pump();

        // Nobody looks at the map: it goes on later.
        await turn();
        await t.tap(find.text('Devices').last);
        await t.pump();
        SimpleMap.last.onOwn(null);
        await t.pump();
        await t.tap(find.text('Map').last);
        await t.pump();
        SimpleMap.last.onOwn(own);
        await t.pump();
        expect(SimpleMap.last.turning, isTrue);

        // The own place is not known any more.
        SimpleMap.last.onOwn(null);
        await t.pump();
        expect(SimpleMap.last.turning, isFalse);
        await close(t);
      });
    });

    testWidgets('turning is offered only where the map shows me', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        final own = await atOwn(t);
        // Walked away without touching the map.
        SimpleMap.last.onOwn(Spot(own.lat + 0.01, own.lon));
        await t.pump();
        expect(find.byTooltip('Show where I am'), findsOneWidget);
        SimpleMap.last.onOwn(own);
        await t.pump();
        expect(find.byTooltip('Turn the map with me'), findsOneWidget);
        // All of Japan does not turn.
        SimpleMap.last.onMoved(MapCamera(own, 5));
        await t.pump();
        expect(find.byTooltip('Show where I am'), findsOneWidget);
        await close(t);
      });
    });

    for (final lang in ['ja', 'en']) {
      testWidgets('turning has room on its side, $lang', (t) async {
        await t.runAsync(() async {
          await open(t, lang, size: const Size(667, 375), scale: 1.5);
          answer = 'granted';
          await t.tap(find.byIcon(Icons.my_location_rounded));
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await t.pump();
          const own = Spot(35.44, 139.18);
          SimpleMap.last
            ..onOwn(own)
            ..onMoved(const MapCamera(own, 14))
            ..onCompass!(CompassState.bad);
          await t.pump();
          await t.tap(find.byIcon(Icons.my_location_rounded));
          await t.pump();
          expect(SimpleMap.last.turning, isTrue);
          expect(
            find.byIcon(Icons.navigation_rounded).hitTestable(),
            findsNWidgets(2),
          );
          await close(t);
        });
      });
    }

    testWidgets('a bad compass, and none at all', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        await atOwn(t);
        SimpleMap.last.onCompass!(CompassState.bad);
        await t.pump();
        // Only somebody who wants to use it has to know.
        expect(find.textContaining('figure of eight'), findsNothing);
        await t.tap(find.byTooltip('Turn the map with me'));
        await t.pump();
        expect(find.textContaining('figure of eight'), findsOneWidget);
        SimpleMap.last.onCompass!(CompassState.good);
        await t.pump();
        expect(find.textContaining('figure of eight'), findsNothing);
        expect(SimpleMap.last.turning, isTrue);
        await t.tap(find.byTooltip('Stop turning the map'));
        await t.pump();

        SimpleMap.last.onCompass!(CompassState.missing);
        await t.pump();
        await t.tap(find.byTooltip('Turn the map with me'));
        await t.pump();
        expect(SimpleMap.last.turning, isFalse);
        expect(find.textContaining('has no compass'), findsOneWidget);
        await close(t);
      });
    });

    testWidgets('turning does not write to the disk all the time', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        final own = await atOwn(t);
        await t.tap(find.byTooltip('Turn the map with me'));
        await t.pump();
        final file = File('${folder.path}/map.json');
        final before = file.readAsStringSync();
        SimpleMap.last.onMoved(
          MapCamera(Spot(own.lat + 0.01, own.lon), 14, bearing: 50),
        );
        expect(file.readAsStringSync(), before);
        SimpleMap.last.onStopped!();
        SimpleMap.last.onMoved(
          MapCamera(Spot(own.lat + 0.01, own.lon), 14, bearing: 50),
        );
        expect(file.readAsStringSync(), isNot(before));
        await close(t);
      });
    });

    for (final size in const [Size(800, 360), Size(667, 375)]) {
      testWidgets('every button can be pressed on its side, $size', (t) async {
        await t.runAsync(() async {
          await open(t, 'en', size: size);
          await t.tap(find.byTooltip('Show in 3D'));
          await t.pump();
          final at = SimpleMap.last.start.at;
          SimpleMap.last.onMoved(MapCamera(at, 13, bearing: 40, pitch: 60));
          await t.pump();
          for (final b in [
            'Search for a place',
            'Turn north up',
            'Show flat',
            'Map type',
            'Show where I am',
          ]) {
            expect(find.byTooltip(b).hitTestable(), findsOneWidget, reason: b);
          }
          await close(t);
        });
      });
    }

    testWidgets('no place in the log', (t) async {
      await t.runAsync(() async {
        await open(t, 'en');
        link.receivePlace(35.4498, 139.1449);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        await t.pump();
        expect(SimpleMap.last.marks.first.at.lat, 35.4498);
        await close(t);
      });
      final logs = folder.listSync().whereType<File>().where(
        (f) => f.path.contains('log'),
      );
      expect(logs, isNotEmpty);
      for (final f in logs) {
        final all = String.fromCharCodes(f.readAsBytesSync());
        expect(all, isNot(matches(RegExp(r'35\.?4[45]|139\.?1'))));
        expect(all.toLowerCase(), isNot(contains('latitude')));
      }
    });

    for (final lang in ['ja', 'en']) {
      testWidgets('large letters, $lang', (t) async {
        await t.runAsync(() async {
          await open(t, lang, scale: 2);
          await t.tap(find.textContaining('Tanaka').last);
          await t.pump();
          expect(t.takeException(), isNull, reason: 'person');
          await t.tap(find.byTooltip(lang == 'ja' ? '閉じる' : 'Close'));
          await t.pump();
          await t.tap(find.byTooltip(lang == 'ja' ? '地図の種類' : 'Map type'));
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
          await t.tap(find.text(lang == 'ja' ? '航空写真' : 'Aerial photo'));
          await t.pump();
          expect(SimpleMap.last.kind, MapKind.photo);
          expect(find.byType(Switch), findsOneWidget);
          await close(t);
        });
      });
    }
  });
}
