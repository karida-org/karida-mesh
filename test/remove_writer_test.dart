import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/message.dart';
import 'package:karida_mesh/data/messenger.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/proto/meshtastic/admin.pb.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/mesh_link.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';

import 'team_test.dart' show device, team;

/// Teams are removed without a restart of the device.
void main() {
  late SimulatedLink link;
  late AppLog log;
  late RadioSession s;
  late SettingsWriter w;
  final names = ['Main', 'A', 'B', 'C'];
  final start = device([
    for (final (i, n) in names.indexed) team(n, key: i + 1),
  ]);

  Future<void> ready() async {
    for (var i = 0; i < 1000 && s.state != RadioState.ready; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(s.state, RadioState.ready);
  }

  Future<void> restart() async {
    link.restart();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await ready();
  }

  setUp(() async {
    link = SimulatedLink(delay: const Duration(milliseconds: 1));
    link.saved = link.current = start;
    log = AppLog(null);
    s = RadioSession(
      link,
      log,
      emptyPause: const Duration(milliseconds: 5),
      firstRetry: const Duration(milliseconds: 20),
      lossReport: const Duration(milliseconds: 20),
    )..start();
    w = SettingsWriter(
      s,
      restartTime: const Duration(seconds: 2),
      quietTime: const Duration(milliseconds: 100),
      answerTime: const Duration(milliseconds: 200),
    );
    await ready();
  });
  tearDown(() => s.dispose());

  List<AdminMessage> admin() => [
    for (final m in link.sent)
      if (m.hasPacket() && m.packet.decoded.portnum == PortNum.ADMIN_APP)
        AdminMessage.fromBuffer(m.packet.decoded.payload),
  ];
  List<int> written() => [
    for (final m in admin())
      if (m.hasSetChannel()) m.setChannel.index,
  ];
  DeviceSettings without(String name) => JoinPlan.remove(
    s.snapshot!.settings,
    team(name, key: names.indexOf(name) + 1),
  ).after;
  Future<WriteResult> remove(String name) =>
      w.write(without(name), remove: true);
  List<String> on(DeviceSettings d) => [for (final c in d.inUse) c.name];

  void noRestart() {
    expect(link.starts, 0);
    expect(
      admin().any((m) => m.hasBeginEditSettings() || m.hasCommitEditSettings()),
      isFalse,
    );
    expect(s.unsaved || s.editing || s.changing, isFalse);
  }

  test('the last team: one change, saved, no restart', () async {
    expect(await remove('C'), WriteResult.done);
    expect(written(), [3]);
    expect(on(s.snapshot!.settings), ['Main', 'A', 'B']);
    expect(on(link.saved), ['Main', 'A', 'B']);
    noRestart();
    await restart();
    expect(on(s.snapshot!.settings), ['Main', 'A', 'B'], reason: 'still gone');
  });

  test('a team in the middle: the others move up one by one', () async {
    expect(await remove('A'), WriteResult.done);
    expect(written(), [1, 2, 3], reason: 'never the main channel');
    expect(on(link.saved), ['Main', 'B', 'C']);
    noRestart();
    // The next one waits until the device has answered for the one before.
    expect(
      [for (final m in admin()) m.hasSetChannel() ? 'set' : 'ask'],
      [
        for (var i = 0; i < 3; i++) ...['set', 'ask'],
        for (var i = 0; i < DeviceSettings.places; i++) 'ask', // To compare.
      ],
    );
  });

  test('the connection stays, because a new one can be silent', () async {
    link.silentAfterClose = const Duration(milliseconds: 600);
    for (final name in ['A', 'C']) {
      expect(await remove(name), WriteResult.done);
    }
    expect(link.opens, 1);
    expect(on(s.snapshot!.settings), ['Main', 'B']);
    expect(s.snapshot!.channels.keys, [0, 1]);
    expect(s.snapshot!.channels[1]!.name, 'B');

    // This is what would happen with a new connection.
    final time = Stopwatch()..start();
    await s.readAgain();
    await ready();
    expect(time.elapsedMilliseconds, greaterThanOrEqualTo(600));
    expect(on(s.snapshot!.settings), ['Main', 'B']);
  });

  test(
    'no answer, and the new connection is silent: it takes longer',
    () async {
      link
        ..hidesChannels = true
        ..silentAfterClose = const Duration(milliseconds: 300);
      expect(await remove('C'), WriteResult.done);
      expect(on(s.snapshot!.settings), ['Main', 'A', 'B']);
    },
  );

  test('connection lost while comparing: reads with the next one', () async {
    link.loseAfterAnswers = 3;
    expect(await remove('C'), WriteResult.done);
    expect(written(), [3]);
    expect(link.opens, 2);
    expect(on(s.snapshot!.settings), ['Main', 'A', 'B']);
    noRestart();
  });

  for (final n in [0, 1, 2]) {
    test('connection lost after $n of 3 changes', () async {
      final target = without('A');
      link.loseAfterChanges = n;
      expect(
        await w.write(target, remove: true),
        n == 0 ? WriteResult.unchanged : WriteResult.different,
      );
      expect(written(), hasLength(n + 1));
      expect(on(link.saved), containsAll(['Main', 'B', 'C']));
      expect(on(s.snapshot!.settings), on(link.saved));
      noRestart();
      // Trying again does the rest.
      expect(await w.write(target, remove: true), WriteResult.done);
      expect(on(link.saved), ['Main', 'B', 'C']);
      noRestart();
    });
  }

  test('undo after a loss in the middle', () async {
    link.loseAfterChanges = 1;
    expect(await remove('A'), WriteResult.different);
    expect(await w.write(start), WriteResult.done);
    expect(link.saved.sameAs(start), isTrue);
    expect(link.starts, 1);
  });

  test('without an answer nothing more is sent, and we read', () async {
    link.hidesChannels = true;
    expect(await remove('A'), WriteResult.different);
    expect(written(), [1]);
    expect(on(s.snapshot!.settings), ['Main', 'B', 'B', 'C']);
  });

  test('a device that stays away: we do not claim anything', () async {
    link.loseAfterChanges = 1;
    final f = remove('A');
    link.inRange = false;
    expect(await f, WriteResult.noAnswer);
  });

  test('not saved: the team is back and can be removed again', () async {
    // Another app left its change open, and nobody can see that.
    link.leaveOpen();
    expect(await remove('C'), WriteResult.done);
    expect(on(link.saved), names);
    await restart();
    expect(on(s.snapshot!.settings), names);
    expect(await remove('C'), WriteResult.done);
    expect(on(link.saved), ['Main', 'A', 'B']);
  });

  test('after an own change was cut off, removing restarts', () async {
    link.loseAfterChanges = 1; // Right after "begin".
    final join = JoinPlan(start, TeamLink([team('New', key: 7)])).after;
    expect(await w.write(join), WriteResult.unchanged);
    expect(s.unsaved, isFalse);
    expect(s.editing, isTrue);
    expect(SettingsWriter.needsRestart(s, without('C')), isTrue);
    expect(await remove('C'), WriteResult.done);
    expect(on(link.saved), ['Main', 'A', 'B']);
    expect(link.starts, 1);
    expect(s.editing, isFalse);
    // Now it works without again.
    expect(await remove('B'), WriteResult.done);
    expect(link.starts, 1);
  });

  test('a main channel without a key: with a restart', () async {
    final open = [for (final c in start.channels) c.deepCopy()];
    open[0].settings.psk = [0];
    link.saved = link.current = DeviceSettings(open, start.lora);
    // As the device reports it.
    link.current.channels[0].settings.psk = [];
    await s.readAgain();
    await ready();
    expect(SettingsWriter.needsRestart(s, without('C')), isTrue);
    expect(await remove('C'), WriteResult.done);
    expect(on(link.saved), ['Main', 'A', 'B']);
    expect(link.starts, 1);
  });

  test('the team in use is heard during a removal', () async {
    final store = MeshStore.inMemory();
    final m = Messenger(s, store, () {});
    link.hidesChannels = true; // Time for messages.
    final done = remove('A');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(s.changing, isTrue);
    link
      ..receiveText(text: 'main', id: 1)
      ..receiveText(text: 'other', id: 2, channel: 1);
    await done;
    final id = DeviceSettings.idOf(start.main!.settings);
    expect(store.messages(Talk.channel(id)).map((x) => x.text), ['main']);
    for (final c in start.inUse.skip(1)) {
      expect(store.messages(Talk.channel(DeviceSettings.idOf(c))), isEmpty);
    }
    m.dispose();
    store.close();
  });

  test('an old message after a loss is not for the wrong team', () async {
    final store = MeshStore.inMemory();
    final m = Messenger(s, store, () {});
    link.loseAfterChanges = 1; // B is where A was.
    // They reached the device before, and the phone has not read them.
    final lost = link.events.firstWhere((e) => e is LinkDown).then((_) {
      link
        ..receiveText(text: 'for A', id: 1, channel: 1)
        ..receiveText(text: 'main', id: 2);
    });
    expect(await remove('A'), WriteResult.different);
    await lost;
    List<String> of(ChannelSettings c) => [
      for (final x in store.messages(Talk.channel(DeviceSettings.idOf(c))))
        x.text,
    ];
    expect(of(start.main!.settings), ['main']);
    for (final c in start.inUse.skip(1)) {
      expect(of(c), isEmpty);
    }
    // Now the places are known again.
    link.receiveText(text: 'for B', id: 3, channel: 1);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(of(start.inUse[2]), ['for B']);
    m.dispose();
    store.close();
  });

  test('anything more than fewer teams needs the restart', () {
    bool needs(DeviceSettings d) => SettingsWriter.needsRestart(s, d);
    DeviceSettings join(ChannelSettings c) =>
        JoinPlan(start, TeamLink([c])).after;
    expect(needs(without('A')), isFalse);
    expect(needs(join(team('A', key: 2))), isTrue, reason: 'switch');
    expect(needs(join(team('New', key: 7))), isTrue, reason: 'join');
    final other = start.lora.deepCopy()..hopLimit = 5;
    expect(needs(DeviceSettings(without('A').channels, other)), isTrue);
  });

  test('no key and no name in the log', () async {
    await remove('A');
    final all = log.entries.map((e) => '${e.event} ${e.data}').join('\n');
    expect(all, contains('team_removed'));
    for (final c in start.inUse) {
      for (final key in [
        c.psk.join(', '),
        base64.encode(c.psk),
        [for (final b in c.psk) b.toRadixString(16).padLeft(2, '0')].join(),
      ]) {
        expect(all, isNot(contains(key)));
      }
    }
    expect(all, isNot(contains('Main')));
  });
}
