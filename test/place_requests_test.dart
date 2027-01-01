import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/config.pb.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/place.dart';
import 'package:karida_mesh/radio/place_requests.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/radio/simulated_link.dart';

void main() {
  late Directory folder;
  late SimulatedLink link;
  late RadioSession session;
  late PlaceRequests r;
  const dog = SimulatedLink.hana, bag = SimulatedLink.tanaka;
  const ms = Duration(milliseconds: 1);

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(ms * 2);
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  List<MeshPacket> sent() => [
    for (final m in link.sent)
      if (m.hasPacket() && m.packet.decoded.portnum == PortNum.POSITION_APP)
        m.packet,
  ];

  void make({
    Duration patience = const Duration(milliseconds: 120),
    Duration rest = const Duration(milliseconds: 200),
    Duration space = const Duration(milliseconds: 1),
  }) =>
      r = PlaceRequests(patience: patience, rest: rest, space: space)
        ..use(session);

  setUp(() async {
    folder = Directory.systemTemp.createTempSync();
    link = SimulatedLink(delay: ms)..placeRest = Duration.zero;
    session = RadioSession(link, AppLog(File('${folder.path}/log.jsonl')))
      ..start();
    await until(() => session.state == RadioState.ready);
  });
  tearDown(() {
    r.dispose();
    session.dispose();
    folder.deleteSync(recursive: true);
  });

  test('asks once, and takes the answer', () async {
    make();
    expect(sent(), isEmpty);
    r.ask(dog);
    await until(() => r.of(dog)!.over);
    final a = r.of(dog)!;
    expect(a.result, AskResult.answered);
    expect(a.place!.lat, closeTo(35.4587, 0.0001));
    expect(a.viaInternet, isFalse);
    final p = sent().single;
    expect((p.to, p.wantAck, p.decoded.wantResponse), (dog, true, true));
    // Nothing more goes out after that.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(sent(), hasLength(1));
    final log = File('${folder.path}/log.jsonl').readAsStringSync();
    expect(log, contains('POSITION_APP'));
    expect(log, isNot(contains('35.4')));
  });

  test('tells when the answer came over the internet', () async {
    link.overInternet = true;
    make();
    r.ask(dog);
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.viaInternet, isTrue);
  });

  test('asks 3 times, then it is over. Another round is possible', () async {
    link.placeAnswer = PlaceAnswer.silent;
    make();
    r.ask(dog);
    await until(() => r.of(dog)!.over);
    final a = r.of(dog)!;
    expect(a.result, AskResult.nothing);
    expect(a.asks, hasLength(3));
    expect(sent().map((p) => p.id).toSet(), hasLength(3));
    for (var i = 1; i < 3; i++) {
      expect(a.asks[i].difference(a.asks[i - 1]), greaterThanOrEqualTo(r.rest));
    }
    link.placeAnswer = PlaceAnswer.place;
    r.ask(dog);
    // Not before it may answer again.
    expect(sent(), hasLength(3));
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.result, AskResult.answered);
  });

  test('tells a device that was reached from one that was not', () async {
    link.placeAnswer = PlaceAnswer.rests;
    make();
    r.ask(dog);
    await until(() => r.of(dog)!.result == AskResult.resting);
    expect(r.of(dog)!.waits, isTrue); // The answer can come after that.
    link.placeAnswer = PlaceAnswer.unknown;
    await until(() => r.of(dog)!.result == AskResult.noPlace);
    link.placeAnswer = PlaceAnswer.place;
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.result, AskResult.answered);
  });

  test('a confirmation of the own device says nothing', () async {
    link.placeAnswer = PlaceAnswer.silent;
    make();
    r.ask(dog);
    await until(() => sent().isNotEmpty);
    link
      ..report(sent().single.id, from: SimulatedLink.own)
      ..report(
        sent().single.id,
        from: SimulatedLink.own,
        error: Routing_Error.MAX_RETRANSMIT,
      );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(r.of(dog)!.result, AskResult.nothing);
    link.report(
      sent().single.id,
      from: SimulatedLink.own,
      error: Routing_Error.DUTY_CYCLE_LIMIT,
    );
    await until(() => r.of(dog)!.result == AskResult.notSent);
  });

  test('takes a position it sends by itself, but no old one', () async {
    link.placeAnswer = PlaceAnswer.silent;
    make(patience: const Duration(seconds: 3));
    r.ask(dog);
    await until(() => sent().isNotEmpty);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    link
      ..receivePlace(35.1, 139.1, from: dog, time: now - 600)
      ..receivePlace(35.2, 139.2, from: bag, time: now + 2);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(r.of(dog)!.over, isFalse);
    link.receivePlace(35.3, 139.3, from: dog, time: now + 2);
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.place!.lat, closeTo(35.3, 0.0001));
  });

  test('after the end only a late answer counts', () async {
    link.placeAnswer = PlaceAnswer.silent;
    make(
      patience: const Duration(milliseconds: 20),
      rest: const Duration(milliseconds: 30),
    );
    r.ask(dog);
    await until(() => r.of(dog)!.over);
    final soon = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 2;
    link.receivePlace(35.3, 139.3, from: dog, time: soon);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(r.of(dog)!.result, AskResult.nothing);
    link.receivePlace(
      35.4,
      139.4,
      from: dog,
      time: soon,
      answers: sent()[1].id,
    );
    await until(() => r.of(dog)!.result == AskResult.answered);
  });

  test('remembers that an earlier request arrived', () async {
    link.placeAnswer = PlaceAnswer.rests;
    make();
    r.ask(dog);
    await until(() => r.of(dog)!.result == AskResult.resting);
    link.placeAnswer = PlaceAnswer.silent;
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.asks, hasLength(3));
    expect(r.of(dog)!.result, AskResult.resting);
  });

  test('does not call a time of sending a time of the satellites', () {
    make();
    Position own({required bool seen}) {
      final data = RadioSnapshot()
        ..nodeNum = 1
        ..takeChannels([
          Channel(
            index: 0,
            role: Channel_Role.PRIMARY,
            settings: ChannelSettings(
              psk: [1],
              moduleSettings: ModuleSettings(positionPrecision: 32),
            ),
          ),
        ]);
      data.nodes[1] = Peer(
        1,
        place: Place(35, 139, time: DateTime(2027), isSeen: seen),
      );
      return PlaceRequests.ownPlace(data, 0);
    }

    expect(own(seen: true).hasTimestamp(), isTrue);
    expect(own(seen: true).hasTime(), isFalse);
    expect(own(seen: false).hasTimestamp(), isFalse);
    expect(own(seen: false).hasTime(), isTrue);
    expect(own(seen: false).hasLocationSource(), isFalse);
  });

  test('uses the number the device keeps, also after a change of teams', () {
    make();
    Channel team(int index, int key) => Channel(
      index: index,
      role: index == 0 ? Channel_Role.PRIMARY : Channel_Role.SECONDARY,
      settings: ChannelSettings(name: 'T$key', psk: List.filled(32, key)),
    );
    final data = RadioSnapshot()
      ..takeChannels([team(0, 1), team(1, 2), team(2, 3)]);
    data.channelOf[7] = 1;
    data.takeChannels([team(0, 1), team(1, 3)]);
    expect(data.channelOf, {7: 1});
  });

  test('waits again after an answer without a position', () async {
    link.placeAnswer = PlaceAnswer.unknown;
    make();
    // Written down at each change, so a slow computer does not miss one.
    final waits = <(int, AskResult), bool>{};
    r.addListener(() {
      final a = r.of(dog)!;
      waits.putIfAbsent((a.asks.length, a.result), () => a.waits);
      if (a.result == AskResult.noPlace) link.placeAnswer = PlaceAnswer.silent;
    });
    r.ask(dog);
    await until(() => r.of(dog)!.over);
    expect(waits[(1, AskResult.nothing)], isTrue);
    expect(waits[(1, AskResult.noPlace)], isFalse);
    expect(waits[(2, AskResult.noPlace)], isTrue);
    expect(r.of(dog)!.result, AskResult.noPlace);
  });

  test('never asks the own device', () {
    make();
    r.ask(SimulatedLink.own);
    expect(r.of(SimulatedLink.own), isNull);
  });

  test('does not ask any more after a long time without connection', () async {
    r = PlaceRequests(forget: const Duration(milliseconds: 80))..use(session);
    link.leave();
    await until(() => session.state != RadioState.ready);
    r.ask(dog);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    link.comeBack();
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.result, AskResult.notSent);
    expect(sent(), isEmpty);
  });

  test('leaves time between two devices', () async {
    make(space: const Duration(milliseconds: 150));
    r
      ..ask(dog)
      ..ask(bag);
    await until(() => r.of(dog)!.over && r.of(bag)!.over);
    expect(
      r.of(bag)!.asks.single.difference(r.of(dog)!.asks.single),
      greaterThanOrEqualTo(const Duration(milliseconds: 150)),
    );
  });

  test('waits for the connection, and "stop" ends it', () async {
    make();
    link.leave();
    await until(() => session.state != RadioState.ready);
    r.ask(dog);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(sent(), isEmpty);
    expect(r.of(dog)!.over, isFalse);
    link.comeBack();
    await until(() => r.of(dog)!.over);
    expect(r.of(dog)!.result, AskResult.answered);

    link.placeAnswer = PlaceAnswer.silent;
    r.ask(dog);
    await until(() => sent().length == 2);
    r.stop(dog);
    expect(r.of(dog), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(sent(), hasLength(2));
    // It may have answered. So the next round still waits.
    r.ask(dog);
    r.use(null);
    expect(r.of(dog), isNull);
  });

  group('the own position in the request', () {
    setUp(make);
    RadioSnapshot data(List<int?> precisions, {bool place = true}) {
      final s = RadioSnapshot()
        ..add(FromRadio(myInfo: MyNodeInfo(myNodeNum: 1)))
        ..add(
          FromRadio(
            nodeInfo: NodeInfo(
              num: 1,
              position: place
                  ? Position(
                      latitudeI: 354581231,
                      longitudeI: 1391612343,
                      time: 1780000000,
                    )
                  : null,
            ),
          ),
        );
      for (final (i, bits) in precisions.indexed) {
        s.add(
          FromRadio(
            channel: Channel(
              index: i,
              role: i == 0 ? Channel_Role.PRIMARY : Channel_Role.SECONDARY,
              settings: ChannelSettings(
                name: 'Team $i',
                psk: List.filled(32, i + 7),
                moduleSettings: bits == null
                    ? null
                    : ModuleSettings(positionPrecision: bits),
              ),
            ),
          ),
        );
      }
      return s..add(FromRadio(config: Config(lora: Config_LoRaConfig())));
    }

    test('is what the team gets anyway', () {
      final p = PlaceRequests.ownPlace(data([32, 0]), 0);
      expect((p.latitudeI, p.longitudeI), (354581231, 1391612343));
      // Only the time of sending is known. Others do not set their clock to
      // it, because there is no location source.
      expect((p.time, p.hasTimestamp()), (1780000000, false));
      expect(p.hasLocationSource(), isFalse);
    });

    test('is as rough as in the channel that is used', () {
      final p = PlaceRequests.ownPlace(data([32, 15]), 1);
      expect(p.precisionBits, 15);
      expect(p.latitudeI, (354581231 >> 17 << 17) + (1 << 16));
    });

    test('is not there if the team does not get it, or nobody knows it', () {
      for (final d in [
        data([0, 32]),
        data([null]),
        data([32], place: false),
      ]) {
        final p = PlaceRequests.ownPlace(d, 0);
        expect(p.hasLatitudeI() || p.hasLongitudeI(), isFalse);
      }
    });
  });
}
