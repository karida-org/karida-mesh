import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/data/messenger.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late SimulatedLink link;
  late AppLog log;
  late RadioSession s;
  late MeshStore store;
  late Messenger m;

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  setUp(() async {
    link = SimulatedLink(delay: const Duration(milliseconds: 1));
    log = AppLog(null);
    s = RadioSession(
      link,
      log,
      emptyPause: const Duration(milliseconds: 2),
      firstRetry: const Duration(milliseconds: 10),
      lossReport: const Duration(milliseconds: 10),
    );
    store = MeshStore.inMemory();
    m = Messenger(s, store, () {});
    s.start();
    await until(() => s.state == RadioState.ready);
  });
  tearDown(() {
    m.dispose();
    s.dispose();
    store.close();
  });

  String team() => Talk.channel(s.snapshot!.main!.id);
  String hana() => Talk.person(SimulatedLink.own, SimulatedLink.hana);
  Delivery? last(String talk) => store.messages(talk).last.delivery;
  MeshPacket packet() => link.sent.lastWhere((x) => x.hasPacket()).packet;

  test('to the team: sent, then passed on, never "received"', () async {
    link.silent = true;
    await m.sendToTeam('了解');
    expect(last(team()), Delivery.sent);
    expect(
      (packet().to, packet().wantAck, packet().hopLimit),
      (0xffffffff, true, 3),
    );
    link.report(packet().id, from: SimulatedLink.own);
    await until(() => last(team()) == Delivery.passedOn);
  });

  test('to one person: only their own device can confirm it', () async {
    link.silent = true;
    await m.sendToPerson(s.snapshot!.nodes[SimulatedLink.hana]!, 'Hi');
    link.report(packet().id, from: SimulatedLink.own);
    await until(() => s.packets == 1);
    expect(last(hana()), Delivery.sent);
    link.report(packet().id, from: SimulatedLink.hana);
    await until(() => last(hana()) == Delivery.received);
  });

  test('a packet without a time does not bring back an old one', () async {
    final now = DateTime.now();
    final hana = s.snapshot!.nodes[SimulatedLink.hana]!;
    store.savePeer(SimulatedLink.own, hana.with_(lastHeard: now));
    s.snapshot!.nodes[SimulatedLink.hana] = hana.with_(
      lastHeard: now.subtract(const Duration(days: 192)),
    );
    link.receive(
      FromRadio(
        packet: MeshPacket(from: SimulatedLink.hana, to: SimulatedLink.own),
      ),
    );
    await until(() => s.packets == 1);
    final kept = store.peers(SimulatedLink.own)[SimulatedLink.hana]!;
    expect(kept.lastHeard!.difference(now).inSeconds, 0);
  });

  test('nobody heard, and a late confirmation corrects it', () async {
    link
      ..silent = true
      ..result = Routing_Error.MAX_RETRANSMIT;
    await m.sendToTeam('Hello');
    link.report(packet().id, from: SimulatedLink.own);
    await until(() => last(team()) == Delivery.failed);
    link.result = Routing_Error.NONE;
    link.report(packet().id, from: SimulatedLink.own);
    await until(() => last(team()) == Delivery.passedOn);
    link.result = Routing_Error.TIMEOUT;
    link.report(packet().id, from: SimulatedLink.own);
    await until(() => s.packets == 3);
    expect(last(team()), Delivery.passedOn);
  });

  test('without a connection a message is shown as failed', () async {
    link.leave();
    await until(() => s.state == RadioState.waiting);
    await m.sendToTeam('Hello');
    expect(last(team()), Delivery.failed);
  });

  test('without a key nothing goes to one person', () {
    final tanaka = s.snapshot!.nodes[0x77aa]!;
    expect(() => m.sendToPerson(tanaka, 'Hi'), throwsStateError);
    expect(link.sent.where((x) => x.hasPacket()), isEmpty);
  });

  test('too long texts are refused before sending', () async {
    await expectLater(m.sendToTeam('あ' * 67), throwsArgumentError);
    await m.sendToTeam('あ' * 66);
    expect(last(team()), isNotNull);
  });

  test('received messages: right conversation, only once', () async {
    link
      ..receiveText(text: 'to all', id: 5)
      ..receiveText(text: 'to all', id: 5)
      ..receiveText(text: 'only you', id: 6, to: SimulatedLink.own)
      ..receiveText(text: 'to somebody else', id: 7, to: 0x1234)
      ..receiveText(text: 'unknown channel', id: 8, channel: 6);
    await until(() => s.packets == 5);
    expect(store.messages(team()).map((x) => x.text), ['to all']);
    expect(store.messages(hana()).map((x) => x.text), ['only you']);
  });

  test('messages that waited in the device while we were away', () async {
    link.leave();
    await until(() => s.state == RadioState.waiting);
    link.receiveText(text: 'waited', id: 9);
    link.comeBack();
    await until(() => store.messages(team()).isNotEmpty);
  });

  test('texts are never written to the log', () async {
    link.receiveText(text: 'private words', id: 10);
    await m.sendToTeam('my own words');
    await until(() => s.packets >= 1);
    expect(log.entries.map((e) => e.toLine()).join(), isNot(contains('words')));
  });

  test('upgrade: old messages are seen, forgotten people keep a name', () {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/mesh.db';
    Message text(int id) => Message(
      id: 0,
      packetId: id,
      talk: 'p:1:2',
      from: 2,
      text: 'x',
      time: DateTime(2026),
    );
    MeshStore(path)
      ..addMessage(text(1))
      ..savePeers(1, const [Peer(2, name: 'Hana', hasKey: true), Peer(3)])
      ..close();
    // As the first version left it.
    sqlite3.open(path)
      ..execute('DROP TABLE seen')
      ..execute('DROP TABLE waypoints')
      ..execute('DROP TABLE blocked')
      ..execute('DROP TABLE rules')
      ..execute('DROP TABLE team_waypoints')
      ..execute('DROP TABLE waypoint_packets')
      ..execute('DROP TABLE sync_items')
      ..execute('DROP TABLE sync_state')
      ..execute('DROP TABLE backup_choice')
      ..execute('DROP TABLE plans')
      ..execute('DROP TABLE plan_state')
      ..execute('DROP TABLE plan_points')
      ..execute('DROP TABLE tracks')
      ..execute('DROP TABLE track_points')
      ..execute('ALTER TABLE messages DROP COLUMN waypoint')
      ..execute('ALTER TABLE peers DROP COLUMN lat')
      ..execute('ALTER TABLE peers DROP COLUMN lon')
      ..execute('ALTER TABLE peers DROP COLUMN place_time')
      ..execute('ALTER TABLE peers DROP COLUMN place_precision')
      ..userVersion = 1
      ..close();

    var db = MeshStore(path);
    expect(db.unseenCounts(), isEmpty);
    db
      ..addMessage(text(2))
      ..savePeers(1, const [])
      ..close();
    db = MeshStore(path);
    expect(db.unseenCounts(), {'p:1:2': 1});
    expect(db.peers(1).keys, [2]);
    expect((db.peers(1)[2]!.name, db.peers(1)[2]!.hasKey), ('Hana', false));
    expect(db.partners(1), {2});
    db.close();
  });
}
