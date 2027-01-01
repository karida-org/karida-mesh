import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/proto/meshtastic/admin.pb.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/portnums.pbenum.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/settings_writer.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';

import 'team_test.dart' show radio, team;

/// A phone with no time for anything during one read after a restart.
class _BusyLink extends SimulatedLink {
  _BusyLink() : super(delay: const Duration(milliseconds: 1));

  /// Which read it is, counted down.
  int busyAt = 0;

  @override
  Future<Uint8List> read() {
    final answer = super.read();
    if (starts > 0 && busyAt > 0 && --busyAt == 0) {
      sleep(const Duration(milliseconds: 150));
    }
    return answer;
  }
}

void main() {
  late _BusyLink link;
  late AppLog log;
  late RadioSession s;
  late SettingsWriter w;

  setUp(() async {
    link = _BusyLink();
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
      answerTime: const Duration(milliseconds: 500),
    );
    for (var i = 0; i < 1000 && s.state != RadioState.ready; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(s.state, RadioState.ready);
  });
  tearDown(() => s.dispose());

  List<AdminMessage> admin() => [
    for (final m in link.sent)
      if (m.hasPacket() && m.packet.decoded.portnum == PortNum.ADMIN_APP)
        AdminMessage.fromBuffer(m.packet.decoded.payload),
  ];
  DeviceSettings plan({bool replace = false}) => JoinPlan(
    s.snapshot!.settings,
    TeamLink([team('New', key: 7)], lora: radio(slot: 3), replace: replace),
  ).after;

  test('writes as one change, waits for the restart and compares', () async {
    final target = plan();
    expect(await w.write(target), WriteResult.done);
    expect(link.saved.sameAs(target), isTrue);
    expect(s.snapshot!.main!.name, 'New');
    expect(s.snapshot!.slot, 3);
    expect(link.saved.lora.txPower, 13);
    final sent = admin();
    expect(sent.first.hasBeginEditSettings(), isTrue);
    expect(sent.last.hasCommitEditSettings(), isTrue);
    expect(sent, hasLength(5), reason: 'only the two channels that changed');
    expect(s.unsaved || s.changing, isFalse);
    expect(
      link.sent.where((m) => m.hasPacket()).every((m) => m.packet.to == 0x3f2a),
      isTrue,
      reason: 'never over the radio to somebody else',
    );
  });

  test('back to the old settings', () async {
    final before = s.snapshot!.settings;
    await w.write(plan(replace: true));
    expect(await w.write(before), WriteResult.done);
    expect(link.saved.sameAs(before), isTrue);
    expect(link.saved.main!.settings.psk, SimulatedLink.secretKey);
  });

  test('the same again sends nothing', () async {
    expect(await w.write(s.snapshot!.settings), WriteResult.done);
    expect(admin(), isEmpty);
  });

  for (final n in [0, 1, 2, 3]) {
    test('connection lost after $n messages: nothing changed', () async {
      final before = s.snapshot!.settings;
      link.loseAfterChanges = n;
      final result = await w.write(plan());
      expect(link.saved.sameAs(before), isTrue);
      expect(result, isNot(WriteResult.done));
    });
  }

  test('a busy phone: the answer and the quiet time at once', () async {
    final opens = link.opens;
    // Everything stands still during the last read after the restart. Then
    // both timers are due together.
    link.busyAt = s.snapshot!.messages + 1;
    expect(await w.write(plan()), WriteResult.done);
    expect(link.busyAt, 0, reason: 'it was busy');
    expect(link.starts, 1);
    expect(link.opens, opens + 1, reason: 'only after the restart');
  });

  test('values that were never saved are not taken for done', () async {
    link.ignoreCommits = 1;
    final target = plan();
    expect(await w.write(target), WriteResult.done);
    expect(link.saved.sameAs(target), isTrue, reason: 'saved the second time');
  });

  test('not saved at all: not sure, and trying again saves it', () async {
    link.ignoreCommits = 2;
    final target = plan();
    expect(await w.write(target), WriteResult.noAnswer);
    expect(link.saved.sameAs(target), isFalse);
    expect(s.snapshot!.settings.sameAs(target), isTrue, reason: 'the trap');
    expect(s.unsaved, isTrue);
    expect(await w.write(target), WriteResult.done);
    expect(link.saved.sameAs(target), isTrue);
    expect(s.unsaved, isFalse);
  });

  test('a device that does not restart: not sure', () async {
    link.restarts = false;
    expect(await w.write(plan()), WriteResult.noAnswer);
  });

  test('out of range and back after a lost commit is not "done"', () async {
    link.ignoreCommits = 2;
    final f = w.write(plan());
    for (var i = 0; i < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      link.leave();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      link.comeBack();
    }
    expect(await f, WriteResult.noAnswer);
    expect(link.saved.main!.settings.name, 'Trial');
    expect(s.unsaved, isTrue);
  });

  test('the quiet timer does not cut off the last question', () async {
    link.uptimeDelay = const Duration(milliseconds: 250);
    expect(await w.write(plan()), WriteResult.done);
    expect(admin().where((m) => m.hasCommitEditSettings()), hasLength(1));
  });

  test('a late restart cuts off the last question: still done', () async {
    link.restarts = false; // The app reads before the restart.
    link.uptimeDelay = const Duration(seconds: 5);
    final f = w.write(plan());
    bool asked() => link.sent.any(
      (m) => m.hasPacket() && m.packet.decoded.portnum == PortNum.TELEMETRY_APP,
    );
    while (!asked()) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    link
      ..restarts = true
      ..uptimeDelay = Duration.zero
      ..restart();
    expect(await f, WriteResult.done);
    expect(s.unsaved || s.editing, isFalse);
  });

  test('the connection ends before the answer to the commit', () async {
    link.commitCutsAnswer = true;
    expect(await w.write(plan()), WriteResult.done);
    expect(link.saved.main!.settings.name, 'New');
  });

  test(
    'a failed undo of an unsure change does not claim old settings',
    () async {
      final before = s.snapshot!.settings;
      link.ignoreCommits = 2;
      expect(await w.write(plan()), WriteResult.noAnswer);
      link.loseAfterChanges = 0;
      expect(await w.write(before), WriteResult.noAnswer);
    },
  );

  test('a channel without its own key is written with it', () async {
    link.saved = link.current = DeviceSettings([
      Channel(index: 0, role: Channel_Role.PRIMARY, settings: team('A')),
      Channel(
        index: 1,
        role: Channel_Role.SECONDARY,
        settings: ChannelSettings(name: 'B'),
      ),
    ], radio());
    // As the device reports it: without the key.
    link.current.channels[1].settings.psk = [];
    await s.readAgain();
    for (var i = 0; i < 500 && s.state != RadioState.ready; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(s.snapshot!.settings.borrowed, {1});
    final target = JoinPlan(
      s.snapshot!.settings,
      TeamLink([
        team('N', key: 7),
        ChannelSettings(name: 'B', psk: team('A').psk),
      ]),
    ).after;
    expect(await w.write(target), WriteResult.done);
    expect(
      link.saved.channels
          .firstWhere((c) => c.settings.name == 'B')
          .settings
          .psk,
      team('A').psk,
    );
  });

  test('a device that stays away: we do not claim anything', () async {
    link.restarts = false;
    final f = w.write(plan());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    link.leave();
    expect(await f, WriteResult.noAnswer);
  });

  test('no key in the log', () async {
    await w.write(plan());
    final all = log.entries.map((e) => '${e.event} ${e.data}').join();
    expect(all, isNot(contains('SECRETKEY')));
    expect(all, isNot(contains('New')));
  });
}
