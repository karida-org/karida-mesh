import 'package:sqlite3/sqlite3.dart';

/// Whether the user has agreed to the rules for messages.
class RulesStore {
  RulesStore(this._db);
  final Database _db;

  /// Raise it when the rules change, so that the app asks again.
  static const version = 1;

  static const table = '''
    CREATE TABLE rules (version INTEGER PRIMARY KEY, time INTEGER NOT NULL);
  ''';

  bool get accepted =>
      _db.select('SELECT 1 FROM rules WHERE version = ?', [version]).isNotEmpty;

  void accept() => _db.execute(
    'INSERT OR IGNORE INTO rules (version, time) VALUES (?,?)',
    [version, DateTime.now().millisecondsSinceEpoch],
  );
}
