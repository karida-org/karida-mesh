import 'package:sqlite3/sqlite3.dart';

import '../together.dart';
import '../track.dart';
import '../track_store.dart';
import 'sync_server.dart';

/// A piece of the points of a track, to send or to get.
typedef Piece = ({String id, int local, int piece});

/// Which points of the tracks are still missing, in Karida Cloud or here.
class SyncPoints {
  SyncPoints(this._db);
  final Database _db;

  /// To send.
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
      "WHERE s.kind = 'track' AND s.again = 0 AND t.loading > 0",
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
  /// False if that brings us no further.
  bool add(Piece piece, List<Object?> points) => _db.together(() {
    final there = _db.select(
      'SELECT 1 FROM tracks WHERE id = ? AND loading > 0',
      [piece.local],
    );
    if (there.isEmpty || points.isEmpty) return false;
    if (count(piece.local) != piece.piece * pieceSize) return false;
    TrackStore.insert(_db, piece.local, [
      for (final p in points) TrackPoint.fromList(p! as List<Object?>),
    ]);
    _db.execute('UPDATE tracks SET loading = 0 WHERE id = ? AND loading <= ?', [
      piece.local,
      count(piece.local),
    ]);
    final here = count(piece.local);
    return here % pieceSize == 0 ||
        _db.select('SELECT 1 FROM tracks WHERE id = ? AND loading > 0', [
          piece.local,
        ]).isEmpty;
  });

  int count(int track) =>
      _db.select('SELECT count(*) AS n FROM track_points WHERE track = ?', [
            track,
          ]).first['n']
          as int;
}
