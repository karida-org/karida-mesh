import 'package:sqlite3/sqlite3.dart';

extension Together on Database {
  /// All of [work], or nothing. Can be used inside another one.
  T together<T>(T Function() work) {
    if (!autocommit) return work();
    execute('BEGIN');
    try {
      final result = work();
      execute('COMMIT');
      return result;
    } catch (_) {
      // A full disk can already have ended it.
      if (!autocommit) execute('ROLLBACK');
      rethrow;
    }
  }
}
