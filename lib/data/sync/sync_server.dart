/// What goes over the line to Karida Cloud, and comes back. The functions are
/// described in the repository of Karida Cloud.
typedef Json = Map<String, Object?>;

/// The backup does not exist any more: the person deleted it.
class BackupGone implements Exception {}

/// Cloud was restored from a copy. [restore] is the new id.
class BackupRestored implements Exception {
  BackupRestored(this.restore);
  final String restore;
}

/// Not asked: saving was switched off, or somebody else is signed in now.
class BackupStopped implements Exception {}

/// No useful answer. Holds no text from the server, because that could repeat
/// something private.
class BackupProblem implements Exception {
  BackupProblem(this.status, [this.code]);

  /// 0 if there was none, for example without internet.
  final int status;
  final String? code;

  @override
  String toString() => 'BackupProblem($status, $code)';
}

/// Points in one piece of a track.
const pieceSize = 1000;

typedef Backup = ({String backup, String restore});

abstract interface class SyncServer {
  Future<Backup> start();

  /// Deletes the backup of this person with everything in it.
  Future<void> delete();

  /// The answers to [changes], in the same order.
  Future<List<Json>> push(Backup b, List<Json> changes);

  /// `result`, and `next` or `reason`.
  Future<Json> pushPoints(
    Backup b,
    String track,
    int piece,
    List<Object?> points,
  );

  /// `items`, `last` and `more`.
  Future<Json> pull(Backup b, int since);

  /// Null if Cloud does not have them.
  Future<List<Object?>?> points(Backup b, String track, int piece);
}
