import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/own/own_trackers.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  const dog = Tracker(SimulatedLink.hana, 'Pochi', TrackerKind.animal);
  late Directory folder;
  late SimulatedLink link;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Future<AppController> ready({bool connect = true}) async {
    final c = AppController(
      folder,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
    await c.begin();
    if (connect) {
      await c.connect(device);
      await until(() => c.isReady);
    }
    return c;
  }

  Future<void> show(
    WidgetTester t,
    AppController c, {
    double scale = 1,
    Size size = const Size(375, 800),
    String language = 'en',
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: Locale(language),
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await t.pump();
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pump();
    await t.tap(f.first);
    await settle(t);
  }

  Iterable<Object> asked() => link.sent.where(
    (m) => m.hasPacket() && m.packet.decoded.portnum == PortNum.POSITION_APP,
  );

  Future<void> end(WidgetTester t, AppController c) async {
    await t.pumpWidget(const SizedBox());
    await c.disconnect();
    c.dispose();
  }

  test('are kept on the phone, with the chosen name everywhere', () async {
    final c = await ready();
    c.trackers.put(dog);
    expect(c.peers[dog.num]!.name, 'Pochi');
    expect(c.others.map((p) => p.label), contains('Pochi'));
    c.dispose();
    final b = await ready(connect: false);
    expect(b.trackers.all.single.kind, TrackerKind.animal);
    expect(b.peers[dog.num]!.name, 'Pochi');
    b.removeTracker(dog.num);
    expect(b.peers[dog.num]!.name, 'Hana');
    b.dispose();
    final d = await ready(connect: false);
    expect(d.trackers.all, isEmpty);
    d.dispose();
  });

  test('of the demo are never saved, and the real ones come back', () {
    final a = OwnTrackers(folder)..put(dog);
    a.startDemo(const Tracker(5, 'Rex (Demo)', TrackerKind.animal));
    expect(a.all.single.name, 'Rex (Demo)');
    a.put(const Tracker(6, 'Bag (Demo)', TrackerKind.thing));
    expect(a.all, hasLength(2));
    final file = File('${folder.path}/trackers.json').readAsStringSync();
    expect(file, isNot(contains('Demo')));
    a.endDemo();
    expect(a.all.single.name, 'Pochi');
    expect(OwnTrackers(folder).all.single.name, 'Pochi');
  });

  test('are not changed if they cannot be saved', () {
    final a = OwnTrackers(folder)..put(dog);
    Directory('${folder.path}/trackers.json.new').createSync();
    expect(() => a.remove(dog.num), throwsA(isA<FileSystemException>()));
    expect(a.of(dog.num), isNotNull);
  });

  testWidgets('add one, ask where it is, and see it on the map', (t) async {
    await t.runAsync(() async {
      final c = await ready();
      await show(t, c);
      await tap(t, find.text('Devices'));
      expect(find.text('Reached by radio'), findsOneWidget);
      await tap(t, find.text('Add a device heard by radio'));
      await tap(t, find.text('Hana'));
      await t.enterText(find.byType(TextField), 'Pochi');
      await t.pump();
      await tap(t, find.text('Save'));
      expect(c.trackers.all.single.name, 'Pochi');

      await tap(t, find.text('Pochi'));
      expect(asked(), isEmpty); // Only after the tap on the question.
      link.placeAfter = const Duration(milliseconds: 500);
      await tap(t, find.text('Where is it now?'));
      expect(find.text('Waiting for the answer'), findsOneWidget);
      expect(asked(), hasLength(1));
      await until(() => c.requests.of(dog.num)!.over);
      await settle(t);
      expect(find.text('Answer received'), findsOneWidget);
      // The radio tells only when it was sent.
      expect(find.text('Position sent just now'), findsWidgets);
      expect(
        find.textContaining('the last position the device knows'),
        findsOne,
      );

      await tap(t, find.text('Show on map').hitTestable());
      expect(find.text('Map').hitTestable(), findsOneWidget);
      expect(SimpleMap.last.selected, dog.num);
      expect(SimpleMap.last.marks.map((m) => m.name), contains('Pochi'));
      await end(t, c);
    });
  });

  testWidgets('several can be seen together on the map', (t) async {
    await t.runAsync(() async {
      final c = await ready();
      c.trackers.put(dog);
      await show(t, c);
      await tap(t, find.text('Devices'));
      expect(find.text('All on the map'), findsNothing);
      c.trackers.put(
        const Tracker(SimulatedLink.tanaka, 'Bag', TrackerKind.thing),
      );
      await settle(t);
      // The one that was silent for longer comes first.
      expect(
        t.getTopLeft(find.text('Bag')).dy,
        lessThan(t.getTopLeft(find.text('Pochi')).dy),
      );
      await tap(t, find.text('All on the map'));
      expect(find.text('Bag 25 min ago').hitTestable(), findsOneWidget);
      expect(SimpleMap.last.selected, isNull);
      await end(t, c);
    });
  });

  testWidgets('without an answer, says so and can go on', (t) async {
    await t.runAsync(() async {
      final c = await ready();
      c.trackers.put(dog);
      link.placeAnswer = PlaceAnswer.rests;
      await show(t, c);
      await tap(t, find.text('Devices'));
      await tap(t, find.text('Pochi'));
      await tap(t, find.text('Where is it now?'));
      await until(() => c.requests.of(dog.num)!.waits);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await settle(t);
      expect(find.textContaining('The question arrived'), findsOneWidget);
      await tap(t, find.text('Stop asking'));
      expect(c.requests.of(dog.num), isNull);
      // It was asked a moment ago.
      await tap(t, find.text('Where is it now?'));
      expect(find.textContaining('It was asked a short time ago'), findsOne);
      expect(asked(), hasLength(1));
      await end(t, c);
    });
  });

  testWidgets('cannot be asked without a connection', (t) async {
    await t.runAsync(() async {
      final first = await ready();
      first.trackers.put(dog);
      first.dispose();
      final c = await ready(connect: false);
      await c.disconnect();
      await show(t, c);
      await tap(t, find.text('Devices'));
      await tap(t, find.text('Pochi'));
      expect(find.text('Connect your device to ask.'), findsOneWidget);
      await end(t, c);
    });
  });

  testWidgets('fit on a small phone with large letters', (t) async {
    await t.runAsync(() async {
      final c = await ready();
      c.trackers.put(dog);
      for (final language in ['en', 'ja']) {
        await show(
          t,
          c,
          // The letters of the test font are about twice as wide as real ones.
          scale: 1.5,
          size: const Size(360, 740),
          language: language,
        );
        await tap(t, find.byIcon(Icons.smartphone_rounded));
        for (final f in [
          find.text('Pochi'),
          find.byIcon(Icons.my_location_rounded),
        ]) {
          await t.dragUntilVisible(
            f,
            find.byType(ListView).last,
            const Offset(0, -150),
          );
          // Only its first line may be there yet.
          await t.drag(find.byType(ListView).last, const Offset(0, -120));
          await settle(t);
          await tap(t, f);
        }
        expect(t.takeException(), isNull);
        c.requests.stop(dog.num);
        await t.pumpWidget(const SizedBox());
      }
      await end(t, c);
    });
  });
}
