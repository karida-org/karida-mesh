import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/waypoints/send_waypoint.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/data/team_waypoint.dart';
import 'package:karida_mesh/data/waypoint.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart' as mesh;
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  const own = SimulatedLink.own;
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

  Future<AppController> ready({bool public = false}) async {
    final c = AppController(
      folder,
      makeLink: (_) {
        link = SimulatedLink(delay: const Duration(milliseconds: 1));
        if (public) {
          link.current = DeviceSettings([
            Channel(
              index: 0,
              role: Channel_Role.PRIMARY,
              settings: ChannelSettings(psk: [1]),
            ),
          ], link.current.lora);
        }
        return link;
      },
    );
    await c.begin();
    await c.connect(device);
    await until(() => c.isReady);
    return c;
  }

  /// What went out by radio, the newest last.
  List<mesh.Waypoint> onAir() => [
    for (final m in link.sent)
      if (m.hasPacket() &&
          m.packet.decoded.portnum == PortNum.WAYPOINT_APP &&
          m.packet.to == 0xffffffff)
        mesh.Waypoint.fromBuffer(m.packet.decoded.payload),
  ];

  Waypoint keep(
    AppController c, {
    int id = 0,
    String name = 'Meeting',
    double lat = 35.4512345,
  }) {
    final n = c.waypoints.save(
      Waypoint(
        id: id,
        lat: lat,
        lon: 139.1623456,
        name: name,
        note: 'At 12:00',
        kind: WaypointKind.meeting,
        made: DateTime.now(),
      ),
    );
    return c.waypoints.all().firstWhere((w) => w.id == n);
  }

  test('sent as the standard message, changed and deleted', () async {
    final c = await ready();
    final end = DateTime.now().add(const Duration(hours: 3));
    var w = keep(c);
    expect(c.sentToTeam(w), isNull);
    await c.sendWaypoint(w, until: end);
    final first = onAir().single;
    expect(
      (
        first.latitudeI,
        first.longitudeI,
        first.name,
        first.description,
        first.lockedTo,
        first.icon,
        first.expire,
      ),
      (
        354512345,
        1391623456,
        'Meeting',
        'At 12:00',
        own,
        0x1f6a9,
        end.millisecondsSinceEpoch ~/ 1000,
      ),
    );
    final sent = c.sentToTeam(w)!;
    expect((sent.id, sent.differs(w)), (first.id, false));
    await until(() => c.messageOf(sent)?.delivery == Delivery.passedOn);
    expect(c.teamMessages.single.isMine, isTrue);
    expect(c.unseenTotal, 0);

    // A change stays here until it is sent.
    w = keep(c, id: w.id, name: 'Hut');
    expect(c.sentToTeam(w)!.differs(w), isTrue);
    expect(onAir(), hasLength(1));
    await c.sendWaypoint(w, until: null);
    expect((onAir().last.id, onAir().last.name), (first.id, 'Hut'));
    expect(onAir().last.expire, 0x7fffffff);
    expect(c.sentToTeam(w)!.differs(w), isFalse);
    expect(c.teamMessages, hasLength(1));

    expect(await c.endWaypoint(c.sentToTeam(w)!), isTrue);
    expect((onAir().last.id, onAir().last.expire), (first.id, 1));
    c.forgetSent(w);
    expect(c.teamWaypoints, isEmpty);
    c.dispose();
    final log = File('${folder.path}/log.jsonl').readAsStringSync();
    expect(log, isNot(contains('Meeting')));
  });

  test('is still known after a restart, and is private again later', () async {
    var c = await ready();
    final w = keep(c);
    final soon = DateTime.now().add(const Duration(seconds: 2));
    await c.sendWaypoint(w, until: soon);
    c.dispose();
    c = await ready();
    expect(c.sentToTeam(w), isNotNull);
    await until(() => c.sentToTeam(w) == null);
    expect(c.waypoints.all(), hasLength(1));
    c.dispose();
  });

  test('nobody else can take the place of ours', () async {
    final c = await ready();
    final w = keep(c);
    await c.sendWaypoint(w, until: null);
    final id = onAir().single.id;
    for (final (i, x) in [
      mesh.Waypoint(id: id, latitudeI: 1, longitudeI: 1, name: 'Wrong'),
      mesh.Waypoint(id: id, expire: 1),
    ].indexed) {
      final before = c.session!.packets;
      link.receiveWaypoint(x, id: 50 + i);
      await until(() => c.session!.packets > before);
    }
    expect(c.sentToTeam(w)!.name, 'Meeting');
    expect(c.teamMessages.single.isMine, isTrue);
    c.dispose();
  });

  test('another own device or team keeps its copy', () async {
    final c = await ready();
    final w = keep(c);
    await c.sendWaypoint(w, until: null);
    final ours = c.sentToTeam(w)!;
    TeamWaypoint copy({required String talk, required int from}) =>
        TeamWaypoint.ours(
          w,
          talk: talk,
          id: 5,
          from: from,
          time: DateTime.now(),
          until: null,
        );
    c.store.teamWaypoints.save(copy(talk: 'c:other', from: own));
    expect(await c.endWaypoint(ours), isTrue);
    expect(c.sentToTeam(w), isNull);
    expect(c.sentTo(w).single.talk, 'c:other');

    // The one of another device is not sent a second time.
    c.store.teamWaypoints.save(copy(talk: c.teamTalk!, from: 0x5555));
    c.markSeen(c.teamTalk!);
    expect(c.isFromOtherDevice(w), isTrue);
    expect(await c.sendWaypoint(w, until: null), isFalse);
    expect(await c.endWaypoint(c.sentToTeam(w)!), isFalse);
    expect(onAir(), hasLength(2));
    c.dispose();
  });

  test('another own device does not take ours away', () async {
    final c = await ready();
    final w = keep(c);
    // Sent earlier, while another device was connected.
    const other = 0x5555;
    final sent = TeamWaypoint.ours(
      w,
      talk: c.teamTalk!,
      id: 5,
      from: other,
      time: DateTime.now(),
      until: null,
    );
    c.store.teamWaypoints.save(sent);
    // This one heard it at that time.
    final before = c.session!.packets;
    link.receiveWaypoint(sent.message(), id: 60, from: other);
    await until(() => c.session!.packets > before);
    expect(c.sentToTeam(w)?.id, 5);
    expect(c.teamMessages, isEmpty);

    // Deleted since then: the packets of the phone are known.
    await c.sendWaypoint(keep(c, name: 'Second'), until: null);
    final packet = link.sent.last.packet.id;
    expect(c.store.teamWaypoints.isNew(from: own, packetId: packet), isFalse);
    c.dispose();
  });

  test('a deletion that nobody heard can be sent again', () async {
    var c = await ready();
    final w = keep(c);
    await c.sendWaypoint(w, until: null);
    link.result = mesh.Routing_Error.MAX_RETRANSMIT;
    await c.endWaypoint(c.sentToTeam(w)!);
    await until(() => c.unheardEnd.value != null);
    expect(c.teamWaypoints, isEmpty);
    c.forgetSent(w);
    // Also after the app was closed.
    final earlier = onAir();
    c.dispose();
    c = await ready();
    expect(c.teamWaypoints, isEmpty);
    expect(c.sentTo(w), isEmpty);
    // A failed second try does not bring it back.
    final left = c.unheardEnd.value!;
    link.failSends = true;
    expect(await c.endWaypoint(left), isFalse);
    link.failSends = false;
    expect(c.teamWaypoints, isEmpty);
    expect(c.store.teamWaypoints.isEnding(left), isTrue);
    link.result = mesh.Routing_Error.NONE;
    expect(await c.endWaypoint(left), isTrue);
    expect(earlier.map((x) => x.expire), [0x7fffffff, 1]);
    expect(onAir().single.expire, 1);
    final talk = c.teamTalk!;
    await until(() => c.store.teamWaypoints.ending(talk, own) == null);
    c.dispose();
  });

  testWidgets('the form never sends to another team', (t) async {
    await t.runAsync(() async {
      final c = await ready();
      c.rules.accept();
      final w = keep(c);
      await c.sendWaypoint(w, until: null);
      link.leave();
      await until(() => !c.isReady);
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: const Locale('en'),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pumpAndSettle();
      SimpleMap.last.onPin!(w.id);
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Edit'));
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      // Another app changes the team while this page is open.
      link.current = DeviceSettings([
        Channel(
          index: 0,
          role: Channel_Role.PRIMARY,
          settings: ChannelSettings(name: 'Other', psk: List.filled(32, 7)),
        ),
      ], link.current.lora);
      link.comeBack();
      await until(() => c.isReady && c.current!.channelName == 'Other');
      await t.pumpAndSettle();
      expect(find.text('Save and send to the team'), findsNothing);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(onAir(), hasLength(1));
      expect(find.text('Another of your teams'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      c.dispose();
    });
  });

  test('failed, and once more with the same number', () async {
    final c = await ready();
    final w = keep(c);
    link.result = mesh.Routing_Error.MAX_RETRANSMIT;
    await c.sendWaypoint(w, until: null);
    await until(() => c.teamMessages.single.delivery == Delivery.failed);
    link.result = mesh.Routing_Error.NONE;
    await c.sendAgain(c.teamMessages.single);
    await until(() => c.teamMessages.single.delivery == Delivery.passedOn);
    expect(onAir().map((x) => x.id).toSet(), hasLength(1));
    c.dispose();
  });

  test('not on the public channel, and not without a connection', () async {
    var c = await ready(public: true);
    expect(c.waypointProblem, WaypointProblem.public);
    expect(await c.sendWaypoint(keep(c), until: null), isFalse);
    expect(onAir(), isEmpty);
    c.dispose();
    folder.listSync().forEach((f) => f.deleteSync(recursive: true));
    c = await ready();
    final w = keep(c);
    await c.sendWaypoint(w, until: null);
    link.leave();
    await until(() => !c.isReady);
    expect(c.waypointProblem, WaypointProblem.notConnected);
    expect(await c.endWaypoint(c.sentToTeam(w)!), isFalse);
    expect(onAir(), hasLength(1));
    c.dispose();
  });

  test('what fits, and until when', () {
    String cut(String s) => TeamWaypoint.fitting(s, TeamWaypoint.maxName);
    expect(cut('集合場所は大きな杉の木の下です'), '集合場所は大きな杉');
    expect(cut(' Hut '), 'Hut');
    expect(utf8.encode(cut('👨‍👩‍👧' * 3)).length, lessThanOrEqualTo(29));
    final noon = DateTime(2027, 1, 30, 12), late = DateTime(2027, 1, 30, 23);
    expect(ShowUntil.today.from(noon), DateTime(2027, 1, 30, 23, 59));
    expect(ShowUntil.threeDays.from(noon), DateTime(2027, 2, 1, 23, 59));
    expect(ShowUntil.today.from(late), DateTime(2027, 1, 31, 23, 59));
    expect(ShowUntil.never.from(noon), isNull);
  });

  for (final (lang, size, scale) in [
    ('ja', const Size(320, 640), 1.5),
    ('en', const Size(320, 640), 1.5),
    ('ja', const Size(740, 360), 1.0),
    ('en', const Size(360, 640), 2.0),
  ]) {
    testWidgets('send, look and delete, $lang $size $scale', (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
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

      await t.runAsync(() async {
        final c = await ready();
        c.rules.accept();
        final w = keep(c, name: '集合場所は大きな杉の木の下です');
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pumpAndSettle();
        expect(SimpleMap.last.pins.single.team, isFalse);
        SimpleMap.last.onPin!(w.id);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.text(l.onlyMe), findsOneWidget);
        await tap(find.text(l.sendToTeam));
        // It says what the team gets, and nothing is sent yet.
        expect(find.text(l.sendsExact('Trial')), findsOneWidget);
        expect(find.textContaining('集合場所は大きな杉 / '), findsOneWidget);
        expect(onAir(), isEmpty);
        await tap(find.text(l.untilNone));
        await tap(find.text(l.send));
        expect(onAir().single.expire, 0x7fffffff);
        expect(SimpleMap.last.pins.single.team, isTrue);
        expect(find.text(l.theTeam('Trial')), findsOneWidget);
        expect(find.text(l.sendToTeam), findsNothing);

        // From the message back to the same one.
        await tap(find.text(l.tabMessages).last);
        await tap(find.text(l.showOnMap));
        expect(SimpleMap.last.selectedPin, w.id);

        await tap(find.text(l.deleteArea));
        await tap(find.text(l.deleteForTeam));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pumpAndSettle();
        expect(onAir().last.expire, 1);
        expect(c.waypoints.all(), isEmpty);
        expect(SimpleMap.last.pins, isEmpty);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });

    testWidgets('right when it is new, $lang $size $scale', (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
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

      await t.runAsync(() async {
        final c = await ready();
        c.rules.accept();
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pumpAndSettle();
        SimpleMap.last.onMoved(const MapCamera(Spot(35.45, 139.16), 14));
        SimpleMap.last.onHold!(const Spot(35.45, 139.16));
        await t.pumpAndSettle();
        await tap(find.text(l.useThisPlace));
        // Private at first.
        expect(find.text(l.saveWaypoint), findsOneWidget);
        await tap(
          find.descendant(
            of: find.byType(SegmentedButton<bool>),
            matching: find.text(l.tabTeam),
          ),
        );
        await tap(find.text(l.saveAndSend));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pumpAndSettle();
        final w = c.waypoints.all().single;
        expect(c.sentToTeam(w), isNotNull);
        expect(onAir(), hasLength(1));

        // Saving a change without sending it.
        await tap(find.text(l.edit));
        await tap(
          find.descendant(
            of: find.byType(SegmentedButton<bool>),
            matching: find.text(l.onlyMe),
          ),
        );
        await t.enterText(find.byType(TextField).first, 'Changed');
        await t.pumpAndSettle();
        await tap(find.text(l.saveWaypoint));
        expect(onAir(), hasLength(1));
        await t.ensureVisible(find.text(l.oldVersion));

        // Only here, also without a connection.
        link.leave();
        await until(() => !c.isReady);
        await t.pumpAndSettle();
        await t.ensureVisible(find.text(l.sendWhenConnected));
        await tap(find.text(l.deleteArea));
        expect(find.text(l.deleteTeamHow), findsOneWidget);
        await tap(find.text(l.deleteOnlyMine));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pumpAndSettle();
        expect(c.waypoints.all(), isEmpty);
        expect(c.teamWaypoints, isEmpty);
        await t.pumpWidget(const SizedBox());
        c.dispose();
      });
    });
  }

  test('the demo answers, and nothing of it is kept', () async {
    final c = AppController(
      folder,
      makeLink: (_) => link = SimulatedLink.demo(
        delay: const Duration(milliseconds: 1),
        answerAfter: const Duration(milliseconds: 2),
      ),
    );
    await c.begin();
    await c.startDemo();
    await until(() => c.isReady);
    final w = keep(c);
    await c.sendWaypoint(w, until: null);
    await until(() => c.teamMessages.length == 2);
    expect(c.teamMessages.last.text, 'OK (Meeting)');
    await c.endDemo();
    expect(c.sentTo(w), isEmpty);
    expect(c.store.teamWaypoints.sent(), isEmpty);
    c.dispose();
  });
}
