import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/search/found_panel.dart';
import 'package:karida_mesh/app/map/search/found_place.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

const yari = {
  'name': '槍ヶ岳',
  'kana': 'やりがたけ',
  'en': 'Mount Yari',
  'kind': 'peak',
  'ele': 3180,
  'lat': 36.342,
  'lon': 137.6476,
  'prefecture': {'ja': '長野県', 'en': 'Nagano'},
};
const lake = {
  'name': '琵琶湖',
  'kind': 'lake',
  'lat': 35.3,
  'lon': 136.1,
  'size': 0.5,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = lookupL10n(const Locale('en'));
  final ja = lookupL10n(const Locale('ja'));

  group('answers', () {
    const near = MapCamera(Spot(36.3456, 137.6543), 12);

    Future<FoundPlaces> ask(Object answer, {int status = 200}) => searchPlaces(
      'yari',
      near,
      client: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode(answer)),
          status,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );

    test('only the words and a rough place go out', () {
      final close = searchAddress('槍ヶ岳 長野', near);
      expect(close.host, 'maps.karida.jp');
      expect(close.path, '/search');
      expect(close.queryParameters, {'q': '槍ヶ岳 長野', 'near': '36.3,137.7'});
      expect(searchAddress('a&b=c', MapCamera.japan).queryParameters, {
        'q': 'a&b=c',
      });
    });

    test('names and details in both languages', () async {
      final p = (await ask({
        'results': [yari],
      })).all.single;
      expect((p.title(en), p.second(en)), ('Mount Yari', '槍ヶ岳'));
      expect((p.title(ja), p.second(ja)), ('槍ヶ岳', 'やりがたけ'));
      expect(p.details(en), 'Mountain, 3,180 m, Nagano');
      expect(p.details(ja), '山、3,180 m、長野県');
      expect('$p', 'FoundPlace');
    });

    test('what is incomplete or new does not break the list', () async {
      final found = await ask({
        'results': [
          lake,
          {'name': 'no place'},
          {...yari, 'lat': 99},
          'text',
          {...lake, 'kind': 'moon', 'en': 3, 'prefecture': 'x'},
        ],
        'fuzzy': true,
      });
      expect(found.similar, isTrue);
      expect(found.all, hasLength(2));
      expect(found.all.first.title(en), '琵琶湖');
      expect(found.all.first.second(en), isNull);
      expect(found.all.last.details(en), 'Place');
    });

    test('a large place is shown as a whole', () {
      expect(FoundPlace.of(lake)!.metres, closeTo(55660, 1));
      expect(FoundPlace.of(lake)!.large, isTrue);
      expect(FoundPlace.of(yari)!.metres, isNull);
      expect(FoundPlace.of(yari)!.zoom, 13);
    });

    test('an error does not hold the words', () async {
      for (final wrong in [
        ask({'results': <Object>[]}, status: 429),
        ask({'error': 'x'}),
        ask(<Object>[]),
      ]) {
        await expectLater(
          wrong,
          throwsA(
            isA<FormatException>().having(
              (e) => '$e',
              'text',
              isNot(contains('yari')),
            ),
          ),
        );
      }
    });
  });

  group('screens', () {
    late Directory folder;
    late AppController c;

    /// What was searched, with the answers to give.
    late List<(String, Completer<FoundPlaces>)> asked;
    setUp(() {
      folder = Directory.systemTemp.createTempSync();
      asked = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('mesh/phone'),
            (_) async => throw MissingPluginException(),
          );
    });
    tearDown(() => folder.deleteSync(recursive: true));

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
          search: (words, _) {
            final answer = Completer<FoundPlaces>();
            asked.add((words, answer));
            return answer.future;
          },
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text(lang == 'ja' ? '地図' : 'Map').last);
      await t.pumpAndSettle();
      await t.tap(
        find.byTooltip(lang == 'ja' ? '場所を検索' : 'Search for a place'),
      );
      await t.pumpAndSettle();
    }

    /// The bar moves while it searches, so nothing settles then.
    Future<void> type(WidgetTester t, String words) async {
      await t.enterText(find.byType(TextField), words);
      await t.pump(const Duration(milliseconds: 350));
    }

    Future<void> answer(WidgetTester t, int n, List<Object> places) async {
      asked[n].$2.complete(
        FoundPlaces([for (final p in places) FoundPlace.of(p)!]),
      );
      await t.pumpAndSettle();
    }

    testWidgets('search, look, and keep it as a waypoint', (t) async {
      await open(t);
      expect(find.textContaining('no addresses'), findsOneWidget);
      await type(t, 'yari');
      await answer(t, 0, [yari, lake]);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      MapCamera? to;
      SimpleMap.last.mover.onGo = (x) => to = x;
      await t.tap(find.textContaining('Mount Yari'));
      await t.pumpAndSettle();
      expect(SimpleMap.last.found!.$2, 'Mount Yari');
      expect(to!.zoom, 13);
      // Above the panel, so the middle of the map is further south.
      expect(to!.at.lat, inExclusiveRange(36.2, 36.342));
      expect(find.text('Mountain, 3,180 m, Nagano'), findsOneWidget);

      await t.tap(find.text('Set a waypoint here'));
      await t.pumpAndSettle();
      // Nothing was written yet, so nobody asks.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(SimpleMap.last.found, isNotNull);
      await t.tap(find.text('Set a waypoint here'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final w = c.store.waypoints.all().single;
      expect((w.name, w.lat, w.lon), ('Mount Yari', 36.342, 137.6476));
      expect(SimpleMap.last.selectedPin, w.id);
      expect(SimpleMap.last.found, isNull);
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    });

    testWidgets('back closes the place, not the app', (t) async {
      await open(t);
      await type(t, 'yari');
      await answer(t, 0, [yari]);
      await t.tap(find.textContaining('Mount Yari'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(SimpleMap.last.found, isNull);
      expect(find.byTooltip('Search for a place'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('an answer to older words is not shown', (t) async {
      await open(t);
      await type(t, 'yari');
      await t.enterText(find.byType(TextField), 'biwa');
      // Before the pause in typing is over.
      asked[0].$2.complete(FoundPlaces([FoundPlace.of(yari)!]));
      await t.pump();
      expect(find.textContaining('Mount Yari'), findsNothing);
      await t.pump(const Duration(milliseconds: 350));
      await answer(t, 1, [lake]);
      expect(find.textContaining('琵琶湖'), findsOneWidget);
      expect([for (final (words, _) in asked) words], ['yari', 'biwa']);

      // Emptied while an answer is on its way.
      await type(t, 'yari');
      await t.tap(find.byTooltip('Clear'));
      await t.pump();
      await answer(t, 2, [yari]);
      expect(find.textContaining('Mount Yari'), findsNothing);
      expect(find.textContaining('no addresses'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    });

    testWidgets('nothing found, no internet, and again', (t) async {
      await open(t);
      await type(t, 'zzz');
      await answer(t, 0, []);
      expect(find.textContaining('No place found'), findsOneWidget);
      await type(t, 'yari');
      asked[1].$2.completeError(const SocketException('yari'));
      await t.pumpAndSettle();
      expect(find.textContaining('did not work'), findsOneWidget);
      await t.tap(find.text('Try again'));
      await t.pump();
      asked[2].$2.complete(FoundPlaces([FoundPlace.of(yari)!], similar: true));
      await t.pumpAndSettle();
      expect(find.textContaining('Similar names'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      for (final f in folder.listSync().whereType<File>()) {
        final all = latin1.decode(f.readAsBytesSync());
        expect(all, isNot(contains('yari')), reason: f.path);
      }
      expect(t.takeException(), isNull);
    });

    testWidgets('the search key does not wait, and asks once', (t) async {
      await open(t);
      await t.enterText(find.byType(TextField), 'yari');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pump();
      expect(asked, hasLength(1));
      await t.pump(const Duration(seconds: 1));
      expect(asked, hasLength(1));
      await answer(t, 0, [yari]);
      expect(find.textContaining('Mount Yari'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('results are announced, the source is not', (t) async {
      final handle = t.ensureSemantics();
      await open(t);
      await type(t, 'yari');
      await answer(t, 0, [yari, lake]);
      expect(
        t.getSemantics(find.bySemanticsLabel('2 places found')),
        isSemantics(isLiveRegion: true),
      );
      expect(
        t.getSemantics(find.text('© OpenStreetMap contributors')),
        isSemantics(isLiveRegion: false),
      );
      handle.dispose();
      await t.pumpWidget(const SizedBox());
    });

    // How far a place is from the top of the map, when the camera is [to].
    double top(MapCamera to, double lat, double height) {
      final metres = distance(to.at, Spot(lat, to.at.lon));
      final up = pointsFor(metres, lat, to.zoom);
      return height / 2 + (lat > to.at.lat ? -up : up);
    }

    for (final (size, scale) in [
      (const Size(360, 720), 1.0),
      (const Size(360, 720), 2.0),
      (const Size(320, 568), 1.3),
      (const Size(667, 375), 1.0),
      (const Size(844, 390), 1.3),
    ]) {
      testWidgets('next to the panel, also after the keyboard: $size, $scale', (
        t,
      ) async {
        await open(t, size: size, scale: scale);
        t.view.viewInsets = FakeViewPadding(bottom: size.height * 0.45);
        addTearDown(t.view.resetViewInsets);
        await type(t, 'x');
        await answer(t, 0, [lake, yari]);
        MapCamera? to;
        SimpleMap.last.mover.onGo = (x) => to = x;
        await t.tap(find.textContaining('琵琶湖'));
        // It goes away while the page closes.
        for (var i = 5; i >= 0; i--) {
          await t.pump(const Duration(milliseconds: 60));
          t.view.viewInsets = FakeViewPadding(bottom: size.height * 0.08 * i);
        }
        await t.pumpAndSettle();
        final map = t.getRect(find.byType(SimpleMap));
        final side = size.width > size.height;
        final rect = t.getRect(find.byType(FoundPanel));
        final panel = side ? map.height : rect.top - map.top;
        if (side) {
          // In the middle of what the panel leaves of the map.
          final metres = distance(to!.at, Spot(to!.at.lat, 136.1));
          final left = pointsFor(metres, to!.at.lat, to!.zoom);
          expect(to!.at.lon, greaterThan(136.1));
          expect(map.center.dx - left, closeTo((map.left + rect.left) / 2, 2));
        }
        // The whole lake, from its north to its south.
        expect(top(to!, 35.55, map.height), greaterThanOrEqualTo(0));
        expect(top(to!, 35.05, map.height), lessThanOrEqualTo(panel));
        expect(top(to!, 35.3, map.height), closeTo(panel / 2, 2));
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      });
    }

    testWidgets('a waypoint takes the place of what was found', (t) async {
      await open(t);
      await type(t, 'yari');
      await answer(t, 0, [yari]);
      await t.tap(find.textContaining('Mount Yari'));
      await t.pumpAndSettle();
      await t.tap(find.text('Set a waypoint here'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Search for a place'));
      await t.pumpAndSettle();
      await type(t, 'biwa');
      await answer(t, 1, [lake]);
      await t.tap(find.textContaining('琵琶湖'));
      await t.pumpAndSettle();
      expect(SimpleMap.last.found, isNotNull);
      expect(SimpleMap.last.selectedPin, isNull);
      SimpleMap.last.onPin!(SimpleMap.last.pins.single.id);
      await t.pumpAndSettle();
      expect(SimpleMap.last.found, isNull);
      expect(SimpleMap.last.selectedPin, isNotNull);
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    });

    for (final lang in ['ja', 'en']) {
      testWidgets('large letters, small phone, $lang', (t) async {
        await open(t, lang: lang, scale: 2, size: const Size(320, 568));
        expect(t.takeException(), isNull);
        await type(t, 'yari');
        await answer(t, 0, [yari, lake]);
        expect(t.takeException(), isNull);
        await t.tap(find.textContaining('槍ヶ岳'));
        await t.pumpAndSettle();
        expect(SimpleMap.last.found, isNotNull);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      });
    }
  });
}
