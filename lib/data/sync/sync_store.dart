import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import '../together.dart';
import '../track.dart';
import '../track_store.dart';
import 'sync_content.dart';
import 'sync_ids.dart';
import 'sync_merge.dart';
import 'sync_notes.dart';
import 'sync_server.dart';

/// The backup this phone belongs to.
class SyncState {
  const SyncState({
    required this.account,
    required this.ids,
    required this.last,
    required this.saved,
    required this.isOn,
  });
  final String account;
  final Backup ids;

  /// The number of the last change we have from Cloud.
  final int last;

  /// When everything was saved last. Null: not yet.
  final DateTime? saved;
  final bool isOn;
}

/// A piece of the points of a track, to send or to get.
typedef Piece = ({String id, int local, int piece});

/// What is still to send to Karida Cloud, and what came from there. What a
/// method has written is on the disk when it returns, all of it or nothing.
class SyncStore {
  SyncStore(this._db) : _content = SyncContent(_db);
  final Database _db;
  final SyncContent _content;

  SyncState? get state {
    final r = _db.select('SELECT * FROM sync_state').firstOrNull;
    return r == null
        ? null
        : SyncState(
            account: r['account'] as String,
            ids: (
              backup: r['backup'] as String,
              restore: r['restore'] as String,
            ),
            last: r['last'] as int,
            saved: switch (r['saved']) {
              final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
              _ => null,
            },
            isOn: r['is_on'] == 1,
          );
  }

  /// False if something happened meanwhile that makes an answer useless.
  bool isStill(SyncState before) {
    final now = state;
    return now != null &&
        now.isOn &&
        now.account == before.account &&
        now.ids == before.ids;
  }

  /// How many waypoints and tracks are not saved yet.
  int get waiting =>
      _db
              .select(
                'SELECT count(*) AS n FROM sync_items WHERE waiting = 1 '
                'OR sending IS NOT NULL OR piece IS NOT NULL',
              )
              .first['n']
          as int;

  /// The person switched it on. Another account or a new backup starts from
  /// the beginning, the same one goes on.
  void switchOn(String account, Backup ids) => _db.together(() {
    final now = state;
    if (now?.account != account || now?.ids.backup != ids.backup) {
      startOver();
      _db.execute(
        'INSERT INTO sync_state (one, account, backup, restore) '
        'VALUES (1,?,?,?)',
        [account, ids.backup, ids.restore],
      );
      return;
    }
    _db.execute('UPDATE sync_state SET is_on = 1');
    if (now!.ids.restore != ids.restore) compareAgain(ids.restore);
  });

  /// Everything stays, here and in Cloud.
  void switchOff() => _db.execute('UPDATE sync_state SET is_on = 0');

  /// Forgets the backup. Everything on this phone counts as new again.
  void startOver() => _db.together(() {
    _db
      ..execute('DELETE FROM sync_state')
      ..execute('DELETE FROM sync_items WHERE local IS NULL')
      ..execute(
        'UPDATE sync_items SET mark = NULL, waiting = 1, change = NULL, '
        'sending = NULL, again = 0, piece = NULL',
      );
    // The rest of their points will never come. What is here is kept.
    for (final r in _db.select('SELECT id FROM tracks WHERE loading > 0')) {
      if (_points(r['id'] as int) == 0) {
        _db.execute('DELETE FROM sync_items WHERE kind = ? AND local = ?', [
          SyncNotes.track,
          r['id'],
        ]);
        _content.remove(SyncNotes.track, r['id'] as int);
      }
    }
    _db.execute('UPDATE tracks SET loading = 0');
  });

  /// Cloud was restored from a copy: compare everything, and repeat what was
  /// deleted here. What was on its way is part of that.
  void compareAgain(String restore) => _db.together(() {
    _db
      ..execute('UPDATE sync_state SET restore = ?, last = 0', [restore])
      ..execute(
        'UPDATE sync_items SET again = CASE WHEN again = 1 THEN 1 '
        'WHEN waiting = 1 OR sending IS NOT NULL THEN 2 ELSE 1 END, '
        'waiting = 1, change = NULL, sending = NULL, piece = NULL',
      );
  });

  void saved(DateTime at) => _db.execute('UPDATE sync_state SET saved = ?', [
    at.millisecondsSinceEpoch,
  ]);

  // To Cloud

  /// Up to 100 changes to send. They stay exactly like this until [answered],
  /// also if the app is closed: if an answer got lost, Cloud knows them again.
  List<Json> freeze({Set<String> without = const {}}) => _db.together(() {
    final found = <Json>[];
    for (final r in _db.select(
      'SELECT * FROM sync_items WHERE waiting = 1 OR sending IS NOT NULL '
      'ORDER BY rowid',
    )) {
      final id = r['id'] as String;
      if (without.contains(id)) continue;
      if (r['sending'] case final String text) {
        found.add(jsonDecode(text) as Json);
      } else {
        final kind = r['kind'] as String;
        final local = r['local'] as int?;
        final change = <String, Object?>{
          'change': SyncIds.random(),
          'kind': kind,
          'id': id,
          'mark': r['mark'],
          'op': local == null ? 'delete' : 'put',
          'repeat': r['again'] != 0,
          if (local != null) 'data': _content.read(kind, local),
        };
        _db.execute(
          'UPDATE sync_items SET waiting = 0, change = ?, sending = ? '
          'WHERE kind = ? AND id = ?',
          [change['change'], jsonEncode(change), kind, id],
        );
        found.add(change);
      }
      if (found.length == 100) break;
    }
    return found;
  });

  void answered(
    List<Json> changes,
    List<Json> answers, {
    required void Function(String id) onRefused,
  }) => _db.together(() {
    for (final (i, change) in changes.indexed) {
      final answer = answers[i];
      final item = _find(change['kind']! as String, change['id']! as String);
      if (item == null || item.change != change['change']) continue;
      switch (answer['result']) {
        case 'saved':
          _set(item, mark: answer['mark']! as String, waiting: item.waiting);
          if (change['op'] == 'put' && item.local != null) {
            setPiece(item.id, answer['next'] as int?);
          }
        case 'conflict':
          _merge(item, answer['current']! as Json);
        default:
          // Stays waiting, with what is newest here.
          _set(item, mark: item.mark, waiting: true, again: item.again);
          onRefused(item.id);
      }
    }
  });

  void _merge(_Item item, Json cloud) {
    final mark = cloud['mark']! as String;
    final there = cloud['deleted'] != true;
    final data = there ? cloud['data']! as Json : null;
    final ours = item.local == null
        ? null
        : _content.read(item.kind, item.local!);
    final what = item.kind == SyncNotes.track
        ? mergeTrack(
            here: ours != null,
            there: there,
            known: item.mark != null,
            edited: item.waiting,
          )
        : mergeWaypoint(
            here: ours != null,
            there: there,
            edited: item.again != 1,
            same: ours != null && there && SyncContent.same(ours, data!),
          );
    switch (what) {
      case Merge.agree:
        _set(item, mark: mark, waiting: false);
      case Merge.sendAgain:
        _set(item, mark: mark, waiting: true);
      case Merge.copy:
        _content.change(item.kind, item.local!, data!);
        _set(item, mark: mark, waiting: false);
        _copy(item.id, ours!);
      case Merge.bringBack:
        final local = _content.add(item.kind, data!);
        _set(item, mark: mark, waiting: false, local: local);
      case Merge.removeHere:
        _removeHere(item, mark);
      case Merge.newId:
        _db.execute(
          'UPDATE sync_items SET id = ?, mark = NULL, waiting = 1, '
          'change = NULL, sending = NULL, again = 0, piece = NULL '
          'WHERE kind = ? AND id = ?',
          [SyncIds.random(), item.kind, item.id],
        );
      case Merge.takeName:
        _content.change(item.kind, item.local!, data!);
        // Once more, to hear whether points are missing.
        _set(item, mark: mark, waiting: true);
    }
  }

  /// Two phones with the same conflict make the same copy.
  void _copy(String from, Json ours) {
    final copy = {
      ...ours,
      'name': SyncContent.copyName(ours['name']! as String),
    };
    var id = SyncIds.of('copy/$from/${jsonEncode(ours)}');
    if (_find(SyncNotes.waypoint, id) case final there?) {
      if (there.local != null) return;
      id = SyncIds.random();
    }
    _db.execute('INSERT INTO sync_items (kind, id, local) VALUES (?,?,?)', [
      SyncNotes.waypoint,
      id,
      _content.add(SyncNotes.waypoint, copy),
    ]);
  }

  // From Cloud

  /// What is new there, and the number [last] up to which we have it now.
  void arrived(List<Json> items, {required int last}) => _db.together(() {
    for (final a in items) {
      final kind = a['kind']! as String;
      final id = a['id']! as String;
      final mark = a['mark']! as String;
      final data = a['deleted'] == true ? null : a['data']! as Json;
      final item = _find(kind, id);
      if (item == null) {
        // Something deleted that we never had needs no place here.
        if (data == null) continue;
        _db.execute(
          'INSERT INTO sync_items (kind, id, local, mark, waiting) '
          'VALUES (?,?,?,?,0)',
          [kind, id, _content.add(kind, data), mark],
        );
      } else if (item.waiting || item.sending) {
        continue; // The answer to our change brings it.
      } else if (item.mark == mark) {
        continue;
      } else if (data == null) {
        _removeHere(item, mark);
      } else if (item.local case final local?) {
        _content.change(kind, local, data);
        _set(item, mark: mark, waiting: false);
      } else {
        _set(item, mark: mark, waiting: false, local: _content.add(kind, data));
      }
    }
    _db.execute('UPDATE sync_state SET last = ?', [last]);
  });

  void _removeHere(_Item item, String mark) {
    if (item.local case final local?) _content.remove(item.kind, local);
    _set(item, mark: mark, waiting: false, gone: true);
  }

  // Points

  Piece? nextPiece({Set<String> without = const {}}) => _piece(
    _db.select(
      'SELECT s.id, s.local, s.piece FROM sync_items s '
      'JOIN tracks t ON t.id = s.local '
      "WHERE s.kind = 'track' AND s.piece IS NOT NULL AND t.loading = 0",
    ),
    without,
  );

  void setPiece(String id, int? piece) => _db.execute(
    "UPDATE sync_items SET piece = ? WHERE kind = 'track' AND id = ? "
    'AND local IS NOT NULL',
    [piece, id],
  );

  /// Cloud does not know the track any more.
  void sendAnew(String id) => _db.execute(
    'UPDATE sync_items SET mark = NULL, waiting = 1, piece = NULL '
    "WHERE kind = 'track' AND id = ?",
    [id],
  );

  /// A track from another phone that is not complete here.
  Piece? nextLoading({Set<String> without = const {}}) => _piece(
    _db.select(
      'SELECT s.id, s.local, (SELECT count(*) FROM track_points p '
      'WHERE p.track = s.local) / $pieceSize AS piece FROM sync_items s '
      'JOIN tracks t ON t.id = s.local '
      "WHERE s.kind = 'track' AND t.loading > 0",
    ),
    without,
  );

  static Piece? _piece(ResultSet rows, Set<String> without) => [
    for (final r in rows)
      if (!without.contains(r['id']))
        (
          id: r['id'] as String,
          local: r['local'] as int,
          piece: r['piece'] as int,
        ),
  ].firstOrNull;

  /// Adds the points of one piece, unless the track was deleted meanwhile.
  void addPoints(Piece piece, List<Object?> points) => _db.together(() {
    final there = _db.select(
      'SELECT 1 FROM tracks WHERE id = ? AND loading > 0',
      [piece.local],
    );
    if (there.isEmpty) return;
    if (_points(piece.local) != piece.piece * pieceSize) return;
    TrackStore.insert(_db, piece.local, [
      for (final p in points) TrackPoint.fromList(p! as List<Object?>),
    ]);
    _db.execute('UPDATE tracks SET loading = 0 WHERE id = ? AND loading <= ?', [
      piece.local,
      _points(piece.local),
    ]);
  });

  int _points(int track) =>
      _db.select('SELECT count(*) AS n FROM track_points WHERE track = ?', [
            track,
          ]).first['n']
          as int;

  _Item? _find(String kind, String id) {
    final r = _db.select('SELECT * FROM sync_items WHERE kind = ? AND id = ?', [
      kind,
      id,
    ]).firstOrNull;
    return r == null
        ? null
        : _Item(
            kind: kind,
            id: id,
            local: r['local'] as int?,
            mark: r['mark'] as String?,
            waiting: r['waiting'] == 1,
            again: r['again'] as int,
            change: r['change'] as String?,
            sending: r['sending'] != null,
          );
  }

  /// Nothing is on its way any more.
  void _set(
    _Item item, {
    required String? mark,
    required bool waiting,
    int again = 0,
    int? local,
    bool gone = false,
  }) => _db.execute(
    'UPDATE sync_items SET mark = ?, waiting = ?, again = ?, local = ?, '
    'change = NULL, sending = NULL${gone ? ', piece = NULL' : ''} '
    'WHERE kind = ? AND id = ?',
    [
      mark,
      waiting ? 1 : 0,
      again,
      gone ? null : local ?? item.local,
      item.kind,
      item.id,
    ],
  );
}

class _Item {
  const _Item({
    required this.kind,
    required this.id,
    required this.local,
    required this.mark,
    required this.waiting,
    required this.again,
    required this.change,
    required this.sending,
  });
  final String kind, id;
  final int? local;
  final String? mark, change;

  /// Changed here since the last one was sent.
  final bool waiting;
  final bool sending;

  /// See [SyncNotes.tables].
  final int again;
}
