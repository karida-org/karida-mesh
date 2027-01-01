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

  static const addOwn = '''
    ALTER TABLE team_waypoints ADD COLUMN own INTEGER;
    ALTER TABLE team_waypoints ADD COLUMN ending INTEGER NOT NULL DEFAULT 0;
  ''';

  /// Those that have not ended, the newest first. Not from blocked people, and
  /// not more than a map can show.
  List<TeamWaypoint> all(String talk) {
    final now = DateTime.now();
    return [
      for (final r in _db.select(
        'SELECT * FROM team_waypoints WHERE talk = ? '
        'AND sender NOT IN (SELECT num FROM blocked) AND ending = 0 '
        'ORDER BY time DESC, id LIMIT 200',
        [talk],
      ))
        if (_waypoint(r) case final w when !w.isOver(now)) w,
    ];
  }

  /// Ours in all teams that have not ended.
  List<TeamWaypoint> sent() {
    final now = DateTime.now();
    return [
      for (final r in _db.select(
        'SELECT * FROM team_waypoints WHERE own IS NOT NULL AND ending = 0 '
        'ORDER BY time DESC',
      ))
        if (_waypoint(r) case final w when !w.isOver(now)) w,
    ];
  }

  /// Deleted for the team, but nobody was heard yet. Kept until then, so that
  /// it can be sent again. Nothing else shows it.
  void setEnding(TeamWaypoint w, {required bool ending}) => _db.execute(
    'UPDATE team_waypoints SET ending = ? WHERE talk = ? AND id = ?',
    [ending ? 1 : 0, w.talk, w.id],
  );

  bool isEnding(TeamWaypoint w) => _db.select(
    'SELECT 1 FROM team_waypoints WHERE talk = ? AND id = ? AND ending = 1',
    [w.talk, w.id],
  ).isNotEmpty;

  /// The first one this device still has to delete for the team.
  TeamWaypoint? ending(String talk, int from) {
    _dropOld();
    return _db
        .select(
          'SELECT * FROM team_waypoints '
          'WHERE ending = 1 AND talk = ? AND sender = ?',
          [talk, from],
        )
        .map(_waypoint)
        .firstOrNull;
  }

  /// It was deleted for its team.
  void remove(TeamWaypoint w) => _db.execute(
    'DELETE FROM team_waypoints WHERE talk = ? AND id = ?',
    [w.talk, w.id],
  );

  /// The user has deleted this one of ours only on the phone.
  void forget(int own) => _db.execute(
    'DELETE FROM team_waypoints WHERE own = ? AND ending = 0',
    [own],
  );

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
    // Ours is as it is on this phone. Another device of the user can bring it
    // back to us later.
    if (old?.own != null) return null;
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
    final hidden = old?.hidden ?? false;
    _put(next, time: same ? old.time : time, hidden: hidden);
    return same || hidden ? null : next;
  }

  /// Keeps one of ours.
  void save(TeamWaypoint w) => _put(w, time: w.time, hidden: false);

  void _put(TeamWaypoint w, {required DateTime time, required bool hidden}) =>
      _db.execute(
        'INSERT OR REPLACE INTO team_waypoints '
        'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,0)',
        [
          w.talk,
          w.id,
          w.lat,
          w.lon,
          w.name,
          w.note,
          w.kind.name,
          w.from,
          time.millisecondsSinceEpoch,
          w.lockedTo,
          w.until?.millisecondsSinceEpoch,
          hidden ? 1 : 0,
          w.own,
        ],
      );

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
    own: r['own'] as int?,
  );
}
