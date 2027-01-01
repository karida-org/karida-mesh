import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import '../waypoint_store.dart';
import 'sync_notes.dart';
import 'sync_server.dart';

/// Waypoints and tracks as Karida Cloud stores them. Writes past the stores,
/// because what comes from Cloud must not count as a change made here.
class SyncContent {
  SyncContent(this._db);
  final Database _db;

  Json read(String kind, int local) {
    if (kind == SyncNotes.waypoint) {
      final r = _db.select('SELECT * FROM waypoints WHERE id = ?', [
        local,
      ]).first;
      return {
        'lat': r['lat'],
        'lon': r['lon'],
        'name': clean(r['name'] as String, 200),
        'note': clean(r['note'] as String, 2000),
        'icon': r['kind'],
        'made': r['made'],
      };
    }
    final r = _db.select(
      'SELECT *, (SELECT count(*) FROM track_points p WHERE p.track = t.id) '
      'AS points FROM tracks t WHERE id = ?',
      [local],
    ).first;
    return {
      for (final name in const [
        'name',
        'started',
        'ended',
        'metres',
        'millis',
        'points',
      ])
        name: name == 'name' ? clean(r[name] as String, 200) : r[name],
    };
  }

  /// Returns the number on this phone.
  int add(String kind, Json d) {
    if (kind == SyncNotes.waypoint) {
      _db.execute(
        'INSERT INTO waypoints (lat, lon, name, note, kind, made) '
        'VALUES (?,?,?,?,?,?)',
        [..._values(d), d['made']],
      );
    } else {
      _db.execute(
        'INSERT INTO tracks (name, started, ended, seen, metres, millis, '
        'loading) VALUES (?1,?2,?3,?3,?4,?5,?6)',
        [
          d['name'],
          d['started'],
          d['ended'],
          _double(d['metres']),
          d['millis'],
          d['points'],
        ],
      );
    }
    return _db.lastInsertRowId;
  }

  void change(String kind, int local, Json d) => kind == SyncNotes.waypoint
      ? _db.execute(
          'UPDATE waypoints SET lat = ?, lon = ?, name = ?, note = ?, '
          'kind = ?, arrived = arrived + 1 WHERE id = ?',
          [..._values(d), local],
        )
      : _db.execute('UPDATE tracks SET name = ? WHERE id = ?', [
          d['name'],
          local,
        ]);

  void remove(String kind, int local) {
    if (kind == SyncNotes.waypoint) {
      _db.execute('DELETE FROM waypoints WHERE id = ?', [local]);
      return;
    }
    _db
      ..execute('DELETE FROM track_points WHERE track = ?', [local])
      ..execute('DELETE FROM track_paces WHERE track = ?', [local])
      ..execute('DELETE FROM tracks WHERE id = ?', [local]);
  }

  static List<Object?> _values(Json d) => [
    _double(d['lat']),
    _double(d['lon']),
    d['name'],
    d['note'],
    d['icon'],
  ];

  /// Without what the database of Cloud cannot store: the sign 0 and half
  /// characters. One of them would stop all other changes too. And not longer
  /// than it takes there.
  static String clean(String text, int longest) => String.fromCharCodes(
    utf8
        .decode(utf8.encode(text))
        .runes
        .where((sign) => sign != 0)
        .take(longest),
  );

  /// 35.0 can come back as 35.
  static double _double(Object? n) => (n! as num).toDouble();

  /// The same waypoint, for a person.
  static bool same(Json a, Json b) => const [
    'lat',
    'lon',
    'name',
    'note',
    'icon',
  ].every((name) => a[name] == b[name]);

  static String copyName(String name) => WaypointStore.copyName(name);
}
