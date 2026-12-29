import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/track_test/track_line.dart';
import 'package:karida_mesh/app/track_test/track_log.dart';
import 'package:karida_mesh/app/track_test/track_recorder.dart';
import 'package:karida_mesh/app/track_test/track_report.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final t0 = DateTime(2026, 12, 29, 9);

  /// So many metres to the north, so many seconds after the start.
  Fix fix(double metres, int seconds, {double accuracy = 5}) => Fix(
    t0.add(Duration(seconds: seconds)),
    Spot(35 + metres / 111195, 139, accuracy: accuracy),
  );

  group('the line', () {
    test('counts the way, but not standing still', () {
      final l = TrackLine();
      expect(l.add(fix(0, 0)), FixUse.kept);
      expect(l.add(fix(6, 5)), FixUse.still);
      expect(l.add(fix(12, 10)), FixUse.kept);
      for (var i = 0; i < 100; i++) {
        expect(l.add(fix(12 + i % 8, 15 + 5 * i)), FixUse.still);
      }
      expect(l.metres, closeTo(12, 0.1));
      expect(l.parts.single, hasLength(2));
    });

    test('a rough position moves by itself', () {
      final l = TrackLine()..add(fix(0, 0));
      expect(l.add(fix(25, 5, accuracy: 30)), FixUse.still);
      expect(l.add(fix(35, 10, accuracy: 30)), FixUse.kept);
      expect(l.add(fix(500, 15, accuracy: 51)), FixUse.poor);
    });

    test('a jump is left out, unless it stays there', () {
      final l = TrackLine()..add(fix(0, 0));
      expect(l.add(fix(5000, 5)), FixUse.jump);
      expect(l.add(fix(15, 10)), FixUse.kept);
      for (var i = 0; i < 4; i++) {
        expect(l.add(fix(90000, 15 + i)), FixUse.jump);
      }
      expect(l.add(fix(90000, 20)), FixUse.kept);
      expect(l.parts, hasLength(2));
      expect(l.metres, closeTo(15, 0.1));
    });

    test('a tunnel is a gap and not distance', () {
      final l = TrackLine()
        ..add(fix(0, 0))
        ..add(fix(20, 15))
        ..add(fix(2000, 15 + 600));
      expect(l.metres, closeTo(20, 0.1));
      expect(l.gaps, hasLength(1));
    });

    test('a long rest is no gap', () {
      final l = TrackLine()..add(fix(0, 0));
      for (var s = 5; s < 1800; s += 5) {
        l.add(fix(2, s));
      }
      expect(l.add(fix(15, 1805)), FixUse.kept);
      expect(l.gaps, isEmpty);
    });
  });

  group('recording', () {
    late Directory folder;
    late DateTime now;
    late List<MethodCall> calls;
    String? refuse;
    const channel = MethodChannel('mesh/track');
    final phone =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    setUp(() {
      folder = Directory.systemTemp.createTempSync();
      now = t0;
      calls = [];
      refuse = null;
      phone.setMockMethodCallHandler(channel, (c) async {
        calls.add(c);
        return switch (c.method) {
          'begin' => refuse,
          'state' => {
            'level': 90 - now.difference(t0).inHours * 3,
            'charge': 4000000 - now.difference(t0).inHours * 120000,
            'charging': false,
          },
          _ => null,
        };
      });
    });
    tearDown(() {
      phone.setMockMethodCallHandler(channel, null);
      folder.deleteSync(recursive: true);
    });

    TrackLog open() => TrackLog('${folder.path}/t.db');
    TrackRecorder recorder(TrackLog log) =>
        TrackRecorder(log, clock: () => now);

    Future<void> tell(String what, Object? value) =>
        phone.handlePlatformMessage(
          'mesh/track',
          const StandardMethodCodec().encodeMethodCall(MethodCall(what, value)),
          (_) {},
        );

    Future<void> at(double metres, int seconds) {
      final f = fix(metres, seconds);
      now = f.time.add(const Duration(seconds: 1));
      return tell('fix', [
        f.time.millisecondsSinceEpoch,
        f.at.lat,
        f.at.lon,
        5.0,
        null,
        null,
      ]);
    }

    test('everything until the app was closed is still there', () async {
      final log = open();
      final r = recorder(log);
      await r.begin();
      await r.start(5);
      await at(0, 5);
      await at(20, 20);
      // Closed without a word. A second app opens the same file.
      final again = open();
      final r2 = recorder(again);
      now = t0.add(const Duration(hours: 1));
      final begun = r2.begin();
      expect(r2.state, TrackState.interrupted);
      expect(r2.line.metres, closeTo(20, 0.1));
      await begun;
      expect(calls.last.method, 'interrupted'); // Tells the user.
      final broken = TrackReport(again, r2.run!, now);
      expect(broken.until, t0.add(const Duration(seconds: 21)));

      await r2.resume();
      expect(r2.state, TrackState.recording);
      await at(3000, 3700);
      await at(3020, 3715);
      expect(r2.line.metres, closeTo(40, 0.2));
      expect(r2.line.gaps, hasLength(1));
      await r2.finish();
      final report = TrackReport(again, again.runs().single, now);
      expect(report.metres, closeTo(40, 0.2));
      expect(report.interruptions, 1);
      expect(report.longestDelay, const Duration(seconds: 1));
      r.dispose();
      r2.dispose();
      log.close();
      again.close();
    });

    test('pause and continue from the notification', () async {
      final log = open();
      final r = recorder(log);
      await r.begin();
      await r.start(5);
      await at(0, 5);
      await tell('action', 'pause');
      expect(r.state, TrackState.paused);
      await at(500, 100); // Was on its way.
      expect(log.fixes(r.run!.id), hasLength(1));
      now = t0.add(const Duration(hours: 2));
      await tell('action', 'continue');
      // No new permission check by Android: the service was never stopped.
      expect(calls.where((c) => c.method == 'begin'), hasLength(1));
      await at(5000, 7205);
      await at(5030, 7220);
      await tell('action', 'finish');
      expect(r.state, TrackState.idle);
      final report = TrackReport(log, log.runs().single, now);
      expect(report.metres, closeTo(30, 0.2));
      expect(report.longestSilence, lessThan(const Duration(minutes: 1)));
      expect(report.percent, 6);
      expect(report.milliampHours, 240);
      expect(calls.last.method, 'interrupted');
      r.dispose();
      log.close();
    });

    test('a refusal leaves nothing behind', () async {
      final log = open();
      final r = recorder(log);
      refuse = 'Exact location is not allowed';
      await r.start(5);
      expect((r.state, r.problem), (TrackState.idle, refuse));
      expect(log.runs(), isEmpty);
      r.dispose();
      log.close();
    });
  });
}
