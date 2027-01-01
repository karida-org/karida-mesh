import 'package:sqlite3/sqlite3.dart';

import 'sync/sync_notes.dart';
import 'sync/sync_server.dart';
import 'together.dart';
import 'track.dart';

/// The recorded tracks in the database of the phone. What a method has written
/// is on the disk when it returns.
class TrackStore {
  TrackStore(this._db, this._notes);
  final Database _db;
  final SyncNotes _notes;

  /// Added when they are missing, whatever version the database has. So it
  /// does not matter which of two new features reaches a phone first.
  static const tables = '''
    CREATE TABLE IF NOT EXISTS tracks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL DEFAULT '',
      started INTEGER NOT NULL,
      ended INTEGER,
      metres REAL NOT NULL DEFAULT 0,
      millis INTEGER NOT NULL DEFAULT 0,
      seen INTEGER NOT NULL,
      paused INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE IF NOT EXISTS track_points (
      id INTEGER PRIMARY KEY,
      track INTEGER NOT NULL,
      part INTEGER NOT NULL,
      time INTEGER NOT NULL,
      lat REAL NOT NULL,
      lon REAL NOT NULL,
      accuracy REAL NOT NULL,
      height REAL,
      sea_height REAL
    );
    CREATE INDEX IF NOT EXISTS track_points_track ON track_points (track, id);
    CREATE TABLE IF NOT EXISTS track_paces (
      track INTEGER PRIMARY KEY,
      every INTEGER NOT NULL,
      metres REAL NOT NULL,
      longest INTEGER NOT NULL
    );
  ''';

  static DateTime _time(Object? ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms! as int);

  static Track _track(Row r) => Track(
    id: r['id'] as int,
    name: r['name'] as String,
    started: _time(r['started']),
    ended: r['ended'] == null ? null : _time(r['ended']),
    metres: r['metres'] as double,
    time: Duration(milliseconds: r['millis'] as int),
    seen: _time(r['seen']),
    paused: r['paused'] == 1,
    loading: r['loading'] != 0,
  );

  /// The finished ones, the newest first. By time, because the numbers
  /// differ between phones.
  List<Track> all() => [
    for (final r in _db.select(
      'SELECT * FROM tracks WHERE ended IS NOT NULL ORDER BY started DESC, id DESC',
    ))
      _track(r),
  ];

  /// The one that is being recorded, or was when the app was closed.
  Track? open() {
    final r = _db.select(
      'SELECT * FROM tracks WHERE ended IS NULL ORDER BY id DESC LIMIT 1',
    );
    return r.isEmpty ? null : _track(r.first);
  }

  /// [pace]: how it is recorded, so that it goes on like that after an
  /// interruption. See `TrackPace`.
  int begin(DateTime at, {(Duration, double, Duration)? pace}) {
    final ms = at.millisecondsSinceEpoch;
    late final int id;
    _db.together(() {
      _db.execute('INSERT INTO tracks (started, seen) VALUES (?, ?)', [ms, ms]);
      id = _db.lastInsertRowId;
      if (pace case (final every, final metres, final longest)) {
        _db.execute(
          'INSERT INTO track_paces (track, every, metres, longest) '
          'VALUES (?,?,?,?)',
          [id, every.inMilliseconds, metres, longest.inMilliseconds],
        );
      }
    });
    return id;
  }

  /// Null for a track from before there was a choice.
  (Duration, double, Duration)? pace(int track) {
    final r = _db.select('SELECT * FROM track_paces WHERE track = ?', [track]);
    if (r.isEmpty) return null;
    Duration time(String name) => Duration(milliseconds: r.first[name] as int);
    return (time('every'), r.first['metres'] as double, time('longest'));
  }

  /// Adds [points] and says how the recording stands, both or nothing.
  /// With [ended] it is finished.
  void save(
    int track, {
    List<TrackPoint> points = const [],
    required double metres,
    required Duration time,
    required DateTime seen,
    required bool paused,
    DateTime? ended,
  }) => _db.together(() {
    insert(_db, track, points);
    _db.execute(
      'UPDATE tracks SET metres = ?, millis = ?, seen = ?, paused = ?, '
      'ended = ? WHERE id = ?',
      [
        metres,
        time.inMilliseconds,
        seen.millisecondsSinceEpoch,
        paused ? 1 : 0,
        ended?.millisecondsSinceEpoch,
        track,
      ],
    );
    if (ended != null) _notes.changed(SyncNotes.track, track);
  });

  static void insert(Database db, int track, List<TrackPoint> points) {
    for (final p in points) {
      db.execute(
        'INSERT INTO track_points '
        '(track, part, time, lat, lon, accuracy, height, sea_height) '
        'VALUES (?,?,?,?,?,?,?,?)',
        [
          track,
          p.part,
          p.time.millisecondsSinceEpoch,
          p.lat,
          p.lon,
          p.accuracy,
          p.height,
          p.seaHeight,
        ],
      );
    }
  }

  void rename(int track, String name) => _db.together(() {
    _db.execute('UPDATE tracks SET name = ? WHERE id = ?', [name, track]);
    if (_db.updatedRows > 0) _notes.changed(SyncNotes.track, track);
  });

  void delete(int track) => _db.together(() {
    _db
      ..execute('DELETE FROM track_points WHERE track = ?', [track])
      ..execute('DELETE FROM track_paces WHERE track = ?', [track])
      ..execute('DELETE FROM tracks WHERE id = ?', [track]);
    _notes.deleted(SyncNotes.track, track);
  });

  /// In the order they were recorded.
  List<TrackPoint> points(int track) => _read(track, -1, 0);

  /// One piece for Karida Cloud, from 0.
  List<TrackPoint> piece(int track, int piece) =>
      _read(track, pieceSize, piece * pieceSize);

  List<TrackPoint> _read(int track, int limit, int from) => [
    for (final r in _db.select(
      'SELECT * FROM track_points WHERE track = ? ORDER BY id LIMIT ? OFFSET ?',
      [track, limit, from],
    ))
      TrackPoint(
        part: r['part'] as int,
        time: _time(r['time']),
        lat: r['lat'] as double,
        lon: r['lon'] as double,
        accuracy: r['accuracy'] as double,
        height: r['height'] as double?,
        seaHeight: r['sea_height'] as double?,
      ),
  ];
}
