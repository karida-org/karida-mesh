import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/person_list.dart';
import 'package:karida_mesh/app/safety/blocked_screen.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'notify_test.dart' show FakeNotifier;
import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  const hana = SimulatedLink.hana, tanaka = SimulatedLink.tanaka;
  final hanaTalk = Talk.person(SimulatedLink.own, hana);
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

  void fromTanaka(String text, int id) => link.receive(
    FromRadio(
      packet: MeshPacket(
        id: id,
        from: tanaka,
        to: 0xffffffff,
        decoded: Data(
          portnum: PortNum.TEXT_MESSAGE_APP,
          payload: utf8.encode(text),
        ),
      ),
    ),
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

  List<String> texts(AppController c) => [
    for (final m in c.teamMessages) m.text,
  ];

  test('messages are hidden, also new ones, and come back', () async {
    final c = await ready();
    link.receiveText(text: 'before', id: 11);
    link.receiveText(text: 'private', id: 12, to: SimulatedLink.own);
    fromTanaka('from Tanaka', 13);
    await until(() => c.unseenTotal == 3);
    await c.send('mine');
    c.block(hana);
    expect(texts(c), ['from Tanaka', 'mine']);
    expect(c.personMessages(hana), isEmpty);
    expect((c.unseenTotal, c.unseen(hanaTalk)), (1, 0));

    link.receiveText(text: 'after', id: 14);
    fromTanaka('last', 15);
    await until(() => texts(c).contains('last'));
    expect(texts(c), ['from Tanaka', 'mine', 'last']);

    c.unblock(hana);
    expect(texts(c), ['before', 'from Tanaka', 'mine', 'after', 'last']);
    expect(c.personMessages(hana).single.text, 'private');
    c.dispose();
  });

  test('after undoing it, new is what came since the last look', () async {
    final c = await ready();
    link.receiveText(text: 'seen', id: 11);
    link.receiveText(text: 'private', id: 12, to: SimulatedLink.own);
    await until(() => c.unseenTotal == 2);
    c.block(hana);
    c.unblock(hana);
    expect(c.unseen(hanaTalk), 1, reason: 'blocked by mistake');

    c.block(hana);
    c.markSeen(c.teamTalk!);
    final packets = c.session!.packets;
    link.receiveText(text: 'hidden', id: 13);
    fromTanaka('from Tanaka', 14);
    await until(() => c.session!.packets == packets + 2);
    expect(c.unseen(c.teamTalk), 1);
    c.unblock(hana);
    expect(c.unseen(c.teamTalk), 2);
    c.dispose();
  });

  test('only notifications with their messages go, also of others', () async {
    final c = await ready();
    Message from(int sender, String talk, int id) => Message(
      id: 0,
      packetId: id,
      talk: talk,
      from: sender,
      text: 'x',
      time: DateTime(2026),
    );
    final other = Talk.channel('other team');
    c.store
      ..addMessage(from(hana, c.teamTalk!, 1))
      ..markSeen(c.teamTalk!)
      ..addMessage(from(tanaka, c.teamTalk!, 2))
      ..addMessage(from(hana, other, 3));
    c.block(hana);
    expect(n.removed, [other], reason: 'the other one shows Tanaka');
    c.dispose();
  });

  test('no notification, and the ones on the screen go away', () async {
    final c = await ready();
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    fromTanaka('from Tanaka', 11);
    link.receiveText(text: 'one', id: 21);
    link.receiveText(text: 'two', id: 22, to: SimulatedLink.own);
    await until(() => n.shown.length == 3);
    c.block(hana);
    expect(n.removed, unorderedEquals([c.teamTalk, hanaTalk]));
    // Tanaka's message is still new. It must not ring again for Hana's.
    link.receiveText(text: 'hidden', id: 12);
    link.receiveText(text: 'hidden too', id: 13, to: SimulatedLink.own);
    fromTanaka('last', 14);
    await until(() => n.shown.length == 4);
    expect(n.shown.last.lines, ['Tanaka: from Tanaka', 'Tanaka: last']);
    c.dispose();
  });

  test('still blocked after a restart, with the name', () async {
    final a = await ready();
    a.block(hana);
    a.dispose();
    final b = await ready();
    expect(b.blocked, {hana: 'Hana'});
    expect(b.others.map((p) => p.num), contains(hana));
    b.dispose();
  });

  testWidgets('somebody without a key can be opened to undo it', (t) async {
    t.view.physicalSize = const Size(375, 667);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final l = lookupL10n(const Locale('ja'));
    await t.runAsync(() async {
      final c = await ready();
      const stranger = Peer(0x1234, name: 'Stranger');
      c.data!.nodes[stranger.num] = stranger;
      c.block(stranger.num);
      Future<void> show(Widget home) async {
        await t.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            locale: const Locale('ja'),
            theme: MeshTheme.light,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: home,
          ),
        );
        await t.pumpAndSettle();
      }

      await show(BlockedScreen(c));
      // Whom, also with large text.
      expect(t.getSize(find.text('Stranger')).width, greaterThan(100));

      await show(
        Builder(
          builder: (x) => TextButton(
            onPressed: () => tapPerson(x, c, stranger),
            child: const Text('open'),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.text(l.noKeyTitle), findsNothing);
      await t.tap(find.text(l.unblock));
      expect(c.blocked, isEmpty);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('blocking in the demo does not touch real people', () async {
    final c = AppController(
      folder,
      makeLink: (_) =>
          SimulatedLink.demo(delay: const Duration(milliseconds: 1)),
    );
    await c.begin();
    await c.startDemo();
    await until(() => c.isReady);
    c.block(hana);
    expect(c.blocked, hasLength(1));
    await c.endDemo();
    expect(c.blocked, isEmpty);
    c.dispose();
  });

  test('a database of version 0.1.0 keeps its messages', () async {
    final a = await ready();
    link.receiveText(text: 'old', id: 11);
    await until(() => a.teamMessages.isNotEmpty);
    a.dispose();
    sqlite3.open('${folder.path}/mesh.db')
      ..execute(
        'DROP TABLE blocked; DROP TABLE rules; DROP TABLE team_waypoints; '
        'DROP TABLE sync_items; DROP TABLE sync_state; '
        'DROP TABLE backup_choice; '
        'DROP TABLE plans; DROP TABLE plan_state; DROP TABLE plan_points; '
        'DROP TABLE tracks; DROP TABLE track_points; '
        'ALTER TABLE waypoints DROP COLUMN arrived; '
        'DROP TABLE waypoint_packets; '
        'ALTER TABLE messages DROP COLUMN waypoint; PRAGMA user_version = 4;',
      )
      ..close();
    final b = await ready();
    expect(b.blocked, isEmpty);
    expect(texts(b), ['old']);
    b.dispose();
  });

  for (final lang in ['ja', 'en']) {
    testWidgets('block next to a message, undo in the list, $lang', (t) async {
      t.view.physicalSize = const Size(320, 720);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final l = lookupL10n(Locale(lang));
      await t.runAsync(() async {
        final c = await ready();
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pump();
        link.receiveText(text: 'unkind', id: 11);
        await until(() => c.teamMessages.isNotEmpty);

        Future<void> tap(Finder f) async {
          await t.ensureVisible(f);
          await t.tap(f);
          for (var i = 0; i < 8; i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          expect(t.takeException(), isNull);
        }

        await tap(find.text(l.tabMessages).last);
        expect(find.text('unkind'), findsOneWidget);
        await tap(find.byTooltip(l.personMenu));
        await tap(find.text(l.blockPerson));
        expect(find.text(l.blockLimit), findsOneWidget);
        await tap(find.text(l.cancel));
        expect(c.blocked, isEmpty);

        await tap(find.byTooltip(l.personMenu));
        await tap(find.text(l.blockPerson));
        await tap(find.text(l.block));
        expect(c.blocked, {hana: 'Hana'});
        expect(find.text('unkind'), findsNothing);

        // Nobody can write to them by mistake.
        await tap(find.text(l.toOnePerson));
        expect(find.textContaining(l.blockedTag), findsOneWidget);
        await tap(find.text('Hana'));
        expect(find.text(l.unblock), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        await tap(find.byType(BackButton));

        await tap(find.text(l.tabTeam).last);
        await tap(find.text(l.blockedPeople));
        await tap(find.text(l.unblock));
        expect(c.blocked, isEmpty);
        expect(find.text(l.nobodyBlocked), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }
}
