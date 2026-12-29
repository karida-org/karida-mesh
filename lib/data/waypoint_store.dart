import 'package:sqlite3/sqlite3.dart';

import 'waypoint.dart';

/// The waypoints in the database of the phone.
class WaypointStore {
  WaypointStore(this._db);
  final Database _db;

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

  /// The newest first.
  List<Waypoint> all() => [
    for (final r in _db.select('SELECT * FROM waypoints ORDER BY id DESC'))
      Waypoint(
        id: r['id'] as int,
        lat: r['lat'] as double,
        lon: r['lon'] as double,
        name: r['name'] as String,
        kind: WaypointKind.values.asNameMap()[r['kind']] ?? WaypointKind.place,
        note: r['note'] as String,
        made: DateTime.fromMillisecondsSinceEpoch(r['made'] as int),
      ),
  ];

  /// Adds it, or replaces the one with the same id. Returns the id.
  int save(Waypoint w) {
    final values = [w.lat, w.lon, w.name, w.kind.name, w.note];
    if (w.id != 0) {
      _db.execute(
        'UPDATE waypoints SET lat = ?, lon = ?, name = ?, kind = ?, note = ? '
        'WHERE id = ?',
        [...values, w.id],
      );
      return w.id;
    }
    _db.execute(
      'INSERT INTO waypoints (lat, lon, name, kind, note, made) '
      'VALUES (?,?,?,?,?,?)',
      [...values, w.made.millisecondsSinceEpoch],
    );
    return _db.lastInsertRowId;
  }

  void delete(int id) =>
      _db.execute('DELETE FROM waypoints WHERE id = ?', [id]);
}
