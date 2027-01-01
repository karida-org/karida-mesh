import 'package:sqlite3/sqlite3.dart';

import 'plan.dart';
import 'together.dart';

/// The plans of the person who is signed in, so that they open without a
/// signal. Only copies: they are changed in Karida Cloud.
class PlanStore {
  PlanStore(this._db);
  final Database _db;

  static const tables = '''
    CREATE TABLE plans (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      note TEXT NOT NULL,
      day TEXT,
      revision INTEGER NOT NULL,
      content TEXT NOT NULL
    );
    CREATE TABLE plan_state (
      one INTEGER PRIMARY KEY CHECK (one = 1),
      account TEXT NOT NULL,
      checked INTEGER
    );
    CREATE TABLE plan_points (
      number INTEGER PRIMARY KEY AUTOINCREMENT,
      plan TEXT NOT NULL,
      point TEXT NOT NULL,
      UNIQUE (plan, point)
    );
  ''';

  Row? get _state => _db.select('SELECT * FROM plan_state').firstOrNull;

  /// Whose plans these are. Null: none.
  String? get account => _state?['account'] as String?;

  /// When all of them were as in Karida Cloud the last time.
  DateTime? get checked => switch (_state?['checked']) {
    final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
    _ => null,
  };

  Map<String, int> get revisions => {
    for (final r in _db.select('SELECT id, revision FROM plans'))
      r['id'] as String: r['revision'] as int,
  };

  Plan? read(String id) => switch (_db.select(
    'SELECT * FROM plans WHERE id = ?',
    [id],
  ).firstOrNull) {
    null => null,
    final r => Plan(
      id: r['id'] as String,
      name: r['name'] as String,
      note: r['note'] as String,
      day: r['day'] as String?,
      revision: r['revision'] as int,
      content: r['content'] as String,
    ),
  };

  /// From now on for [account]. Those of somebody else go.
  void begin(String account) => _db.together(() {
    if (this.account == account) return;
    clear();
    _db.execute('INSERT INTO plan_state (one, account) VALUES (1, ?)', [
      account,
    ]);
  });

  void put(List<Plan> plans) => _db.together(() {
    for (final p in plans) {
      _db.execute('INSERT OR REPLACE INTO plans VALUES (?,?,?,?,?,?)', [
        p.id,
        p.name,
        p.note,
        p.day,
        p.revision,
        p.content,
      ]);
    }
  });

  /// These are all there are in Karida Cloud.
  void finish(Set<String> ids, DateTime checked) => _db.together(() {
    for (final id in revisions.keys) {
      if (!ids.contains(id)) {
        _db.execute('DELETE FROM plans WHERE id = ?', [id]);
      }
    }
    _db.execute('UPDATE plan_state SET checked = ?', [
      checked.millisecondsSinceEpoch,
    ]);
  });

  void clear() => _db.together(() {
    _db.execute('''
      DELETE FROM plans;
      DELETE FROM plan_state;
      DELETE FROM plan_points WHERE number NOT IN
        (SELECT -own FROM team_waypoints WHERE own < 0);
    ''');
  });

  // Points that were sent to a team. There they are waypoints of this phone,
  // see `TeamWaypoint.own`, with a number below 0. So a point that is sent
  // again replaces what the team has.

  Map<({String plan, String point}), int> get numbers => {
    for (final r in _db.select('SELECT * FROM plan_points'))
      (plan: r['plan'] as String, point: r['point'] as String):
          -(r['number'] as int),
  };

  int number(String plan, String point) {
    _db.execute(
      'INSERT OR IGNORE INTO plan_points (plan, point) VALUES (?,?)',
      [plan, point],
    );
    return -(_db.select(
          'SELECT number FROM plan_points WHERE plan = ? AND point = ?',
          [plan, point],
        ).first['number']
        as int);
  }
}
