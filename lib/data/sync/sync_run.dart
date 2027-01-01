import '../track_store.dart';
import 'sync_server.dart';
import 'sync_store.dart';

/// How a run ended. Only counts, so it may go into the log.
enum SyncEnd {
  /// All that could be saved is saved.
  done,

  /// Off, or nobody has switched it on.
  off,

  /// The backup was deleted in Karida Cloud. It is off now.
  gone,

  /// Another account or another backup meanwhile. Nothing was mixed up.
  changed,
}

/// One exchange with Karida Cloud. First our changes, then the points of our
/// tracks, then what is new there, then the points of those tracks.
///
/// A [BackupProblem] ends it. Then nothing is lost: the next run goes on.
class SyncRun {
  /// [account] is who is signed in at this moment, null for nobody.
  SyncRun(
    this._store,
    this._tracks,
    this._server, {
    required this.account,
    this.onArrived,
  });
  final SyncStore _store;
  final TrackStore _tracks;
  final SyncServer _server;
  final String? Function() account;

  /// Something from another phone is here now.
  final void Function()? onArrived;

  /// Ids that Cloud refused in this run. They are tried again in the next.
  final _refused = <String>{};
  int get refused => _refused.length;

  Future<SyncEnd> go() async {
    for (var restores = 0; ; restores++) {
      final state = _store.state;
      if (state == null || !state.isOn) return SyncEnd.off;
      if (!_isStill(state)) return SyncEnd.changed;
      try {
        await _push(state);
        await _pushPoints(state);
        await _pull(state);
        await _points(state);
        _check(state);
        if (_store.isComplete) _store.saved(DateTime.now());
        return SyncEnd.done;
      } on BackupGone {
        if (!_isStill(state)) return SyncEnd.changed;
        _store.end(state.account);
        return SyncEnd.gone;
      } on BackupRestored catch (e) {
        if (!_isStill(state)) return SyncEnd.changed;
        if (restores == 3) throw BackupProblem(200);
        _store.compareAgain(e.restore);
      } on BackupStopped {
        return SyncEnd.changed;
      } on _Changed {
        return SyncEnd.changed;
      }
    }
  }

  /// Before an answer is used. There is no waiting between this and the use.
  void _check(SyncState state) {
    if (!_isStill(state)) throw _Changed();
  }

  /// The answers for another account would be about another backup.
  bool _isStill(SyncState state) =>
      _store.isStill(state) && account() == state.account;

  Future<void> _push(SyncState state) async {
    while (true) {
      final changes = _store.freeze(without: _refused);
      if (changes.isEmpty) return;
      final answers = await _server.push(state.ids, changes);
      _check(state);
      for (final (i, a) in answers.indexed) {
        final change = changes[i];
        if (a['change'] != change['change']) throw BackupProblem(200);
      }
      _store.answered(changes, answers, onRefused: _refused.add);
    }
  }

  Future<void> _pushPoints(SyncState state) async {
    final stuck = <String>{};
    while (true) {
      final next = _store.points.nextPiece(without: stuck);
      if (next == null) return;
      final a = await _server.pushPoints(state.ids, next.id, next.piece, [
        for (final p in _tracks.piece(next.local, next.piece)) p.toList(),
      ]);
      _check(state);
      if (a['result'] == 'saved') {
        final to = a['next'] as int?;
        // Cloud asks for the same piece again. Later, not forever.
        if (to == next.piece) stuck.add(next.id);
        _store.points.setPiece(next.id, to);
        continue;
      }
      switch (a['reason']) {
        case 'complete' || 'deleted':
          _store.points.setPiece(next.id, null);
        case 'unknown':
          // Cloud gave up waiting for it. From the beginning, in the next run.
          _store.points.sendAnew(next.id);
          stuck.add(next.id);
        default:
          stuck.add(next.id);
          _refused.add(next.id);
      }
    }
  }

  Future<void> _pull(SyncState state) async {
    while (true) {
      final a = await _server.pull(state.ids, _store.state!.last);
      _check(state);
      final items = (a['items']! as List).cast<Json>();
      _store.arrived(items, last: a['last']! as int);
      if (items.isNotEmpty) onArrived?.call();
      if (a['more'] != true) return;
    }
  }

  Future<void> _points(SyncState state) async {
    final missing = <String>{};
    while (true) {
      final next = _store.points.nextLoading(without: missing);
      if (next == null) return;
      final points = await _server.points(state.ids, next.id, next.piece);
      _check(state);
      if (points == null || !_store.points.add(next, points)) {
        missing.add(next.id);
      }
    }
  }
}

class _Changed implements Exception {}
