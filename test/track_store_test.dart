import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/track.dart';
import 'package:sqlite3/sqlite3.dart';

/// The database as version 0.1.0 made it, with something in every table.
const _released = '''
  CREATE TABLE messages (
    id INTEGER PRIMARY KEY, packet_id INTEGER NOT NULL, talk TEXT NOT NULL,
    sender INTEGER NOT NULL, body TEXT NOT NULL, time INTEGER NOT NULL,
    delivery TEXT);
  CREATE INDEX messages_talk ON messages (talk, id);
  CREATE UNIQUE INDEX messages_once
    ON messages (sender, packet_id) WHERE packet_id <> 0;
  CREATE TABLE peers (
    device INTEGER NOT NULL, num INTEGER NOT NULL, name TEXT NOT NULL,
    last_heard INTEGER, battery INTEGER, has_key INTEGER NOT NULL,
    lat REAL, lon REAL, place_time INTEGER, place_precision INTEGER,
    PRIMARY KEY (device, num));
  CREATE TABLE seen (talk TEXT PRIMARY KEY, message INTEGER NOT NULL);
  CREATE TABLE waypoints (
    id INTEGER PRIMARY KEY AUTOINCREMENT, lat REAL NOT NULL,
    lon REAL NOT NULL, name TEXT NOT NULL, kind TEXT NOT NULL,
    note TEXT NOT NULL, made INTEGER NOT NULL);
  INSERT INTO messages VALUES (1, 7, 'p:1:2', 2, 'Hello', 1000, NULL);
  INSERT INTO peers VALUES (1, 2, 'Hana', 1000, 80, 1, 30.0, 139.0, 900, 32);
  INSERT INTO waypoints VALUES (3, 30.1, 139.1, 'Car', 'car', '', 1000);
  PRAGMA user_version = 4;
''';

void main() {
  late Directory folder;
  late String path;
  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    path = '${folder.path}/mesh.db';
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('everything from before the backup gets an id, always the same', () {
    List<List<Object?>> ids(String file) {
      sqlite3.open(file)
        ..execute(_released)
        ..close();
      MeshStore(file).close();
      MeshStore(file).close();
      final now = sqlite3.open(file);
      final rows = now
          .select('SELECT kind, id, local, waiting FROM sync_items')
          .rows;
      now.close();
      return rows;
    }

    final one = ids(path);
    expect(one, hasLength(1));
    expect(one.single[0], 'waypoint');
    expect(one.single[2], 3);
    expect(ids('${folder.path}/copy.db'), one);
  });

  final t0 = DateTime(2026, 12, 29, 9);
  TrackPoint point(int i, {int part = 0}) => TrackPoint(
    part: part,
    time: t0.add(Duration(seconds: 10 * i)),
    lat: 30 + i / 1000,
    lon: 139,
    accuracy: 5,
    height: 812,
    seaHeight: i.isEven ? 775 : null,
  );

  /// Uses the new tables once.
  void record(MeshStore db) {
    final id = db.tracks.begin(t0);
    db.tracks.save(
      id,
      points: [point(0), point(1), point(2, part: 1)],
      metres: 111,
      time: const Duration(minutes: 3),
      seen: t0,
      paused: false,
      ended: t0.add(const Duration(minutes: 5)),
    );
  }

  test('a database of the released version keeps everything', () {
    sqlite3.open(path)
      ..execute(_released)
      ..close();
    for (var i = 0; i < 2; i++) {
      final db = MeshStore(path);
      expect(db.messages('p:1:2').single.text, 'Hello');
      expect(db.peers(1)[2]!.place!.lat, 30);
      expect(db.waypoints.all().single.name, 'Car');
      expect(db.tracks.all(), hasLength(i));
      record(db);
      db.close();
    }
  });

  test('also when another new feature came first', () {
    sqlite3.open(path)
      ..execute(_released)
      ..execute('CREATE TABLE other (id INTEGER); PRAGMA user_version = 8;')
      ..close();
    final db = MeshStore(path);
    record(db);
    expect(db.tracks.all(), hasLength(1));
    db.close();
    final raw = sqlite3.open(path);
    expect(raw.userVersion, 10);
    raw.close();
  });

  test('kept, renamed and deleted with all its points', () {
    var db = MeshStore(path);
    record(db);
    record(db);
    db.close();
    db = MeshStore(path);
    final t = db.tracks.all().last;
    expect(
      (t.name, t.metres, t.time, t.started),
      ('', 111, const Duration(minutes: 3), t0),
    );
    expect(t.ended, t0.add(const Duration(minutes: 5)));
    final points = db.tracks.points(t.id);
    expect([for (final p in points) p.part], [0, 0, 1]);
    expect((points[1].lat, points[1].time), (30.001, point(1).time));
    expect([for (final p in points) p.seaHeight], [775, null, 775]);
    db.tracks.rename(t.id, 'Hut');
    expect(db.tracks.all().last.name, 'Hut');
    db.tracks.delete(t.id);
    expect(db.tracks.all(), hasLength(1));
    expect(db.tracks.points(t.id), isEmpty);
    expect(db.tracks.points(db.tracks.all().single.id), hasLength(3));
    db.close();
    expect('$t ${points.first}', 'Track TrackPoint');
  });

  test('an open one is not in the list', () {
    final db = MeshStore(path);
    expect(db.tracks.open(), isNull);
    final id = db.tracks.begin(t0);
    expect(db.tracks.all(), isEmpty);
    expect((db.tracks.open()!.id, db.tracks.open()!.paused), (id, false));
    db.close();
  });
}
