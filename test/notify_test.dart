import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/notify/local_notifier.dart';
import 'package:karida_mesh/notify/notifier.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

class FakeNotifier extends NoNotifier {
  final shown = <({String talk, String title, List<String> lines})>[];
  final removed = <String>[];
  late void Function(String talk) tap;
  bool broken = false;
  String? launchedBy;

  @override
  Future<void> start(void Function(String talk) onTap) async => tap = onTap;
  @override
  Future<void> checkLaunch() async {
    if (launchedBy case final t?) tap(t);
  }

  @override
  Future<void> show({
    required String talk,
    required String title,
    required List<String> lines,
  }) async {
    if (broken) throw StateError('broken');
    shown.add((talk: talk, title: title, lines: lines));
  }

  @override
  Future<void> remove(String talk) async => removed.add(talk);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  final hana = Talk.person(SimulatedLink.own, SimulatedLink.hana);
  late Directory folder;
  late SimulatedLink link;
  late FakeNotifier n;
  late AppController c;

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  void screen(AppLifecycleState s) => c.didChangeAppLifecycleState(s);
  Future<void> ready() async {
    await c.begin();
    await c.connect(device);
    await until(() => c.isReady);
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    n = FakeNotifier();
    c = AppController(
      folder,
      notifier: n,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('team and person: sender, text and all new messages', () async {
    await ready();
    screen(AppLifecycleState.paused);
    link.receiveText(text: 'one', id: 11);
    link.receiveText(text: 'two', id: 12);
    link.receiveText(text: 'private', id: 13, to: SimulatedLink.own);
    await until(() => n.shown.length == 3);
    expect(n.shown[1].talk, c.teamTalk);
    expect(n.shown[1].lines, ['Hana: one', 'Hana: two']);
    expect(n.shown[2].talk, hana);
    expect((n.shown[2].title, n.shown[2].lines.single), ('Hana', 'private'));
    expect((c.unseen(c.teamTalk), c.unseen(hana), c.unseenTotal), (2, 1, 3));
    c.dispose();
  });

  test('no notification: on the screen, twice, other channel', () async {
    await ready();
    screen(AppLifecycleState.resumed);
    link.receiveText(text: 'one', id: 11);
    await until(() => c.unseenTotal == 1);
    expect(n.shown, isEmpty);

    screen(AppLifecycleState.paused);
    link.receiveText(text: 'one', id: 11);
    link.receiveText(text: 'other', id: 12, channel: 1);
    link.receiveText(text: 'two', id: 13);
    await until(() => n.shown.isNotEmpty);
    expect(n.shown.single.lines, ['Hana: one', 'Hana: two']);
    expect(c.unseenTotal, 2);
    c.dispose();
  });

  test('seen messages stay seen after a restart', () async {
    await ready();
    screen(AppLifecycleState.paused);
    link.receiveText(text: 'one', id: 11);
    await until(() => c.unseenTotal == 1);
    c.markSeen(c.teamTalk!);
    expect(c.unseenTotal, 0);
    expect(n.removed, [c.teamTalk]);
    link.receiveText(text: 'two', id: 12);
    await until(() => c.unseenTotal == 1);
    c.dispose();

    c = AppController(folder, makeLink: (_) => SimulatedLink());
    await c.begin();
    expect(c.unseenTotal, 1);
    c.dispose();
  });

  test('a broken notification loses no message and logs no text', () async {
    await ready();
    n.broken = true;
    screen(AppLifecycleState.paused);
    link.receiveText(text: 'very private', id: 11);
    await until(() => c.teamMessages.isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    c.dispose();
    final log = File('${folder.path}/log.jsonl').readAsStringSync();
    expect(log, contains('notification_failed'));
    expect(log, isNot(contains('very private')));
  });

  test('a tap that started the app is found, whoever is faster', () async {
    const channel = MethodChannel('mesh/phone');
    var fresh = true;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (m) async {
      if (m.method != 'isNewScreen') throw MissingPluginException();
      final was = fresh;
      fresh = false;
      return was;
    });
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    n.launchedBy = 'c:x';
    screen(AppLifecycleState.resumed); // Before notifications are ready.
    await c.begin();
    expect(c.openTalk.value, 'c:x');

    // The next time the app comes to the front, the old tap is over.
    c.openTalk.value = null;
    screen(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(c.openTalk.value, isNull);
    c.dispose();
  });

  testWidgets('a tap opens the person, and the number disappears', (t) async {
    await t.runAsync(() async {
      await ready();
      screen(AppLifecycleState.paused);
      link.receiveText(text: 'to me', id: 11, to: SimulatedLink.own);
      await until(() => n.shown.isNotEmpty);
      await t.pumpWidget(KaridaMesh(c, locale: const Locale('en')));
      await t.pump();
      expect(c.unseenTotal, 1); // Nobody has looked yet.
      expect(find.text('1'), findsWidgets);

      screen(AppLifecycleState.resumed);
      n.tap(hana);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('to me'), findsOneWidget);
      expect(c.unseenTotal, 0);
      expect(n.removed, contains(hana));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  testWidgets('a team message is not seen while another tab is open', (
    t,
  ) async {
    await t.runAsync(() async {
      await ready();
      screen(AppLifecycleState.resumed);
      await t.pumpWidget(KaridaMesh(c, locale: const Locale('en')));
      await t.pump();
      await t.tap(find.text('Devices').last);
      await t.pump(const Duration(seconds: 1));
      link.receiveText(text: 'one', id: 11);
      await until(() => c.teamMessages.isNotEmpty);
      await t.pump();
      await t.pump();
      expect(c.unseenTotal, 1);
      await t.tap(find.text('Messages').last);
      await t.pump(const Duration(seconds: 1));
      await t.pump();
      expect(c.unseenTotal, 0);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('the id of a notification is stable and free', () {
    expect(LocalNotifier.idOf(hana), LocalNotifier.idOf(hana));
    expect(LocalNotifier.idOf(hana), isNot(LocalNotifier.idOf('c:x')));
    expect(LocalNotifier.idOf(hana), greaterThan(9));
  });
}
