import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/radio/radio_session.dart';
import 'package:karida_mesh/radio/simulated_link.dart';

void main() {
  late SimulatedLink link;
  late AppLog log;
  late RadioSession s;

  RadioSession make({
    bool known = false,
    Duration readTime = const Duration(seconds: 2),
  }) => RadioSession(
    link,
    log,
    knownDevice: known,
    readTime: readTime,
    emptyPause: const Duration(milliseconds: 5),
    firstRetry: const Duration(milliseconds: 20),
    lossReport: const Duration(milliseconds: 20),
  );

  setUp(() {
    link = SimulatedLink(delay: const Duration(milliseconds: 1));
    log = AppLog(null);
    s = make();
  });
  tearDown(() => s.dispose());

  Future<void> until(bool Function() ok) async {
    final w = Stopwatch()..start();
    while (!ok()) {
      if (w.elapsed > const Duration(seconds: 4)) {
        fail(
          'Too slow. State ${s.state}, log ${log.entries.map((e) => e.event)}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  Future<void> ready() => until(() => s.state == RadioState.ready);
  int count(String e) => log.entries.where((x) => x.event == e).length;

  test('reads the data of the device', () async {
    s.start();
    await ready();
    final d = s.snapshot!;
    expect(d.firmware, '2.7.26');
    expect((d.region, d.preset, d.slot), ('JP', 'LONG_FAST', 12));
    expect(d.battery, 82);
    expect(d.main!.name, 'Trial');
    expect(d.nodes, hasLength(3));
  });

  for (final order in [
    [0, 1],
    [1, 0],
  ]) {
    test('connects again only after the last close, order $order', () async {
      final closing = _ClosingLink();
      link = closing;
      s.dispose();
      s = make();
      s.start();
      await ready();
      final stops = [s.stop()];
      s.start();
      stops.add(s.stop());
      s.start();
      closing.closes[order.first].complete();
      await stops[order.first];
      expect(link.opens, 1);
      closing.closes[order.last].complete();
      await stops[order.last];
      expect(link.opens, 2);
      await ready();
    });
  }

  test('does not connect if it was stopped again while closing', () async {
    s.start();
    await ready();
    final first = s.stop();
    s.start();
    await Future.wait([first, s.stop()]);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(link.opens, 1);
    expect(s.state, RadioState.off);
  });

  test('only ever asks for data, never writes a setting', () async {
    s.start();
    await ready();
    link.leave();
    await until(() => s.state == RadioState.waiting);
    link.comeBack();
    await ready();
    expect(link.sent, hasLength(2));
    expect(link.sent.every((m) => m.hasWantConfigId()), isTrue);
  });

  test('keys are not kept, not logged and not shown', () async {
    s.start();
    await ready();
    link.receiveText();
    await until(() => s.packets == 1);
    final all =
        log.entries.map((e) => e.toLine()).join() +
        s.snapshot!.channels.values.map((c) => '${c.id} ${c.name}').join();
    for (final secret in [
      'SECRETKEY',
      '83, 69, 67',
      'U0VDUkVU',
      '534543524554',
      'OK',
    ]) {
      expect(all, isNot(contains(secret)));
    }
  });

  test('empty answers in between do not end the reading', () async {
    link.pauses = true;
    s.start();
    await ready();
    expect(s.snapshot!.nodes, hasLength(3));
  });

  test('comes back 20 times', () async {
    s.start();
    await ready();
    for (var i = 1; i <= 20; i++) {
      link.leave();
      await until(() => s.state == RadioState.waiting);
      link.comeBack();
      await ready();
      expect(count('ready'), i + 1);
    }
    expect(count('lost'), 20);
  });

  test('a loss while reading is never shown as ready', () async {
    link.loseAfterReads = 3;
    s.start();
    await until(() => s.state == RadioState.waiting);
    expect(count('ready'), 0);
    expect(s.snapshot, isNull);
    link.comeBack();
    await ready();
  });

  test(
    'a loss during a message is a loss, also when the read fails first',
    () async {
      s.start();
      await ready();
      link.loseAfterReads = 1;
      link.receiveText();
      await until(() => s.state == RadioState.waiting);
      expect((count('lost'), count('read_failed')), (1, 0));
      link.comeBack();
      await ready();
    },
  );

  test('missing data is noticed', () async {
    s.dispose();
    link = SimulatedLink(delay: const Duration(milliseconds: 1));
    s = make(known: true);
    link.answerIncomplete = true;
    s.start();
    await until(() => count('read_failed') > 0);
    expect(count('ready'), 0);
    link.answerIncomplete = false;
    await ready();
  });

  test('a device that stops answering is noticed', () async {
    s.dispose();
    link = SimulatedLink(delay: const Duration(milliseconds: 1));
    s = make(known: true, readTime: const Duration(milliseconds: 60));
    s.start();
    await until(() => s.state == RadioState.reading);
    link.silentReconnect(); // Empties the queue of the first request.
    await ready();
    expect(count('ready'), 1);
  });

  test('a reconnect without a reported loss reads everything again', () async {
    s.start();
    await ready();
    link.silentReconnect();
    await until(() => count('ready') == 2);
    expect(count('up_without_loss'), 1);
  });

  test('a wrong PIN stops and does not ask again and again', () async {
    link.refusePairing = true;
    s.start();
    await until(() => s.state == RadioState.failed);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(link.opens, 1);
    expect(s.problem, contains('PIN'));
    link.refusePairing = false;
    s.start();
    await ready();
  });

  test('Bluetooth off and on again', () async {
    s.start();
    await ready();
    link.power(on: false);
    await until(() => s.state == RadioState.waiting);
    link.power(on: true);
    await ready();
  });

  test('Bluetooth still starting: the first report connects at once', () async {
    s.dispose();
    link = SimulatedLink(delay: const Duration(milliseconds: 1))
      ..inRange = false;
    s = RadioSession(
      link,
      log,
      knownDevice: true,
      emptyPause: const Duration(milliseconds: 5),
      firstRetry: const Duration(hours: 1), // A timer must not be needed.
    );
    s.start();
    link
      ..failAttempt()
      ..failAttempt();
    await until(() => count('attempt_failed') == 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    link.failAttempt(); // From now on the next try would be in an hour.
    await until(() => count('attempt_failed') == 2);
    link.inRange = true;
    link.power(on: true);
    await ready();
  });

  test('stopped by the user stays stopped', () async {
    s.start();
    await ready();
    await s.stop();
    link.comeBack();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(s.state, RadioState.off);
    s.start();
    await ready();
  });

  test('messages are counted, and the battery is updated', () async {
    s.start();
    await ready();
    link
      ..receiveText()
      ..receiveBattery(71)
      ..receiveText();
    await until(() => s.packets == 3);
    expect(s.snapshot!.battery, 71);
  });

  test('the log survives a restart and a cut-off last line', () {
    final f = File('${Directory.systemTemp.createTempSync().path}/log.jsonl');
    AppLog(f)
      ..add('run_start', {'name': 'x'})
      ..add('ready', {'ms': 5});
    f.writeAsStringSync('{"t":"2026-', mode: FileMode.append);
    AppLog(f).add('lost');
    expect(AppLog(f).entries.map((e) => e.event), [
      'run_start',
      'ready',
      'lost',
    ]);
    f.parent.deleteSync(recursive: true);
  });
}

/// Each close ends when the test says so.
class _ClosingLink extends SimulatedLink {
  _ClosingLink() : super(delay: const Duration(milliseconds: 1));
  final closes = <Completer<void>>[];

  @override
  Future<void> close() async {
    final end = Completer<void>();
    closes.add(end);
    await end.future;
    await super.close();
  }
}
