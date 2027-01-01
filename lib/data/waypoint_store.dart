import 'package:sqlite3/sqlite3.dart';

import 'sync/sync_notes.dart';
import 'together.dart';
import 'waypoint.dart';

/// The waypoints in the database of the phone.
class WaypointStore {
  WaypointStore(this._db, this._notes);
  final Database _db;
  final SyncNotes _notes;

  static const table = '''
    CREATE TABLE waypoints (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      lat REAL NOT NULL,
      lon REAL NOT NULL,
      name TEXT NOT NULL,
      kind TEXT NOT NULL,
      note TEXT NOT NULL,
      made INTEGER NOT NULL
    );
  ''';

  static Waypoint _waypoint(Row r) => Waypoint(
    id: r['id'] as int,
    lat: r['lat'] as double,
    lon: r['lon'] as double,
    name: r['name'] as String,
    kind: _kind(r['kind'] as String) ?? WaypointKind.place,
    note: r['note'] as String,
    made: DateTime.fromMillisecondsSinceEpoch(r['made'] as int),
    arrived: r['arrived'] as int,
  );

  /// Null for an icon that only a newer app knows.
  static WaypointKind? _kind(String name) =>
      WaypointKind.values.asNameMap()[name];

  /// The newest first. By time, because the numbers differ between phones.
  List<Waypoint> all() => [
    for (final r in _db.select(
      'SELECT * FROM waypoints ORDER BY made DESC, id DESC',
    ))
      _waypoint(r),
  ];

  /// Adds it, or replaces the one with the same id. Returns the id.
  ///
  /// If that one was deleted or changed on another phone since [w] was read,
  /// [w] becomes a waypoint of its own, and nothing is lost.
  int save(Waypoint w) => _db.together(() {
    final old = w.id == 0
        ? null
        : _db.select('SELECT * FROM waypoints WHERE id = ?', [
            w.id,
          ]).firstOrNull;
    if (old == null) return _add(w, w.name);
    final now = _waypoint(old);
    if (now.arrived != w.arrived) {
      return _same(now, w) ? w.id : _add(w, copyName(w.name));
    }
    // An unknown icon is shown as a place, and stays as it is.
    final kind = w.kind == WaypointKind.place && _kind(old['kind']) == null
        ? old['kind'] as String
        : w.kind.name;
    _db.execute(
      'UPDATE waypoints SET lat = ?, lon = ?, name = ?, kind = ?, note = ? '
      'WHERE id = ?',
      [w.lat, w.lon, w.name, kind, w.note, w.id],
    );
    _notes.changed(SyncNotes.waypoint, w.id);
    return w.id;
  });

  int _add(Waypoint w, String name) {
    _db.execute(
      'INSERT INTO waypoints (lat, lon, name, kind, note, made) '
      'VALUES (?,?,?,?,?,?)',
      [w.lat, w.lon, name, w.kind.name, w.note, w.made.millisecondsSinceEpoch],
    );
    final id = _db.lastInsertRowId;
    _notes.changed(SyncNotes.waypoint, id);
    return id;
  }

  static bool _same(Waypoint a, Waypoint b) =>
      (a.lat, a.lon, a.name, a.kind, a.note) ==
      (b.lat, b.lon, b.name, b.kind, b.note);

  void delete(int id) => _db.together(() {
    _db.execute('DELETE FROM waypoints WHERE id = ?', [id]);
    _notes.deleted(SyncNotes.waypoint, id);
  });

  /// "Car" becomes "Car (2)", and that "Car (3)". Without a name it stays
  /// empty: then the word of the icon is shown.
  static String copyName(String name) {
    if (name.isEmpty) return name;
    final m = RegExp(r'^(.*) \((\d{1,3})\)$', dotAll: true).firstMatch(name);
    return m == null ? '$name (2)' : '${m[1]} (${int.parse(m[2]!) + 1})';
  }
}
