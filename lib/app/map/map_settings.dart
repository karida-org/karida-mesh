import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'geo.dart';
import 'map_kind.dart';
import 'tracks/track_pace.dart';

/// How the user left the map. Only on this phone.
class MapSettings extends ChangeNotifier {
  MapSettings(Directory folder) : _file = File('${folder.path}/map.json') {
    try {
      final m = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
      _kind = MapKind.values.asNameMap()[m['kind']] ?? _kind;
      _names = m['names'] as bool? ?? _names;
      _threeD = m['threeD'] as bool? ?? _threeD;
      _own = m['own'] as bool? ?? _own;
      _trackExplained = m['trackLocationExplained'] as bool? ?? _trackExplained;
      _trackChoice =
          TrackChoice.values.asNameMap()[m['trackChoice']] ?? _trackChoice;
      if (m['sources'] case final List<Object?> sources) {
        for (final k in sources) {
          if (MapKind.values.asNameMap()[k] case final kind?) {
            _sources.add(kind);
          }
        }
      }
      if (m['camera'] case [final num lat, final num lon, final num zoom]) {
        _camera = MapCamera(
          Spot(lat.toDouble(), lon.toDouble()),
          zoom.toDouble(),
        );
      }
    } catch (_) {
      // First start.
    }
  }

  final File _file;

  MapKind _kind = MapKind.karida;
  MapKind get kind => _kind;
  set kind(MapKind v) {
    _kind = v;
    _changed();
  }

  /// Names, trails and contour lines on the photo.
  bool _names = true;
  bool get names => _names;
  set names(bool v) {
    _names = v;
    _changed();
  }

  bool _threeD = false;
  bool get threeD => _threeD;
  set threeD(bool v) {
    _threeD = v;
    _changed();
  }

  /// The user wants to see where they are.
  bool _own = false;
  bool get own => _own;
  set own(bool v) {
    _own = v;
    _changed();
  }

  /// The user has read what a recording does with the location, and has allowed
  /// it. "trackExplained" in the file was for an older text.
  bool _trackExplained = false;
  bool get trackExplained => _trackExplained;
  set trackExplained(bool v) {
    _trackExplained = v;
    _changed();
  }

  /// How exactly the last track was recorded.
  TrackChoice _trackChoice = TrackChoice.detailed;
  TrackChoice get trackChoice => _trackChoice;
  set trackChoice(TrackChoice v) {
    _trackChoice = v;
    _changed();
  }

  /// The maps whose sources were shown in full once.
  final _sources = <MapKind>{};
  bool sourcesSeen(MapKind kind) => _sources.contains(kind);
  void seeSources(MapKind kind) {
    if (_sources.add(kind)) _changed();
  }

  MapCamera? _camera;
  MapCamera? get camera => _camera;

  /// Nobody has to draw anything again because of this.
  set camera(MapCamera? v) {
    _camera = v;
    _save();
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void _save() {
    try {
      File('${_file.path}.new')
        ..writeAsStringSync(
          jsonEncode({
            'kind': _kind.name,
            'names': _names,
            'threeD': _threeD,
            'own': _own,
            'trackLocationExplained': _trackExplained,
            'trackChoice': _trackChoice.name,
            'sources': [for (final k in _sources) k.name],
            if (_camera case final c?) 'camera': [c.at.lat, c.at.lon, c.zoom],
          }),
        )
        ..renameSync(_file.path);
    } on FileSystemException {
      // The phone is full, for example. The map works without it.
    }
  }
}
