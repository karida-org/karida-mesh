import 'package:sqlite3/sqlite3.dart';

import '../together.dart';

/// What the person has chosen about saving in Karida Cloud.
class BackupChoice {
  const BackupChoice({
    required this.account,
    required this.other,
    required this.shown,
    required this.decided,
    required this.isOn,
    required this.deleted,
  });
  final String account;

  /// What is on this phone may belong to somebody else, who was signed in here
  /// before. Then nothing is switched on without asking.
  final bool other;

  /// The page with the question was on the screen.
  final bool shown;

  /// Before this, nothing is sent.
  final bool decided;
  final bool isOn;

  /// It was switched off because the backup was deleted in Karida Cloud.
  final bool deleted;
}

/// Kept in the database with the waypoints, for the last person signed in.
class BackupChoiceStore {
  BackupChoiceStore(this._db);
  final Database _db;

  static const table = '''
    CREATE TABLE backup_choice (
      one INTEGER PRIMARY KEY CHECK (one = 1),
      account TEXT NOT NULL,
      other INTEGER NOT NULL,
      shown INTEGER NOT NULL DEFAULT 0,
      decided INTEGER NOT NULL DEFAULT 0,
      is_on INTEGER NOT NULL DEFAULT 0,
      deleted INTEGER NOT NULL DEFAULT 0
    );
  ''';

  BackupChoice? get now {
    final r = _db.select('SELECT * FROM backup_choice').firstOrNull;
    return r == null
        ? null
        : BackupChoice(
            account: r['account'] as String,
            other: r['other'] == 1,
            shown: r['shown'] == 1,
            decided: r['decided'] == 1,
            isOn: r['is_on'] == 1,
            deleted: r['deleted'] == 1,
          );
  }

  /// [account] is signed in. Somebody else than before has to choose anew.
  void meet(String account) => _db.together(() {
    final before = now?.account;
    if (before == account) return;
    _db.execute(
      'INSERT OR REPLACE INTO backup_choice (one, account, other) '
      'VALUES (1,?,?)',
      [account, before == null ? 0 : 1],
    );
  });

  void show() => _db.execute('UPDATE backup_choice SET shown = 1');

  /// Switched on, all that is on this phone belongs to this person.
  void choose({required bool on}) => _db.execute(
    'UPDATE backup_choice SET decided = 1, shown = 1, is_on = ?1, '
    'deleted = 0, other = CASE WHEN ?1 = 1 THEN 0 ELSE other END',
    [on ? 1 : 0],
  );

  /// The backup does not exist any more, so this phone must not fill a new one
  /// by itself. [here]: it was deleted from this phone.
  void end({bool here = false}) => _db.execute(
    'UPDATE backup_choice SET is_on = 0, deleted = ?',
    [here ? 0 : 1],
  );
}
