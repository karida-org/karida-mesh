import 'package:sqlite3/sqlite3.dart';

import 'sync_ids.dart';

/// Which own waypoints and finished tracks have changed since Karida Cloud
/// last confirmed them. Written together with the change itself, also while
/// the backup is off: otherwise something deleted meanwhile would come back.
/// Nothing here is sent by itself.
class SyncNotes {
  SyncNotes(this._db);
  final Database _db;

  /// Something here is waiting now. Called in the middle of the change, so
  /// what it starts has to come later.
  void Function()? onChange;

  static const waypoint = 'waypoint', track = 'track';

  /// `local`: the number on this phone, null if it is deleted here.
  /// `mark`: the version that Cloud has, as far as we know.
  /// `waiting`: 1 if there is a change that is not in `sending`.
  /// `sending`: the change that was sent, until the answer comes.
  /// `again`: to compare after Cloud was restored. 1: nothing was changed
  /// here, 2: something was. `seen` and `seen_restore`: up to which number,
  /// and under which restore id, this phone knew what Cloud had before.
  /// `behind`: 1 if Cloud has a newer one that we have not taken yet.
  /// `piece`: the next piece of the points to send, null if none is missing.
  ///
  /// `tracks.loading`: how many points a track from another phone will have,
  /// 0 when all are here. With `again` its points wait until Cloud has it
  /// again: a part of a track is never sent as a whole one.
  static const tables = '''
    CREATE TABLE sync_items (
      kind TEXT NOT NULL,
      id TEXT NOT NULL,
      local INTEGER,
      mark TEXT,
      waiting INTEGER NOT NULL DEFAULT 1,
      change TEXT,
      sending TEXT,
      again INTEGER NOT NULL DEFAULT 0,
      seen INTEGER NOT NULL DEFAULT 0,
      seen_restore TEXT,
      behind INTEGER NOT NULL DEFAULT 0,
      piece INTEGER,
      PRIMARY KEY (kind, id)
    );
    CREATE UNIQUE INDEX sync_items_local
      ON sync_items (kind, local) WHERE local IS NOT NULL;
    CREATE TABLE sync_state (
      one INTEGER PRIMARY KEY CHECK (one = 1),
      account TEXT NOT NULL,
      backup TEXT NOT NULL,
      restore TEXT NOT NULL,
      last INTEGER NOT NULL DEFAULT 0,
      saved INTEGER,
      is_on INTEGER NOT NULL DEFAULT 1
    );
    ALTER TABLE waypoints ADD COLUMN arrived INTEGER NOT NULL DEFAULT 0;
    ALTER TABLE tracks ADD COLUMN loading INTEGER NOT NULL DEFAULT 0;
  ''';

  /// Ids for everything from before there was a backup.
  void addAll() {
    void add(String kind, String sql) {
      for (final r in _db.select(sql)) {
        final [local, time, ...] = r.values;
        _insert(kind, SyncIds.of('$kind/$local/$time'), local! as int);
      }
    }

    add(waypoint, 'SELECT id, made FROM waypoints ORDER BY id');
    add(
      track,
      'SELECT id, started FROM tracks WHERE ended IS NOT NULL ORDER BY id',
    );
  }

  void _insert(String kind, String id, int local) => _db.execute(
    'INSERT INTO sync_items (kind, id, local) VALUES (?,?,?)',
    [kind, id, local],
  );

  /// It is new, or was changed here.
  void changed(String kind, int local) {
    _db.execute(
      'UPDATE sync_items SET waiting = 1, again = min(again * 2, 2) '
      'WHERE kind = ? AND local = ?',
      [kind, local],
    );
    if (_db.updatedRows == 0) _insert(kind, SyncIds.random(), local);
    onChange?.call();
  }

  /// The person deleted it here.
  void deleted(String kind, int local) {
    // Cloud never heard of it.
    _db.execute(
      'DELETE FROM sync_items WHERE kind = ? AND local = ? '
      'AND mark IS NULL AND sending IS NULL',
      [kind, local],
    );
    _db.execute(
      'UPDATE sync_items SET local = NULL, waiting = 1, piece = NULL, '
      'again = min(again * 2, 2) '
      'WHERE kind = ? AND local = ?',
      [kind, local],
    );
    onChange?.call();
  }
}
