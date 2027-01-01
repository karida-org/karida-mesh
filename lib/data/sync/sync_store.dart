import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import '../together.dart';
import 'backup_choice.dart';
import 'sync_content.dart';
import 'sync_ids.dart';
import 'sync_merge.dart';
import 'sync_notes.dart';
import 'sync_points.dart';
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

/// What is still to send to Karida Cloud, and what came from there. What a
/// method has written is on the disk when it returns, all of it or nothing.
class SyncStore {
  SyncStore(this._db)
    : _content = SyncContent(_db),
      points = SyncPoints(_db),
      choice = BackupChoiceStore(_db);
  final Database _db;
  final SyncContent _content;
  final SyncPoints points;
  final BackupChoiceStore choice;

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
                'SELECT count(*) AS n FROM sync_items s WHERE (waiting = 1 '
                'OR sending IS NOT NULL OR piece IS NOT NULL) AND NOT $_rests',
              )
              .first['n']
          as int;

  /// The own waypoints and finished tracks on this phone.
  ({int waypoints, int tracks}) get count {
    final r = _db
        .select(
          'SELECT (SELECT count(*) FROM waypoints) AS w, '
          '(SELECT count(*) FROM tracks WHERE ended IS NOT NULL) AS t',
        )
        .first;
    return (waypoints: r['w'] as int, tracks: r['t'] as int);
  }

  /// A track from another phone without all its points, after a new beginning.
  /// It waits until Cloud has it again. If that never happens, what is here
  /// stays here.
  static const _rests =
      "(s.kind = 'track' AND s.again > 0 AND EXISTS "
      '(SELECT 1 FROM tracks t WHERE t.id = s.local AND t.loading > 0))';

  /// Everything from other phones is here too.
  bool get isComplete => waiting == 0 && points.nextLoading() == null;

  /// Cloud may have it: then deleting it here is noted for there.
  bool mayBeSaved(String kind, int local) => _db.select(
    'SELECT 1 FROM sync_items WHERE kind = ? AND local = ? '
    'AND (mark IS NOT NULL OR sending IS NOT NULL)',
    [kind, local],
  ).isNotEmpty;

  /// Tracks that have only a part of their points here, and Cloud does not have
  /// them (any more). That can stay like this.
  int get partial =>
      _db
              .select('SELECT count(*) AS n FROM sync_items s WHERE $_rests')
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

  /// The backup of [account] was deleted. Both or nothing: otherwise this phone
  /// could fill a new one with everything. [here]: deleted from this phone.
  /// What is noted for somebody else stays.
  void end(String account, {bool here = false}) => _db.together(() {
    if (state?.account == account) startOver();
    if (choice.now?.account == account) choice.end(here: here);
  });

  /// Forgets the backup. Everything on this phone counts as new again.
  void startOver() => _db.together(() {
    _db
      ..execute('DELETE FROM sync_state')
      ..execute('DELETE FROM sync_items WHERE local IS NULL')
      ..execute(
        'UPDATE sync_items AS s SET again = CASE WHEN EXISTS (SELECT 1 '
        "FROM tracks t WHERE s.kind = 'track' AND t.id = s.local "
        'AND t.loading > 0) THEN $_againNow ELSE 0 END, '
        'mark = NULL, waiting = 1, change = NULL, sending = NULL, '
        'piece = NULL, seen = 0, seen_restore = NULL, behind = 0',
      );
  });

  static const _againNow =
      'CASE WHEN again = 1 THEN 1 '
      'WHEN waiting = 1 OR sending IS NOT NULL THEN 2 ELSE 1 END';

  /// Cloud was restored from a copy: compare everything, and repeat what was
  /// deleted here. What was on its way is part of that. What Cloud had before
  /// is noted only the first time, if it happens twice.
  void compareAgain(String restore) => _db.together(() {
    _db
      ..execute(
        'UPDATE sync_items SET '
        'seen = CASE WHEN behind = 1 THEN 0 '
        'ELSE (SELECT last FROM sync_state) END, '
        'seen_restore = (SELECT restore FROM sync_state), behind = 0 '
        'WHERE again = 0',
      )
      ..execute(
        'UPDATE sync_items SET again = $_againNow, '
        'waiting = 1, change = NULL, sending = NULL, piece = NULL',
      )
      ..execute('UPDATE sync_state SET restore = ?, last = 0', [restore]);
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
      'SELECT * FROM sync_items s WHERE (waiting = 1 OR sending IS NOT NULL) '
      'AND NOT $_rests ORDER BY rowid',
    )) {
      final id = r['id'] as String;
      if (without.contains(id)) continue;
      if (r['sending'] case final String text) {
        found.add(jsonDecode(text) as Json);
      } else {
        final kind = r['kind'] as String;
        final local = r['local'] as int?;
        final data = local == null ? null : _content.read(kind, local);
        if (local != null && data == null) {
          _db.execute('DELETE FROM sync_items WHERE kind = ? AND id = ?', [
            kind,
            id,
          ]);
          continue;
        }
        final change = <String, Object?>{
          'change': SyncIds.random(),
          'kind': kind,
          'id': id,
          'mark': r['mark'],
          'op': local == null ? 'delete' : 'put',
          'repeat': r['again'] == 0 || r['seen_restore'] == null
              ? null
              : {'restore': r['seen_restore'], 'seen': r['seen']},
          'data': ?data,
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
            points.setPiece(item.id, answer['next'] as int?);
          }
        case 'conflict':
          _merge(item, answer['current']! as Json);
        default:
          // Stays waiting, with what is newest here.
          _db.execute(
            'UPDATE sync_items SET waiting = 1, change = NULL, sending = NULL '
            'WHERE kind = ? AND id = ?',
            [item.kind, item.id],
          );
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
            edited: item.waiting || item.again == 2,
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
        _copy(item, ours!);
      case Merge.bringBack:
        final local = _content.add(item.kind, data!);
        _set(item, mark: mark, waiting: false, local: local);
      case Merge.removeHere:
        _removeHere(item, mark);
      case Merge.newId:
        _db.execute(
          'UPDATE sync_items SET id = ?, mark = NULL, waiting = 1, '
          'change = NULL, sending = NULL, again = 0, piece = NULL, behind = 0 '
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
  void _copy(_Item from, Json ours) {
    final copy = {
      ...ours,
      'name': SyncContent.copyName(ours['name']! as String),
    };
    var id = SyncIds.of('copy/${from.id}/${jsonEncode(ours)}');
    if (_find(SyncNotes.waypoint, id) case final there?) {
      if (there.local case final local?) {
        return _content.moveTeam(from.local!, local);
      }
      id = SyncIds.random();
    }
    final local = _content.add(SyncNotes.waypoint, copy);
    _content.moveTeam(from.local!, local);
    _db.execute('INSERT INTO sync_items (kind, id, local) VALUES (?,?,?)', [
      SyncNotes.waypoint,
      id,
      local,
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
      } else if (item.again > 0 && _isLoading(item)) {
        if (data == null) {
          _removeHere(item, mark);
          continue;
        }
        // There it is again. Now the rest of its points can come.
        final renamed = item.again == 2;
        if (!renamed) _content.change(kind, item.local!, data);
        _set(item, mark: mark, waiting: renamed);
      } else if (item.waiting || item.sending) {
        // The answer to our change brings it.
        if (item.mark != mark) {
          _db.execute(
            'UPDATE sync_items SET behind = 1 WHERE kind = ? AND id = ?',
            [kind, id],
          );
        }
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

  bool _isLoading(_Item item) =>
      item.kind == SyncNotes.track &&
      _db.select('SELECT 1 FROM tracks WHERE id = ? AND loading > 0', [
        item.local,
      ]).isNotEmpty;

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
    int? local,
    bool gone = false,
  }) => _db.execute(
    'UPDATE sync_items SET mark = ?, waiting = ?, local = ?, again = 0, '
    'behind = 0, change = NULL, sending = NULL${gone ? ', piece = NULL' : ''} '
    'WHERE kind = ? AND id = ?',
    [
      mark,
      waiting ? 1 : 0,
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
