import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../data/track.dart';
import '../../../data/track_store.dart';
import 'track_shape.dart';

/// The finished tracks on this phone, for the map and the list.
class Tracks extends ChangeNotifier {
  Tracks(this._store) {
    _all = _store.all();
  }
  final TrackStore _store;
  late List<Track> _all;

  /// Read from the disk only when somebody looks at them.
  final _shapes = <int, TrackShape>{};

  /// The newest first.
  List<Track> get all => _all;

  Track? find(int? id) => _all.where((t) => t.id == id).firstOrNull;

  TrackShape shape(int id) => (find(id)?.loading ?? false)
      ? TrackShape.of(_store.points(id))
      : _shapes[id] ??= TrackShape.of(_store.points(id));

  List<TrackPoint> points(int id) => _store.points(id);

  /// Reads them again, after a recording or from another phone.
  void refresh() {
    _all = _store.all();
    notifyListeners();
  }

  /// False if the phone could not store it, for example because it is full.
  bool rename(int id, String name) => _try(() => _store.rename(id, name));

  bool delete(int id) => _try(() {
    _store.delete(id);
    _shapes.remove(id);
  });

  bool _try(void Function() change) {
    try {
      change();
    } on SqliteException {
      return false;
    }
    refresh();
    return true;
  }
}
