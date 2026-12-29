import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'geo.dart';
import 'map_kind.dart';

/// How the user left the map. Only on this phone.
class MapSettings extends ChangeNotifier {
  MapSettings(Directory folder) : _file = File('${folder.path}/map.json') {
    try {
      final m = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
      _kind = MapKind.values.asNameMap()[m['kind']] ?? _kind;
      _names = m['names'] as bool? ?? _names;
      _threeD = m['threeD'] as bool? ?? _threeD;
      _own = m['own'] as bool? ?? _own;
      _plainOwn = m['plainOwn'] as bool? ?? _plainOwn;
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

  /// Android: only with the phone itself, not with the help of Google.
  bool _plainOwn = false;
  bool get plainOwn => _plainOwn;
  set plainOwn(bool v) {
    _plainOwn = v;
    _changed();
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
            'plainOwn': _plainOwn,
            if (_camera case final c?) 'camera': [c.at.lat, c.at.lon, c.zoom],
          }),
        )
        ..renameSync(_file.path);
    } on FileSystemException {
      // The phone is full, for example. The map works without it.
    }
  }
}
