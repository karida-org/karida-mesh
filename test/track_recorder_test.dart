import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/tracks/track_pace.dart';
import 'package:karida_mesh/app/map/tracks/track_phone.dart';
import 'package:karida_mesh/app/map/tracks/track_recorder.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:sqlite3/sqlite3.dart';

import 'track_phone_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late TrackPhoneMock phone;
  late MeshStore db;
  late AppLog log;
  late TrackRecorder r;

  String path() => '${folder.path}/mesh.db';

  Future<void> open() async {
    db = MeshStore(path());
    r = TrackRecorder(db.tracks, log, clock: () => phone.now);
    await r.begin();
  }

  /// The phone closes the app without a word.
  Future<void> crash() async {
    r.dispose();
    db.close();
    phone.calls.clear();
    await open();
  }

  setUp(() async {
    folder = Directory.systemTemp.createTempSync();
    phone = TrackPhoneMock(DateTime(2026, 12, 29, 9));
    log = AppLog(File('${folder.path}/log.jsonl'));
    await open();
  });
  tearDown(() {
    r.dispose();
    db.close();
    phone.remove();
    folder.deleteSync(recursive: true);
  });

  /// What another connection sees, so what is really on the disk.
  int onDisk() {
    final raw = sqlite3.open(path());
    final n = raw.select('SELECT count(*) AS n FROM track_points').first['n'];
    raw.close();
    return n as int;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('every position is on the disk at once', () async {
    expect(await r.start(), isNull);
    expect(phone.names, ['begin', 'listen', 'show']);
    for (var i = 0; i < 5; i++) {
      await phone.walk(20.0 * i);
      expect(onDisk(), i + 1);
    }
    expect(r.metres, closeTo(80, 0.1));
    expect(r.time, const Duration(seconds: 50));
    expect(await r.finish(), isTrue);
    expect(phone.names.last, 'end');
    final t = db.tracks.all().single;
    expect(t.metres, closeTo(80, 0.1));
    expect(t.time, const Duration(seconds: 50));
    expect(r.ended.value!.track, t.id);
  });

  test('a pause has no positions, no time and no distance', () async {
    await r.start();
    await phone.walk(0);
    await phone.walk(20);
    await phone.tap('pause');
    await settle();
    expect(r.state, TrackState.paused);
    expect(phone.names, containsAllInOrder(['silent', 'show']));
    // One that was still on its way.
    await phone.walk(40);
    expect(onDisk(), 2);
    phone.now = phone.now.add(const Duration(hours: 1));
    expect(r.time, const Duration(seconds: 20));
    await phone.tap('continue');
    await settle();
    expect(r.state, TrackState.recording);
    // The service was there all the time.
    expect(phone.names.where((n) => n == 'begin'), hasLength(1));
    await phone.walk(3000);
    await phone.walk(3020);
    expect(r.metres, closeTo(40, 0.1));
    expect(r.shape!.gaps, hasLength(1));
    await phone.tap('finish');
    await settle();
    expect(r.state, TrackState.idle);
    expect(db.tracks.all().single.time, const Duration(seconds: 40));
  });

  test('after a crash: continue', () async {
    await r.start();
    await phone.walk(0);
    await phone.walk(20);
    final last = phone.now;
    await crash();
    expect(r.state, TrackState.interrupted);
    expect((r.seen, r.time), (last, const Duration(seconds: 20)));
    expect(r.metres, closeTo(20, 0.1));
    phone.now = phone.now.add(const Duration(hours: 2));
    expect(await r.resume(), isNull);
    expect(phone.names, containsAllInOrder(['begin', 'listen']));
    await phone.walk(500);
    await phone.walk(520);
    await r.finish();
    final t = db.tracks.all().single;
    expect(t.metres, closeTo(40, 0.1));
    expect(t.time, const Duration(seconds: 40));
    expect([for (final p in db.tracks.points(t.id)) p.part], [0, 0, 1, 1]);
  });

  test('after a crash: finish at the last moment that is known', () async {
    await r.start();
    await phone.walk(0);
    // Standing still counts too, saved at least once a minute.
    for (var i = 0; i < 7; i++) {
      await phone.walk(1);
    }
    final alive = phone.now.subtract(const Duration(seconds: 10));
    await crash();
    phone.now = phone.now.add(const Duration(days: 1));
    await r.finish();
    final t = db.tracks.all().single;
    expect((t.ended, t.time), (alive, const Duration(seconds: 70)));
  });

  test('closed during a pause: still paused, nothing is missing', () async {
    await r.start();
    await phone.walk(0);
    await r.pause();
    await crash();
    expect(r.state, TrackState.paused);
    expect(await r.resume(), isNull);
    expect(phone.names, containsAllInOrder(['begin', 'listen']));
  });

  test('without a position nothing is kept', () async {
    await r.start();
    await phone.walk(0, accuracy: 300);
    expect(r.signal, TrackSignal.searching);
    await r.finish();
    expect(r.ended.value!.track, isNull);
    expect(db.tracks.all(), isEmpty);
    expect(db.tracks.open(), isNull);
  });

  test('says when no positions arrive', () async {
    await r.start();
    await phone.walk(0);
    expect(r.signal, TrackSignal.good);
    phone.now = phone.now.add(const Duration(minutes: 2));
    expect(r.signal, TrackSignal.searching);
    await phone.tap('off');
    expect(r.signal, TrackSignal.off);
    await phone.walk(20);
    expect(r.signal, TrackSignal.good);
  });

  test('refused: no empty track, and it can be tried again', () async {
    phone.refuseBegin = 'exact';
    expect(await r.start(), TrackProblem.exact);
    phone
      ..refuseBegin = null
      ..refuseListen = 'SecurityException';
    expect(await r.start(), TrackProblem.refused);
    expect(phone.names.last, 'end');
    expect((r.state, db.tracks.open()), (TrackState.idle, null));
    phone.refuseListen = null;
    expect(await r.start(), isNull);
  });

  test('two taps start one recording', () async {
    await Future.wait([r.start(), r.start()]);
    expect(phone.names.where((n) => n == 'begin'), hasLength(1));
  });

  test('a position from before the start is not used', () async {
    await r.start();
    final now = phone.now;
    final before = now.subtract(const Duration(minutes: 1));
    await phone.tell('fix', [
      before.millisecondsSinceEpoch,
      30.0,
      139.0,
      5.0,
      null,
      null,
      0,
    ]);
    expect(onDisk(), 0);
  });

  test('a full phone: nothing is lost, and it says so', () async {
    await r.start();
    await phone.walk(0);
    // Another connection holds the database, so writing fails.
    final other = sqlite3.open(path())..execute('BEGIN EXCLUSIVE');
    await phone.walk(20);
    await phone.walk(40);
    expect(r.full, isTrue);
    expect(await r.finish(), isFalse);
    expect(r.state, TrackState.recording);
    other
      ..execute('ROLLBACK')
      ..close();
    await phone.walk(60);
    expect((r.full, onDisk()), (false, 4));
  });

  test('the clock is set back', () async {
    await r.start();
    await phone.walk(0);
    await phone.walk(20);
    phone.now = phone.now.subtract(const Duration(hours: 1));
    expect(r.time, const Duration(seconds: 20));
    expect(r.signal, TrackSignal.searching);
    await phone.walk(40);
    await phone.walk(60);
    expect((r.signal, onDisk()), (TrackSignal.good, 4));
    expect(r.time, const Duration(seconds: 40));
    expect(r.metres, closeTo(60, 0.1));
  });

  for (final (name, jump) in const [
    ('ahead', Duration(days: 1)),
    ('back', Duration(hours: -1)),
  ]) {
    test('the clock is set $name just before a pause and the end', () async {
      await r.start();
      await phone.walk(0);
      phone.now = phone.now.add(jump);
      phone.steady += 5000;
      await r.pause();
      expect(r.time, const Duration(seconds: 15));
      await r.resume();
      await phone.walk(20);
      phone.now = phone.now.add(jump);
      phone.steady += 5000;
      await r.finish();
      expect(db.tracks.all().single.time, const Duration(seconds: 30));
    });
  }

  test('the clock is a day ahead for a while', () async {
    await r.start();
    await phone.walk(0);
    phone.now = phone.now.add(const Duration(days: 1));
    await phone.walk(20);
    phone.now = phone.now.subtract(const Duration(days: 1));
    await phone.walk(40);
    expect(r.time, const Duration(seconds: 30));
    await r.finish();
    expect(db.tracks.all().single.time, const Duration(seconds: 30));
  });

  test('a full phone at the start', () async {
    final other = sqlite3.open(path())..execute('BEGIN EXCLUSIVE');
    expect(await r.start(), TrackProblem.storage);
    expect(r.state, TrackState.idle);
    expect(phone.names, isEmpty);
    other
      ..execute('ROLLBACK')
      ..close();
    expect(await r.start(), isNull);
  });

  test('finished in a pause: ends when the pause began', () async {
    await r.start();
    await phone.walk(0);
    await phone.walk(20);
    final paused = phone.now;
    await r.pause();
    phone.now = phone.now.add(const Duration(days: 3));
    await r.finish();
    expect(db.tracks.all().single.ended, paused);
  });

  test('a full phone during a pause: the notification says so', () async {
    await r.start();
    await phone.walk(0);
    final other = sqlite3.open(path())..execute('BEGIN EXCLUSIVE');
    await phone.walk(20);
    await r.pause();
    expect(await r.finish(), isFalse);
    expect(phone.calls.last.arguments['text'], contains('free space'));
    other
      ..execute('ROLLBACK')
      ..close();
    expect(await r.finish(), isTrue);
    expect(onDisk(), 2);
  });

  test('the notification says when no positions arrive', () async {
    String text() => phone.calls.last.arguments['text'] as String;
    await r.start();
    expect(text(), contains('Looking for'));
    await phone.walk(0);
    expect(text(), isNot(contains('Looking for')));
    await phone.tap('off');
    expect(text(), contains('location is off'));
  });

  test('a pause and the end keep the way up to there', () async {
    await r.start(TrackPace.longBattery);
    await phone.walk(0);
    await phone.walk(40, seconds: 30);
    expect(onDisk(), 1);
    await r.pause();
    expect(onDisk(), 2);
    expect(r.metres, closeTo(40, 0.1));
    await r.resume();
    await phone.walk(500, seconds: 30);
    await phone.walk(530, seconds: 30);
    await r.finish();
    final t = db.tracks.all().single;
    expect(t.metres, closeTo(70, 0.1));
    expect(onDisk(), 4);
    expect([for (final p in db.tracks.points(t.id)) p.part], [0, 0, 1, 1]);
  });

  test('a phone that lay still gets no longer way at the end', () async {
    await r.start(TrackPace.longBattery);
    for (final m in [0.0, 6.0, -5.0, 9.0]) {
      await phone.walk(m, seconds: 30);
    }
    await r.pause();
    await r.finish();
    expect(db.tracks.all().single.metres, 0);
    expect(onDisk(), 1);
  });

  group('GPS rests while the person stands still', () {
    const minutes3 = Duration(minutes: 3);
    String text() => phone.calls.last.arguments['text'] as String;
    int count(String name) => phone.names.where((n) => n == name).length;

    Future<void> rest([TrackPace pace = TrackPace.detailed]) async {
      await r.start(pace);
      await phone.walk(0);
      await phone.walk(20);
      await phone.stand(20, minutes3);
      await settle();
      expect(r.signal, TrackSignal.resting);
      expect(count('rest'), 1);
    }

    test('says so when the checks find nothing any more', () async {
      await rest();
      phone.now = phone.now.add(const Duration(minutes: 9));
      expect(r.signal, TrackSignal.resting);
      await phone.walk(20, seconds: 120, accuracy: 90);
      expect(r.signal, TrackSignal.unseen);
      await settle();
      final told = phone.calls.lastWhere((c) => c.method == 'show');
      expect('${told.arguments}', contains('looking for your position'));
      await phone.walk(20, seconds: 180);
      expect(r.signal, TrackSignal.resting);
    });

    test('the phone feels a movement', () async {
      await rest();
      expect(text(), contains('Resting'));
      // Nothing for an hour, and nobody has to worry about it.
      phone.now = phone.now.add(const Duration(hours: 1));
      phone.steady += 3600000;
      expect(r.signal, TrackSignal.unseen);
      await phone.tap('moved');
      // Nothing is found yet.
      expect(r.signal, TrackSignal.searching);
      expect(text(), isNot(contains('Resting')));
      await phone.walk(60, seconds: 10, accuracy: 90);
      expect(r.signal, TrackSignal.searching);
      await phone.walk(20, seconds: 5);
      expect(r.signal, TrackSignal.good);
      await phone.walk(60, seconds: 5);
      expect(r.shape!.gaps, isEmpty);
      expect(r.metres, closeTo(60, 0.1));
      // It rests again only after standing again.
      expect(count('rest'), 1);
      await phone.stand(60, minutes3);
      expect(count('rest'), 2);
      await r.finish();
      expect(
        db.tracks.all().single.time,
        const Duration(hours: 1, minutes: 6, seconds: 40),
      );
    });

    test('the phone feels nothing: the check notices it', () async {
      await rest();
      await phone.walk(22, seconds: 180);
      expect(r.signal, TrackSignal.resting);
      expect(count('listen'), 1);
      await phone.walk(150, seconds: 180);
      expect(r.signal, TrackSignal.good);
      expect(count('listen'), 2);
      expect(r.shape!.gaps, isEmpty);
      expect(r.metres, closeTo(150, 0.1));
    });

    test('a phone without the sensor does not rest', () async {
      phone.feels = false;
      await r.start();
      await phone.stand(0, const Duration(minutes: 10));
      expect(count('rest'), 1); // Asked once, and never again.
      expect(r.signal, TrackSignal.good);
    });

    test('pause and continue: awake again', () async {
      await rest();
      await phone.tap('pause');
      await settle();
      expect(phone.names, containsAllInOrder(['rest', 'silent']));
      expect((r.state, r.signal), (TrackState.paused, TrackSignal.searching));
      // Too late.
      await phone.tap('moved');
      expect(r.state, TrackState.paused);
      await phone.tap('continue');
      await settle();
      expect(r.signal, isNot(TrackSignal.resting));
      await phone.walk(20);
      expect(r.signal, TrackSignal.good);
    });

    test('finish', () async {
      await rest();
      await phone.tap('finish');
      await settle();
      expect(phone.names.last, 'end');
      expect(r.state, TrackState.idle);
      expect(await r.start(), isNull);
      expect(r.signal, TrackSignal.searching);
    });

    test('location is switched off, and on again', () async {
      await rest();
      await phone.tap('off');
      expect(r.signal, TrackSignal.off);
      expect(text(), contains('location is off'));
      await phone.tap('on');
      expect(r.signal, TrackSignal.resting);
      expect(text(), contains('Resting'));
    });

    test('closed meanwhile: goes on in the same way', () async {
      await rest(TrackPace.balanced);
      await crash();
      expect(r.state, TrackState.interrupted);
      await r.resume();
      final listen = phone.calls.firstWhere((c) => c.method == 'listen');
      expect(listen.arguments, 15000);
      expect(r.signal, TrackSignal.searching);
      await phone.walk(500);
      await phone.walk(515);
      await phone.walk(521);
      expect(r.metres, closeTo(41, 0.1));
    });

    testWidgets('the time is saved each minute, also without a position', (
      t,
    ) async {
      await r.start();
      await phone.stand(0, minutes3);
      await t.pump();
      final before = r.time;
      for (var i = 0; i < 2; i++) {
        phone.now = phone.now.add(const Duration(minutes: 1));
        phone.steady += 60000;
        await t.pump(const Duration(minutes: 1));
      }
      expect(r.signal, TrackSignal.resting);
      final open = db.tracks.open()!;
      expect(open.time, before + const Duration(minutes: 2));
      expect(open.seen, phone.now);
      await r.finish();
    });

    test('moving again, but Android refuses the positions: a pause', () async {
      await rest();
      await phone.tap('refused');
      await settle();
      expect((r.state, r.signal), (TrackState.paused, TrackSignal.searching));
      expect(db.tracks.open()!.paused, isTrue);
      phone.calls.clear();
      expect(await r.resume(), isNull);
      // The notification can be gone too, so it is asked for again.
      expect(phone.names, containsAllInOrder(['begin', 'listen']));
      expect(r.state, TrackState.recording);
    });

    test('positions that are rare anyway: nothing to win', () async {
      await r.start(const TrackPace(Duration(minutes: 5), 100));
      await phone.stand(0, const Duration(hours: 1), seconds: 300);
      expect(count('rest'), 0);
      expect(r.signal, TrackSignal.good);
    });
  });

  test(
    'a track from before there was a choice goes on as "Detailed"',
    () async {
      db.tracks.begin(phone.now);
      await crash();
      await r.resume();
      final listen = phone.calls.firstWhere((c) => c.method == 'listen');
      expect(listen.arguments, 5000);
    },
  );

  test('no place in the log', () async {
    await r.start();
    await phone.walk(0);
    await r.finish();
    // Without the time of each line: it can have the same digits.
    final text = File('${folder.path}/log.jsonl')
        .readAsStringSync()
        .replaceAll(RegExp(r'"t":"[^"]*"'), '');
    expect(text, contains('finish'));
    expect(text, isNot(matches(RegExp(r'30\.|139|metres'))));
  });
}
