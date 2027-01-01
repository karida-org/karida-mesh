import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/map_input.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/team_waypoint.dart';
import 'package:karida_mesh/data/waypoint.dart' show WaypointKind;
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'notify_test.dart' show FakeNotifier;
import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  const hana = SimulatedLink.hana, tanaka = SimulatedLink.tanaka;
  late Directory folder;
  late SimulatedLink link;
  late FakeNotifier n;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  int inHours(int h) =>
      DateTime.now().add(Duration(hours: h)).millisecondsSinceEpoch ~/ 1000;

  Waypoint bear({
    int id = 77,
    double lat = 35.45,
    String name = 'Bear tracks',
    int lockedTo = hana,
    int? expire,
    int icon = 0x26a0,
  }) => Waypoint(
    id: id,
    latitudeI: (lat * 1e7).round(),
    longitudeI: 1391600000,
    name: name,
    description: 'Fresh',
    lockedTo: lockedTo,
    icon: icon,
    expire: expire ?? inHours(48),
  );

  Future<AppController> ready() async {
    final c = AppController(
      folder,
      notifier: n = FakeNotifier(),
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
    await c.begin();
    await c.connect(device);
    await until(() => c.isReady);
    return c;
  }

  /// Until the app has read everything that was sent so far.
  Future<void> read(AppController c, void Function() send) async {
    final before = c.session!.packets;
    send();
    await until(() => c.session!.packets > before);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }

  test('arrives with a message and a notification, and is kept', () async {
    var c = await ready();
    await read(c, () => link.receiveWaypoint(bear(), id: 1));
    final w = c.teamWaypoints.single;
    expect(
      (w.id, w.lat, w.lon, w.name, w.note, w.kind, w.from),
      (77, 35.45, 139.16, 'Bear tracks', 'Fresh', WaypointKind.danger, hana),
    );
    expect('$w', 'TeamWaypoint');
    final m = c.teamMessages.single;
    expect((m.waypoint, m.text, m.from), (77, '⚠ Bear tracks', hana));
    expect(c.unseen(c.teamTalk), 1);
    expect(n.shown.single.lines, ['Hana: ⚠ Bear tracks']);
    // The device repeats it.
    await read(c, () => link.receiveWaypoint(bear(), id: 1));
    expect((c.teamMessages.length, n.shown.length), (1, 1));
    c.dispose();

    c = await ready();
    expect(c.teamWaypoints.single.name, 'Bear tracks');
    expect(c.teamMessages.single.waypoint, 77);
    c.dispose();
    // No name and no place in the log.
    // Without the times, which can hold the same digits.
    final log = File('${folder.path}/log.jsonl')
        .readAsStringSync()
        .replaceAll(RegExp(r'"t":"[^"]*"'), '');
    expect(log, contains('app_start'));
    expect(log, isNot(contains('Bear')));
    expect(log, isNot(contains('35.45')));
  });

  test('a change replaces the message, and is new again', () async {
    final c = await ready();
    await read(c, () => link.receiveWaypoint(bear(), id: 1));
    c.markSeen(c.teamTalk!);
    await read(c, () => link.receiveWaypoint(bear(lat: 35.5), id: 2));
    expect(c.teamWaypoints.single.lat, 35.5);
    expect(c.teamMessages, hasLength(1));
    expect(c.unseen(c.teamTalk), 1);
    // The same once more is nothing new. Only the end changes.
    c.markSeen(c.teamTalk!);
    await read(
      c,
      () => link.receiveWaypoint(bear(lat: 35.5, expire: 0), id: 3),
    );
    expect(c.teamWaypoints.single.until, isNull);
    expect((c.teamMessages.length, c.unseen(c.teamTalk)), (1, 0));
    c.dispose();
  });

  test('an old packet that comes again changes nothing', () async {
    final c = await ready();
    void first() => link.receiveWaypoint(bear(), id: 1);
    await read(c, first);
    await read(c, () => link.receiveWaypoint(bear(lat: 35.5), id: 2));
    await read(c, first);
    expect(c.teamWaypoints.single.lat, 35.5);
    expect(n.shown, hasLength(2));
    await read(c, () => link.receiveWaypoint(bear(expire: 1), id: 3));
    await read(c, first);
    expect(c.teamWaypoints, isEmpty);
    c.dispose();
  });

  test('only the owner changes and deletes a locked one', () async {
    final c = await ready();
    await read(c, () => link.receiveWaypoint(bear(), id: 1));
    for (final lockedTo in [0, hana, tanaka]) {
      await read(
        c,
        () => link.receiveWaypoint(
          bear(lat: 36, lockedTo: lockedTo),
          id: 10 + lockedTo,
          from: tanaka,
        ),
      );
    }
    await read(
      c,
      () => link.receiveWaypoint(bear(expire: 1), id: 3, from: tanaka),
    );
    expect(c.teamWaypoints.single.lat, 35.45);
    // Nobody sets one in the name of somebody else.
    await read(c, () => link.receiveWaypoint(bear(id: 5), id: 4, from: tanaka));
    expect(c.teamWaypoints, hasLength(1));

    await read(
      c,
      () => link.receiveWaypoint(
        // The place is not needed for it.
        Waypoint(id: 77, expire: 1, lockedTo: hana),
        id: 5,
      ),
    );
    expect(c.teamWaypoints, isEmpty);
    expect(c.teamMessages.single.waypoint, 77);
    c.dispose();
  });

  test('an open one can be changed by everybody, not by blocked', () async {
    final c = await ready();
    await read(c, () => link.receiveWaypoint(bear(lockedTo: 0), id: 1));
    await read(
      c,
      () => link.receiveWaypoint(
        bear(lockedTo: 0, name: 'Boar'),
        id: 2,
        from: tanaka,
      ),
    );
    final w = c.teamWaypoints.single;
    expect((w.name, w.from), ('Boar', tanaka));
    // Their version is hidden, and they cannot change or delete it any more.
    c.block(tanaka);
    expect(c.teamWaypoints, isEmpty);
    expect(c.teamMessages, isEmpty);
    c.unblock(tanaka);
    await read(c, () => link.receiveWaypoint(bear(lockedTo: 0), id: 9));
    c.block(tanaka);
    await read(
      c,
      () => link.receiveWaypoint(
        bear(lockedTo: 0, expire: 1),
        id: 3,
        from: tanaka,
      ),
    );
    expect(c.teamWaypoints.single.name, 'Bear tracks');
    c.block(hana);
    expect(c.teamWaypoints, isEmpty);
    c.unblock(hana);
    expect(c.teamWaypoints, hasLength(1));
    c.dispose();
  });

  test('what is not for the map', () async {
    final c = await ready();
    final bad = [
      bear(id: 0),
      Waypoint(id: 1, name: 'no place'),
      Waypoint(id: 2, latitudeI: 910000000, longitudeI: 1),
      bear(id: 3, expire: 1),
    ];
    for (final (i, w) in bad.indexed) {
      await read(c, () => link.receiveWaypoint(w, id: 20 + i));
    }
    // Not to the team, from another channel, or from this device.
    await read(
      c,
      () => link.receiveWaypoint(bear(), id: 30, to: SimulatedLink.own),
    );
    await read(c, () => link.receiveWaypoint(bear(), id: 31, channel: 5));
    await read(
      c,
      () => link.receiveWaypoint(
        bear(lockedTo: SimulatedLink.own),
        id: 32,
        from: SimulatedLink.own,
      ),
    );
    expect(c.teamWaypoints, isEmpty);
    expect(c.teamMessages, isEmpty);
    c.dispose();
  });

  test('it ends by itself', () async {
    final c = await ready();
    final soon = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 2;
    await read(c, () => link.receiveWaypoint(bear(expire: soon), id: 1));
    expect(c.teamWaypoints, hasLength(1));
    await until(() => c.teamWaypoints.isEmpty);
    expect(c.teamMessages, hasLength(1));
    c.dispose();
  });

  test('icons of other apps', () {
    expect(kindOfEmoji(0), WaypointKind.place);
    expect(kindOfEmoji('🦌'.runes.single), WaypointKind.animal);
    expect(kindOfEmoji('🏕'.runes.single), WaypointKind.camp);
    expect(kindOfEmoji('🚗'.runes.single), WaypointKind.car);
    for (final k in WaypointKind.values) {
      expect(kindOfEmoji(k.rune), k);
    }
  });

  for (final lang in ['ja', 'en']) {
    testWidgets('from the message to the map, keep and hide, $lang', (t) async {
      t.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final l = lookupL10n(Locale(lang));
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      /// It covers what is below for a few seconds.
      Future<void> closeNote() async {
        expect(find.byType(SnackBar), findsOneWidget);
        ScaffoldMessenger.of(t.element(find.byType(SimpleMap)))
            .removeCurrentSnackBar();
        await t.pumpAndSettle();
      }

      await t.runAsync(() async {
        final c = await ready();
        await read(c, () => link.receiveWaypoint(bear(), id: 1));
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pumpAndSettle();
        final pin = Pin.teamId(77);
        expect(SimpleMap.last.pins.single.id, pin);

        await tap(find.text(l.tabMessages).last);
        await tap(find.text(l.showOnMap));
        expect(SimpleMap.last.shown, isTrue);
        expect(SimpleMap.last.selectedPin, pin);
        expect(find.textContaining('Hana · '), findsOneWidget);

        await tap(find.text(l.keepForMe));
        final kept = c.waypoints.all().single;
        expect((kept.name, kept.lat), ('Bear tracks', 35.45));
        expect(SimpleMap.last.pins, hasLength(2));
        expect(SimpleMap.last.selectedPin, isNull);
        await closeNote();
        SimpleMap.last.onPin!(pin);
        await t.pumpAndSettle();

        await tap(find.text(l.hideWaypoint));
        expect(SimpleMap.last.pins.single.team, isFalse);
        expect(SimpleMap.last.selectedPin, isNull);

        // The way back.
        await closeNote();
        await tap(find.text(l.tabMessages).last);
        await tap(find.text(l.showOnMap));
        expect(SimpleMap.last.selectedPin, pin);

        await read(c, () => link.receiveWaypoint(bear(expire: 1), id: 2));
        await t.pumpAndSettle();
        expect(SimpleMap.last.selectedPin, isNull);
        expect(c.waypoints.all(), hasLength(1));
        await tap(find.text(l.tabMessages).last);
        expect(find.text(l.waypointOver), findsOneWidget);
        expect(find.text(l.showOnMap), findsNothing);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }

  testWidgets('the first look at the map goes there', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) =>
            link = SimulatedLink(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      // Without a device the app opens on another tab.
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('en'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(SimpleMap, skipOffstage: false), findsNothing);
      await c.connect(device);
      await until(() => c.isReady);
      await read(c, () => link.receiveWaypoint(bear(), id: 1));
      c.showWaypoint(c.teamWaypoints.single);
      await t.pumpAndSettle();
      expect(find.byType(SimpleMap), findsOneWidget);
      expect(SimpleMap.last.start.at.lat, 35.45);
      expect(SimpleMap.last.selectedPin, Pin.teamId(77));
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('nothing made up can be kept', (t) async {
    await t.runAsync(() async {
      final c = AppController(
        folder,
        makeLink: (_) =>
            link = SimulatedLink.demo(delay: const Duration(milliseconds: 1)),
      );
      await c.begin();
      await c.startDemo();
      await until(() => c.isReady);
      await read(c, () => link.receiveWaypoint(bear(), id: 1));
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('en'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pumpAndSettle();
      c.showWaypoint(c.teamWaypoints.single);
      await t.pumpAndSettle();
      expect(find.text('Hide'), findsOneWidget);
      expect(find.text('Keep for me'), findsNothing);
      final talk = c.teamTalk!;
      expect(c.store.teamWaypoints.all(talk), hasLength(1));
      await c.endDemo();
      expect(c.store.teamWaypoints.all(talk), isEmpty);
      expect(c.teamWaypoints, isEmpty);
      await t.pumpWidget(const SizedBox());
      c.dispose();
      final real = sqlite3.open('${folder.path}/mesh.db');
      for (final table in ['team_waypoints', 'waypoint_packets', 'messages']) {
        expect(real.select('SELECT * FROM $table'), isEmpty);
      }
      real.close();
    });
  });
}
