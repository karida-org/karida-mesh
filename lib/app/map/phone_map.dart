import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import 'geo.dart';
import 'map_input.dart';
import 'map_kind.dart';
import 'mark_picture.dart';

/// The real map, drawn by MapLibre.
class PhoneMap extends StatefulWidget {
  const PhoneMap(this.input, {super.key});
  final MapInput input;

  @override
  State<PhoneMap> createState() => _PhoneMapState();
}

class _PhoneMapState extends State<PhoneMap> {
  static const _people = 'mesh-people', _area = 'mesh-area';
  static const _patience = Duration(seconds: 12);

  MapLibreMapController? _map;

  /// Goes up with every new style. The style takes our pictures and layers
  /// with it, so they have to be added again.
  int _round = 0;
  bool _loaded = false;
  Timer? _tooLong;

  /// The pictures this style already has.
  final _looks = <int, Object>{};
  List<String> _overPhoto = const [];

  bool _working = false, _again = false;

  MapInput get _in => widget.input;

  @override
  void initState() {
    super.initState();
    _in.mover.onGo = _go;
    _startWaiting();
  }

  @override
  void didUpdateWidget(PhoneMap old) {
    super.didUpdateWidget(old);
    if (old.input.style != _in.style) {
      _round++;
      _loaded = false;
      _startWaiting();
    }
    unawaited(_update());
  }

  @override
  void dispose() {
    _round++;
    _tooLong?.cancel();
    if (_in.mover.onGo == _go) _in.mover.onGo = null;
    super.dispose();
  }

  void _startWaiting() {
    _tooLong?.cancel();
    _tooLong = Timer(_patience, () {
      if (mounted && !_loaded && !_in.empty) _in.onFailed();
    });
  }

  void _go(MapCamera c) => _map?.animateCamera(
    CameraUpdate.newLatLngZoom(LatLng(c.at.lat, c.at.lon), c.zoom),
  );

  void _onCreated(MapLibreMapController map) {
    _map = map;
    map.onFeatureTapped.add((_, _, id, layer, _) {
      final num = double.tryParse(id)?.toInt();
      if (mounted && layer == _people && num != null) _in.onMark(num);
    });
  }

  Future<void> _onStyle() async {
    if (!mounted) return;
    _tooLong?.cancel();
    final round = ++_round;
    _looks.clear();
    final map = _map!;
    try {
      _overPhoto = const [];
      if (_in.kind == MapKind.photo && !_in.empty) {
        final all = (await map.getLayerIds()).cast<String>();
        // Everything above the photo: names, trails and contour lines.
        _overPhoto = all.sublist(all.indexOf('photo') + 1);
      }
      if (round != _round) return;
      await map.addGeoJsonSource(_area, _collection(const []));
      await map.addFillLayer(
        _area,
        '$_area-fill',
        const FillLayerProperties(fillColor: '#5065a8', fillOpacity: 0.2),
        enableInteraction: false,
      );
      await map.addLineLayer(
        _area,
        '$_area-line',
        const LineLayerProperties(
          lineColor: '#3b4d8f',
          lineWidth: 2,
          lineDasharray: [3, 2],
        ),
        enableInteraction: false,
      );
      await map.addGeoJsonSource(_people, _collection(const []));
      await map.addSymbolLayer(
        _people,
        _people,
        const SymbolLayerProperties(
          iconImage: ['get', 'picture'],
          iconAnchor: 'top',
          iconOffset: [0, -MarkPicture.middle],
          iconAllowOverlap: true,
          iconIgnorePlacement: true,
          symbolSortKey: ['get', 'order'],
        ),
      );
    } on PlatformException {
      return; // The next style is already on its way.
    }
    if (round != _round || !mounted) return;
    _loaded = true;
    await _update();
  }

  /// Brings the map to what [_in] says. One at a time, the newest wins.
  Future<void> _update() async {
    _again = true;
    if (_working) return;
    _working = true;
    try {
      while (_again && _loaded && mounted) {
        _again = false;
        await _show(_map!, _round, _in);
      }
    } on PlatformException {
      // The style was exchanged in the meantime.
    } finally {
      _working = false;
    }
    if (_again && _loaded && mounted) unawaited(_update());
  }

  Future<void> _show(MapLibreMapController map, int round, MapInput now) async {
    final pixels = MediaQuery.devicePixelRatioOf(context);
    final scaler = MediaQuery.textScalerOf(context);
    if (_overPhoto.isNotEmpty) {
      await map.setLayersVisibility(_overPhoto, now.names);
    }
    for (final m in now.marks) {
      final look = (m.look, pixels, scaler);
      if (_looks[m.num] == look) continue;
      final png = await MarkPicture.draw(m, pixels: pixels, scaler: scaler);
      if (round != _round) return;
      await map.addImage('$_people-${m.num}', png, false, pixels);
      _looks[m.num] = look;
    }
    if (round != _round) return;
    await map.setGeoJsonSource(
      _area,
      _collection([
        if (now.area case final a?)
          {
            'type': 'Feature',
            'properties': <String, Object>{},
            'geometry': {
              'type': 'Polygon',
              'coordinates': [
                [for (final s in a) _point(s)],
              ],
            },
          },
      ]),
    );
    await map.setGeoJsonSource(
      _people,
      _collection([
        for (final (i, m) in now.marks.indexed)
          {
            'type': 'Feature',
            'id': m.num,
            'properties': {
              'picture': '$_people-${m.num}',
              // The newest positions, and the chosen one, are on top.
              'order': m.num == now.selected ? 1 : -i,
            },
            'geometry': {'type': 'Point', 'coordinates': _point(m.at)},
          },
      ]),
    );
  }

  static List<double> _point(Spot s) => [s.lon, s.lat];
  static Map<String, Object> _collection(List<Object> features) => {
    'type': 'FeatureCollection',
    'features': features,
  };

  @override
  Widget build(BuildContext context) => MapLibreMap(
    styleString: _in.style,
    initialCameraPosition: CameraPosition(
      target: LatLng(_in.start.at.lat, _in.start.at.lon),
      zoom: _in.start.zoom,
    ),
    minMaxZoomPreference: const MinMaxZoomPreference(4, 18),
    // North is always up, so that nobody gets lost by a wrong touch.
    rotateGesturesEnabled: false,
    tiltGesturesEnabled: false,
    compassEnabled: false,
    // The page shows the sources itself.
    attributionEnabled: false,
    trackCameraPosition: true,
    annotationOrder: const [],
    myLocationEnabled: _in.showOwn,
    myLocationStyle: const MyLocationStyle(
      fillColor: KaridaLightColors.action,
      bearingColor: KaridaLightColors.action,
      accuracyColor: KaridaLightColors.action,
    ),
    onMapCreated: _onCreated,
    onStyleLoadedCallback: _onStyle,
    onMapClick: (_, _) => _in.onGround(),
    onUserLocationUpdated: (l) {
      if (mounted) _in.onOwn(Spot(l.position.latitude, l.position.longitude));
    },
    onCameraIdle: () {
      final c = _map?.cameraPosition;
      if (!mounted || c == null) return;
      _in.onMoved(
        MapCamera(Spot(c.target.latitude, c.target.longitude), max(0, c.zoom)),
      );
    },
  );
}
