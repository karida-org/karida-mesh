import 'package:sqlite3/sqlite3.dart';

import '../proto/meshtastic/mesh.pb.dart' as mesh;
import 'team_waypoint.dart';
import 'waypoint.dart';

/// The waypoints of the teams. The device remembers only the last one, so the
/// phone has to keep them.
class TeamWaypointStore {
  TeamWaypointStore(this._db);
  final Database _db;

  static const table = '''
    CREATE TABLE team_waypoints (
      talk TEXT NOT NULL,
      id INTEGER NOT NULL,
      lat REAL NOT NULL,
      lon REAL NOT NULL,
      name TEXT NOT NULL,
      note TEXT NOT NULL,
      kind TEXT NOT NULL,
      sender INTEGER NOT NULL,
      time INTEGER NOT NULL,
      locked_to INTEGER NOT NULL,
      until INTEGER,
      hidden INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (talk, id)
    );
    CREATE TABLE waypoint_packets (
      sender INTEGER NOT NULL,
      packet_id INTEGER NOT NULL,
      time INTEGER NOT NULL,
      PRIMARY KEY (sender, packet_id)
    );
  ''';

  /// Those that have not ended, the newest first. Not from blocked people, and
  /// not more than a map can show.
  List<TeamWaypoint> all(String talk) {
    final now = DateTime.now();
    return [
      for (final r in _db.select(
        'SELECT * FROM team_waypoints WHERE talk = ? '
        'AND sender NOT IN (SELECT num FROM blocked) '
        'ORDER BY time DESC, id LIMIT 200',
        [talk],
      ))
        if (_waypoint(r) case final w when !w.isOver(now)) w,
    ];
  }

  TeamWaypoint? _find(String talk, int id) => _db
      .select('SELECT * FROM team_waypoints WHERE talk = ? AND id = ?', [
        talk,
        id,
      ])
      .map(_waypoint)
      .firstOrNull;

  /// False if this packet was here before. An old one that comes once more
  /// must not undo a later change.
  bool isNew({required int from, required int packetId}) {
    if (packetId == 0) return true;
    final now = DateTime.now();
    _db
      ..execute('DELETE FROM waypoint_packets WHERE time < ?', [
        now.subtract(const Duration(days: 7)).millisecondsSinceEpoch,
      ])
      ..execute('INSERT OR IGNORE INTO waypoint_packets VALUES (?,?,?)', [
        from,
        packetId,
        now.millisecondsSinceEpoch,
      ]);
    return _db.updatedRows > 0;
  }

  /// Takes over what [from] sent. Returns the waypoint if there is something
  /// new to see.
  TeamWaypoint? receive(
    mesh.Waypoint w, {
    required String talk,
    required int from,
    required DateTime time,
  }) {
    if (w.id == 0) return null;
    _dropOld();
    final old = _find(talk, w.id);
    // A rule that the apps follow. The radio itself does not check it.
    final owner = old?.lockedTo ?? 0;
    if (owner != 0 && owner != from) return null;
    if (w.lockedTo != 0 && w.lockedTo != from) return null;
    // Somebody blocked cannot change what others have set.
    if (old != null && old.from != from && _blocked(from)) return null;
    final end = TeamWaypoint.endOf(w);
    if (end != null && !end.isAfter(DateTime.now())) {
      // An end in the past means: delete it for everybody.
      _db.execute('DELETE FROM team_waypoints WHERE talk = ? AND id = ?', [
        talk,
        w.id,
      ]);
      return null;
    }
    final next = TeamWaypoint.of(w, talk: talk, from: from, time: time);
    if (next == null) return null;
    final same =
        old != null &&
        (old.lat, old.lon, old.name, old.note, old.kind) ==
            (next.lat, next.lon, next.name, next.note, next.kind);
    _db.execute(
      'INSERT OR REPLACE INTO team_waypoints '
      'VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
      [
        talk,
        next.id,
        next.lat,
        next.lon,
        next.name,
        next.note,
        next.kind.name,
        next.from,
        (same ? old.time : time).millisecondsSinceEpoch,
        next.lockedTo,
        next.until?.millisecondsSinceEpoch,
        (old?.hidden ?? false) ? 1 : 0,
      ],
    );
    return same || (old?.hidden ?? false) ? null : next;
  }

  void hide(TeamWaypoint w, {required bool hidden}) => _db.execute(
    'UPDATE team_waypoints SET hidden = ? WHERE talk = ? AND id = ?',
    [hidden ? 1 : 0, w.talk, w.id],
  );

  bool _blocked(int num) =>
      _db.select('SELECT 1 FROM blocked WHERE num = ?', [num]).isNotEmpty;

  void _dropOld() => _db.execute(
    'DELETE FROM team_waypoints WHERE until <= ?',
    [DateTime.now().millisecondsSinceEpoch],
  );

  static TeamWaypoint _waypoint(Row r) => TeamWaypoint(
    talk: r['talk'] as String,
    id: r['id'] as int,
    lat: r['lat'] as double,
    lon: r['lon'] as double,
    name: r['name'] as String,
    note: r['note'] as String,
    kind: WaypointKind.values.asNameMap()[r['kind']] ?? WaypointKind.place,
    from: r['sender'] as int,
    time: DateTime.fromMillisecondsSinceEpoch(r['time'] as int),
    lockedTo: r['locked_to'] as int,
    until: r['until'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(r['until'] as int),
    hidden: r['hidden'] == 1,
  );
}
