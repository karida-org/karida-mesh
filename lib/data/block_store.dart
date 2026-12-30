import 'package:sqlite3/sqlite3.dart';

/// The people the user has blocked, in the database of the phone. Only here:
/// the radio does not know about it.
class BlockStore {
  BlockStore(this._db);
  final Database _db;

  /// With the name, because the device forgets people.
  static const table = '''
    CREATE TABLE blocked (num INTEGER PRIMARY KEY, name TEXT NOT NULL);
  ''';

  /// For a query on the messages: not from somebody blocked. Our own always.
  static const notBlocked =
      '(delivery IS NOT NULL OR sender NOT IN (SELECT num FROM blocked))';

  /// Number and name of each, by name.
  Map<int, String> all() => {
    for (final r in _db.select('SELECT * FROM blocked ORDER BY name, num'))
      r['num'] as int: r['name'] as String,
  };

  bool has(int num) =>
      _db.select('SELECT 1 FROM blocked WHERE num = ?', [num]).isNotEmpty;

  void add(int num, String name) => _db.execute(
    'INSERT OR REPLACE INTO blocked (num, name) VALUES (?,?)',
    [num, name],
  );

  void remove(int num) =>
      _db.execute('DELETE FROM blocked WHERE num = ?', [num]);
}
