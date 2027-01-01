import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../data/waypoint.dart';
import '../../../data/waypoint_store.dart';
import '../geo.dart';

/// All waypoints on this phone, for the map and the list.
class Waypoints extends ChangeNotifier {
  Waypoints(this._store) {
    _all = _store.all();
  }
  final WaypointStore _store;
  late List<Waypoint> _all;

  /// The newest first.
  List<Waypoint> get all => _all;

  Waypoint? find(int? id) => _all.where((w) => w.id == id).firstOrNull;

  /// Null if the phone could not store it, for example because it is full.
  Waypoint? save(Waypoint w) {
    try {
      final id = _store.save(w);
      refresh();
      return find(id);
    } on SqliteException {
      return null;
    }
  }

  bool delete(Waypoint w) {
    try {
      _store.delete(w.id);
      refresh();
      return true;
    } on SqliteException {
      return false;
    }
  }

  /// Reads them again, after something arrived from another phone.
  void refresh() {
    _all = _store.all();
    notifyListeners();
  }

  /// The nearest first, if the own place is known.
  List<Waypoint> from(Spot? own) => own == null
      ? _all
      : (_all.toList()..sort(
          (a, b) => distance(own, a.spot).compareTo(distance(own, b.spot)),
        ));
}

extension WaypointSpot on Waypoint {
  Spot get spot => Spot(lat, lon);
}
