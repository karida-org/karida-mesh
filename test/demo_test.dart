import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/invite_screen.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/waypoint.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'notify_test.dart' show FakeNotifier;
import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const real = MyDevice('AA:BB', 'Real');
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync());
  tearDown(() => folder.deleteSync(recursive: true));

  AppController make() => AppController(
    folder,
    makeLink: (id) => id == SimulatedLink.demoId
        ? SimulatedLink.demo(
            delay: const Duration(milliseconds: 1),
            answerAfter: const Duration(milliseconds: 20),
          )
        : SimulatedLink(deviceId: id, delay: const Duration(milliseconds: 1)),
  );

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Future<AppController> demo() async {
    final c = make();
    await c.begin();
    await c.startDemo();
    await until(() => c.isReady);
    return c;
  }

  test('the app itself starts the demo without Bluetooth', () async {
    final c = AppController(folder);
    await c.begin();
    await c.startDemo();
    await until(() => c.isReady);
    expect(c.session!.link, isA<SimulatedLink>());
    c.dispose();
  });

  test('every name says that it is a demo', () async {
    final c = await demo();
    expect(c.isDemo, isTrue);
    expect(c.mayChange, isTrue);
    expect(c.others.map((p) => p.label), [
      'Hana (Demo)',
      'Tanaka (Demo)',
      'Pochi (Demo)',
    ]);
    expect(c.current!.name, 'T1000-E (Demo)');
    c.dispose();
  });

  test('a new key every time, never the one in the source code', () async {
    final keys = <String>{};
    for (var i = 0; i < 3; i++) {
      final c = await demo();
      final key = c.data!.settings.main!.settings.psk;
      expect(key, hasLength(32));
      expect(key, isNot(SimulatedLink.secretKey));
      keys.add('$key');
      c.dispose();
    }
    expect(keys, hasLength(3));
  });

  test('Hana answers, and ending leaves nothing', () async {
    final c = await demo();
    await c.send('Hello');
    await until(() => c.teamMessages.length == 2);
    expect(c.teamMessages.last.text, 'OK (Hello)');
    c.waypoints.save(
      Waypoint(name: 'Mine', lat: 35, lon: 139, made: DateTime(2026)),
    );
    await c.endDemo();
    expect(c.isDemo, isFalse);
    expect(c.devices, isEmpty);
    expect(c.current, isNull);
    expect(c.store.partners(SimulatedLink.own), isEmpty);
    expect(c.store.peers(SimulatedLink.own), isEmpty);
    expect(c.store.unseenCounts(), isEmpty);
    expect(c.waypoints.all().single.name, 'Mine');
    c.dispose();
  });

  test('ending while a message is on its way', () async {
    final c = await demo();
    final sending = c.send('Hello');
    await c.endDemo();
    await sending;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(c.isDemo, isFalse);
    c.dispose();
  });

  test('nothing of the demo is there after the app was closed', () async {
    final a = await demo();
    await a.send('Made-up message');
    await until(() => a.teamMessages.length == 2);
    a.dispose(); // Without ending the demo.
    for (final f in folder.listSync().whereType<File>()) {
      final all = String.fromCharCodes(f.readAsBytesSync());
      for (final text in ['Hana', 'Made-up message']) {
        expect(all, isNot(contains(text)), reason: f.path);
      }
    }
    final b = make();
    await b.begin();
    expect(b.isDemo, isFalse);
    expect(b.devices, isEmpty);
    expect(b.current, isNull);
    b.dispose();
  });

  test('a real device ends the demo and is saved', () async {
    final a = await demo();
    await a.connect(real);
    await until(() => a.isReady);
    expect(a.isDemo, isFalse);
    expect(a.mayChange, isTrue, reason: 'a T1000-E');
    expect(a.devices.map((d) => d.id), [real.id]);
    await a.startDemo(); // Only without a device.
    expect(a.isDemo, isFalse);
    a.dispose();
    final b = make();
    await b.begin();
    expect(b.devices.map((d) => d.id), [real.id]);
    b.dispose();
  });

  group('something else is chosen while a connection closes', () {
    late Completer<void> closing;
    late AppController c;
    final links = <String, SimulatedLink>{};
    final calls = <Object?>[];
    final answers = <Object?, Completer<void>>{};

    setUp(() async {
      closing = Completer<void>();
      links.clear();
      calls.clear();
      answers.clear();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const phone = MethodChannel('mesh/phone');
      messenger.setMockMethodCallHandler(phone, (m) async {
        if (m.method != 'keepAlive') throw MissingPluginException();
        calls.add(m.arguments);
        await answers[m.arguments]?.future;
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(phone, null));
      c = AppController(
        folder,
        makeLink: (id) => links[id] = switch (id) {
          SimulatedLink.demoId => _SlowDemo(closing.future),
          'broken' => _SlowLink(id, closing.future)..refusePairing = true,
          _ => _SlowLink(id, Future.value()),
        },
      );
      await c.begin();
    });

    Future<void> failed() async {
      await c.connect(const MyDevice('broken', 'Broken'));
      await until(() => c.session!.pairingRefused);
    }

    Future<void> pause() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    Future<void> expectOnlyReal() async {
      await until(() => c.isReady);
      expect(c.isDemo, isFalse);
      expect(c.devices.map((d) => d.id), [real.id]);
      expect(c.session!.link.deviceId, real.id);
      await c.send('To real people'); // The database is open.
      expect(c.teamMessages.single.text, 'To real people');
      final saved = File('${folder.path}/devices.json').readAsStringSync();
      expect(saved, isNot(contains('"${SimulatedLink.demoId}"')));
      c.dispose();
      final b = make();
      await b.begin();
      expect(b.teamMessages.single.text, 'To real people');
      expect(b.peers[SimulatedLink.hana]!.name, 'Hana');
      b.dispose();
    }

    test('first the demo, then a real device', () async {
      await failed();
      final demo = c.startDemo();
      await pause();
      final connect = c.connect(real);
      await pause();
      closing.complete();
      await Future.wait([demo, connect]);
      await expectOnlyReal();
    });

    test('first a real device, then the demo', () async {
      await failed();
      final connect = c.connect(real);
      await pause();
      final demo = c.startDemo();
      await pause();
      closing.complete();
      await Future.wait([demo, connect]);
      await until(() => c.isReady);
      expect(c.isDemo, isTrue);
      expect(c.devices.map((d) => d.id), [SimulatedLink.demoId]);
      expect(c.session!.link.deviceId, SimulatedLink.demoId);
      await c.send('Hello');
      expect(links[real.id]?.sent ?? const [], isEmpty);
      c.dispose();
    });

    test('a real device while the demo ends', () async {
      await c.startDemo();
      await until(() => c.isReady);
      final ending = c.endDemo();
      await pause();
      final connect = c.connect(real);
      await pause();
      closing.complete();
      await Future.wait([ending, connect]);
      await expectOnlyReal();
    });

    test('the demo while the phone still answers for a real device', () async {
      closing.complete();
      final on = answers[true] = Completer<void>();
      final off = answers[false] = Completer<void>();
      final connect = c.connect(real);
      await pause();
      final demo = c.startDemo();
      await pause();
      on.complete();
      await pause();
      expect((links[real.id]! as _SlowLink).opened, 0);
      off.complete();
      await Future.wait([demo, connect]);
      await until(() => c.isReady);
      expect(c.isDemo, isTrue);
      expect((links[real.id]! as _SlowLink).opened, 0);
      c.dispose();
    });

    test('the same device again connects and keeps running', () async {
      await failed();
      links['broken']!.refusePairing = false;
      final demo = c.startDemo();
      await pause();
      final connect = c.connect(const MyDevice('broken', 'Broken'));
      await pause();
      closing.complete();
      await Future.wait([demo, connect]);
      expect(c.isDemo, isFalse);
      expect(calls.last, isTrue);
      await until(() => c.isReady);
      expect(c.devices.single.id, 'broken');
      c.dispose();
    });
  });

  test(
    'the simulated device of old test builds does not hide the demo',
    () async {
      File('${folder.path}/devices.json').writeAsStringSync(
        '{"wanted":true,"current":"simulated","unsaved":[],"devices":'
        '[{"id":"simulated","name":"T1000-E"}]}',
      );
      var c = make();
      await c.begin();
      expect(c.devices, isEmpty);
      expect(c.session, isNull);
      await c.startDemo();
      await until(() => c.isReady);
      expect(c.isDemo, isTrue);
      c.dispose();

      // Real devices next to it stay.
      File('${folder.path}/devices.json').writeAsStringSync(
        '{"wanted":true,"current":"simulated","unsaved":[],"devices":'
        '[{"id":"simulated","name":"T1000-E"},{"id":"AA:BB","name":"Real"}]}',
      );
      c = make();
      await c.begin();
      expect(c.devices.single.id, real.id);
      expect(c.current!.id, real.id);
      c.dispose();
    },
  );

  test('the screen leaves the demo even if saving fails', () async {
    final c = await demo();
    Directory('${folder.path}/devices.json.new').createSync();
    bool? shown;
    c.addListener(() => shown = c.isDemo);
    await expectLater(c.endDemo(), throwsA(isA<FileSystemException>()));
    expect(shown, isFalse);
    c.dispose();
  });

  test('the demo asks for notifications by itself', () async {
    final n = FakeNotifier();
    final c = AppController(
      folder,
      notifier: n,
      makeLink: (_) =>
          SimulatedLink.demo(delay: const Duration(milliseconds: 1)),
    );
    await c.begin();
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await c.startDemo();
    await until(() => c.isReady);
    expect(n.askedInDemo, isTrue);
    c.dispose();
  });

  test('the log says that it was a demo', () async {
    final c = await demo();
    await c.endDemo();
    final events = c.log.entries.map((e) => e.event).toList();
    expect(events, containsAllInOrder(['demo_start', 'ready', 'demo_end']));
    expect(events.last, 'demo_end');
    c.dispose();
  });

  test('disconnect while the demo connects: it can start again', () async {
    final c = make();
    await c.begin();
    final starting = c.startDemo();
    await until(() => c.isDemo);
    await c.disconnect();
    await starting;
    expect(c.isDemo, isFalse);
    expect(c.devices, isEmpty);
    await c.startDemo();
    await until(() => c.isReady);
    expect(c.isDemo, isTrue);
    c.dispose();
  });

  Future<void> show(WidgetTester t, AppController c) => t.pumpWidget(
    KaridaMesh(
      c,
      locale: const Locale('en'),
      map: SimpleMap.new,
      areas: SimpleAreas(),
    ),
  );

  testWidgets('the map: to the made-up people, then as before', (t) async {
    await t.runAsync(() async {
      final c = make();
      await c.begin();
      await show(t, c);
      final map = File('${folder.path}/map.json');
      Future<void> frames() async {
        await t.pump();
        await t.pump();
      }

      await c.startDemo();
      await until(() => c.isReady);
      await frames();
      await t.tap(find.text('Map').last);
      await frames();
      final went = <MapCamera>[];
      SimpleMap.last.mover.onGo = went.add;
      expect(SimpleMap.last.marks, hasLength(3));
      SimpleMap.last.onMoved(const MapCamera(Spot(35.45, 139.15), 14));
      final saved = map.existsSync() ? map.readAsStringSync() : '';
      expect(saved, isNot(contains('camera')));

      await c.endDemo();
      await frames();
      expect(went.single.at, MapCamera.japan.at);
      SimpleMap.last.onMoved(went.single);
      expect(SimpleMap.last.marks, isEmpty);

      // The first real people are shown, as without a demo before.
      went.clear();
      await c.connect(real);
      await until(() => c.isReady);
      await frames();
      expect(went, hasLength(1));
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('a view from before comes back, a draft goes away', (t) async {
    await t.runAsync(() async {
      final map = File('${folder.path}/map.json')
        ..writeAsStringSync('{"camera":[43.0,141.0,11.0]}');
      final c = make();
      await c.begin();
      await show(t, c);
      Future<void> tab(String name) async {
        await t.tap(find.text(name).last);
        await t.pump();
        await t.pump();
      }

      await tab('Map');
      expect(SimpleMap.last.start.at.lat, 43);
      final went = <MapCamera>[];
      SimpleMap.last.mover.onGo = went.add;
      await c.startDemo();
      await until(() => c.isReady);
      await t.pump();
      await t.pump();
      expect(went.single.at.lat, closeTo(35.45, 0.1));
      SimpleMap.last.onMoved(went.single);
      await tab('Messages');
      await t.enterText(find.byType(TextField), 'draft');
      await c.endDemo();
      await t.pump();
      await t.pump();
      expect(find.text('draft'), findsNothing);
      expect((went.last.at.lat, went.last.zoom), (43, 11));
      expect(map.readAsStringSync(), contains('43.0'));
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('ending twice, and starting twice', () async {
    final c = make();
    await c.begin();
    await Future.wait([c.startDemo(), c.startDemo()]);
    await until(() => c.isReady);
    expect(c.devices, hasLength(1));
    await Future.wait([c.endDemo(), c.endDemo()]);
    expect(c.isDemo, isFalse);
    await c.startDemo();
    await until(() => c.isReady);
    c.dispose();
  });

  for (final lang in ['ja', 'en']) {
    testWidgets('the way of a reviewer, small phone, $lang', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final l = lookupL10n(Locale(lang));
      await t.runAsync(() async {
        final c = make();
        await c.begin();
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pump();

        Future<void> press(String text) async {
          final it = find.text(text).hitTestable();
          if (it.evaluate().isEmpty) {
            await t.scrollUntilVisible(
              it,
              100,
              scrollable: find.byType(Scrollable).hitTestable().first,
            );
          }
          await t.pump();
          await t.tap(it.last);
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          expect(t.takeException(), isNull, reason: text);
        }

        await press(l.tryDemo);
        await until(() => c.isReady);
        await t.pump();
        for (final tab in [l.tabMap, l.tabMessages, l.tabTeam, l.tabDevices]) {
          await press(tab);
          expect(find.text(l.demoLine), findsOneWidget, reason: tab);
        }

        await press(l.tabTeam);
        await press(l.joinTeam);
        await press(l.useDemoInvitation);
        expect(find.text(l.joinQuestion('Hike (Demo)')), findsOneWidget);
        expect(find.text(l.demoChange), findsOneWidget);
        await press(l.join);
        await until(() => !c.changing);
        await t.pump();
        expect(c.data!.main!.name, 'Hike (Demo)');
        await press(l.done);

        await press(l.otherTeams);
        final old = c.data!.settings.inUse.last.name;
        await t.tap(find.byTooltip(l.removeNamed(old)));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.text(l.demoChange), findsOneWidget);
        expect(find.text(l.messagesStay), findsNothing);
        await press(l.remove);
        await until(() => !c.changing);
        await t.pump();
        expect(c.data!.settings.inUse.map((s) => s.name), isNot(contains(old)));
        t
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await t.pump();
        await t.pump(const Duration(seconds: 1));

        await press(l.invite);
        expect(find.byType(InviteScreen), findsOneWidget);
        expect(find.text(l.demoInvite), findsOneWidget);
        t.state<NavigatorState>(find.byType(Navigator).first).pop();
        await t.pump();
        await t.pump(const Duration(seconds: 1));

        await press(l.tabDevices);
        await press(l.endDemo);
        await until(() => !c.isDemo);
        await t.pump();
        expect(find.text(l.demoLine), findsNothing);
        expect(find.text(l.tryDemo), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }
}

class _SlowLink extends SimulatedLink {
  _SlowLink(String id, this.closed)
    : super(deviceId: id, delay: const Duration(milliseconds: 1));
  final Future<void> closed;
  int opened = 0;

  @override
  void open({required bool standing}) {
    opened++;
    super.open(standing: standing);
  }

  @override
  Future<void> close() => closed.then((_) => super.close());
}

class _SlowDemo extends SimulatedLink {
  _SlowDemo(this.closed) : super.demo(delay: const Duration(milliseconds: 1));
  final Future<void> closed;

  @override
  Future<void> close() => closed.then((_) => super.close());
}
