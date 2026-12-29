import 'dart:async';
import 'dart:math';

import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import 'compass.dart';
import 'geo.dart';
import 'frame_layer.dart';
import 'map_input.dart';
import 'map_kind.dart';
import 'own_mark.dart';
import 'own_place.dart';
import 'people_layer.dart';
import 'touch_hold.dart';

/// A new move replaces one that is not finished. What the new one says nothing
/// about still has to arrive, or it would stay half way.
@visibleForTesting
CameraUpdatePosition joinMoves(
  CameraUpdatePosition? unfinished,
  CameraUpdatePosition next,
) => CameraUpdatePosition(
  center: next.center ?? unfinished?.center,
  zoom: next.zoom ?? unfinished?.zoom,
  bearing: next.bearing ?? unfinished?.bearing,
  pitch: next.pitch ?? unfinished?.pitch,
  focus: next.focus ?? unfinished?.focus,
);

/// The real map, drawn by MapLibre.
class PhoneMap extends StatefulWidget {
  const PhoneMap(this.input, {super.key});
  final MapInput input;

  @override
  State<PhoneMap> createState() => _PhoneMapState();
}

class _PhoneMapState extends State<PhoneMap> {
  static const _area = 'mesh-area';
  static const _patience = Duration(seconds: 12);
  static const _slow = CameraAnimation.ease(
    duration: Duration(milliseconds: 700),
  );

  MapController? _map;

  /// Only while the style of [_in] is on the map.
  StyleController? _style;
  Timer? _tooLong;

  /// Only while the map could not be loaded.
  Timer? _offline;
  late final AppLifecycleListener _life;

  /// Names, trails and contour lines, if this style has a photo.
  List<StyleLayer> _overPhoto = const [];

  final _own = OwnPlace();
  final _compass = Compass();

  /// Drawn once. Until then there is only the dot.
  UserLocationStyle? _cone, _wideCone;

  /// While the map turns, the own place is below the middle: there is more to
  /// see of what lies ahead.
  static const _low = Alignment(0, 0.28);

  /// The map is on its way to somewhere. It turns only after that.
  bool get _animating => _unfinished != null;
  CameraUpdatePosition? _unfinished;
  int _moves = 0;
  late final _hold = TouchHold(
    isMoving: () => _map?.isCameraMoving ?? false,
    onChange: _goOn,
    onStop: () {
      if (_in.turning) _in.onStopped?.call();
      _goOn();
    },
  );

  /// What the dot listens to. It begins with the last place.
  late final Stream<UserLocation> _ownPlaces = Stream.multi((to) {
    void tell() {
      if (_own.value case final at?) to.add(at);
    }

    tell();
    _own.addListener(tell);
    to.onCancel = () => _own.removeListener(tell);
  });

  MapInput get _in => widget.input;

  @override
  void initState() {
    super.initState();
    _connect(_in.mover);
    _life = AppLifecycleListener(onShow: _shownAgain, onResume: _shownAgain);
    _own
      ..addListener(_tellOwn)
      ..wanted = _in.showOwn;
    unawaited(_drawCones());
    _compass.addListener(_tellCompass);
    _startWaiting();
  }

  @override
  void didUpdateWidget(PhoneMap old) {
    super.didUpdateWidget(old);
    _own.wanted = _in.showOwn;
    if (_in.turning != old.input.turning) _hold.reset();
    if (old.input.style != _in.style) {
      _style = null;
      _startWaiting();
      _watch();
    }
    if (_in.shown && !old.input.shown) _shownAgain();
    if (old.input.names != _in.names) _showNames();
    if (old.input.threeD != _in.threeD) {
      _showRelief();
      _tilt();
    }
  }

  void _tilt() => _animate(
    CameraUpdatePosition(
      pitch: _in.threeD ? MapCamera.tilt : 0,
      bearing: _in.turning ? null : 0,
    ),
  );

  @override
  void dispose() {
    _life.dispose();
    _hold.reset();
    _tooLong?.cancel();
    _offline?.cancel();
    _own
      ..removeListener(_tellOwn)
      ..dispose();
    _compass
      ..removeListener(_tellCompass)
      ..dispose();
    _in.mover
      ..onGo = null
      ..onNorth = null
      ..onGoNorth = null
      ..now = null;
    super.dispose();
  }

  /// Also called while the page is being built, so it answers a moment later.
  void _tellOwn() => scheduleMicrotask(() {
    if (!mounted) return;
    // Without a place there is nothing that could point anywhere.
    _compass.wanted = _own.value != null;
    _in.onOwn(switch (_own.value) {
      null => null,
      final l => Spot(
        l.position.lat,
        l.position.lon,
        accuracy: l.accuracy ?? 0,
      ),
    });
  });

  Future<void> _drawCones() async {
    final cone = await ownCone(wide: false), wide = await ownCone(wide: true);
    if (!mounted) return;
    setState(() {
      _cone = cone;
      _wideCone = wide;
    });
  }

  void _tellCompass() => scheduleMicrotask(() {
    if (mounted) _in.onCompass?.call(_compass.value);
  });

  void _connect(MapMover mover) => mover
    ..onGo = _go
    ..onNorth = (() => _move(const CameraUpdatePosition(bearing: 0)))
    ..onGoNorth = ((c) => _go(c, bearing: 0))
    ..now = (() => switch (_map?.camera) {
      null => null,
      final c => _read(c),
    });

  /// Where to go as soon as there is a map.
  MapCamera? _early;

  void _go(MapCamera c, {double? bearing}) {
    if (_map == null) {
      _early = c;
      return;
    }
    _move(
      CameraUpdatePosition(
        center: Geographic(lon: c.at.lon, lat: c.at.lat),
        zoom: c.zoom,
        bearing: bearing,
        // It is somewhere else after the map was turning.
        focus: Alignment.center,
      ),
    );
  }

  /// The place is always the one in the middle of the screen.
  MapCamera _read(CameraPosition c) {
    var at = c.center;
    if (c.focus != Alignment.center) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        at = _map?.toLngLat(box.size.center(Offset.zero)) ?? at;
      }
    }
    return MapCamera(
      Spot(at.lat, at.lon),
      max(0, c.zoom),
      bearing: c.bearing,
      pitch: c.pitch,
    );
  }

  void _move(CameraUpdatePosition to) {
    // The page has just stopped the turning, but the map learns that only in
    // the next frame. Until then it would take the camera back.
    if (!_in.turning) return _animate(to);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _animate(to);
      })
      ..ensureVisualUpdate();
  }

  void _animate(CameraUpdatePosition to) {
    final map = _map;
    if (map == null) return;
    final move = ++_moves;
    final all = _unfinished = joinMoves(_unfinished, to);
    unawaited(
      map.animateCamera(all, animation: _slow).whenComplete(() {
        if (!mounted || move != _moves) return;
        _unfinished = null;
        // After a touch it goes on by itself.
        if (!_hold.held) setState(() {});
      }),
    );
  }

  /// Nobody touches the map any more.
  void _goOn() {
    if (!mounted) return;
    // A finger can stop the way back to the flat map, and in 2D nobody could
    // finish it.
    if (!_in.threeD &&
        !_animating &&
        !_hold.held &&
        (_map?.camera?.pitch ?? 0) > 0.5) {
      _animate(const CameraUpdatePosition(pitch: 0));
    }
    setState(() {});
  }

  void _onMoveEnd(MapEventCameraMoveEnd e) {
    if (!mounted) return;
    final byHand = e.reason == CameraChangeReason.gesture;
    // First, so that the page knows whether the map still turns.
    _hold.moveEnded(
      panned: byHand && e.movements.contains(CameraMovement.pan),
      zoomed:
          byHand &&
          (e.movements.contains(CameraMovement.zoom) ||
              e.movements.contains(CameraMovement.pitch)),
    );
    _in.onMoved(_read(e.camera));
  }

  void _onFinger() {
    _hold.down();
    // Otherwise the map takes what the finger does for a part of its own move.
    if (_in.turning) unawaited(_map?.stopCamera());
  }

  void _startWaiting() {
    _tooLong?.cancel();
    _tooLong = Timer(_patience, () {
      // A hidden map does not load anything.
      if (!_in.shown || !OwnPlace.appIsOpen) return _startWaiting();
      _failed();
    });
  }

  /// The time while nobody could see the map does not count.
  void _shownAgain() {
    if (_style == null && !_in.empty) _startWaiting();
  }

  void _watch() {
    _offline?.cancel();
    if (!_in.empty) return;
    var was = MapLibreNetwork.deviceOnline ?? true;
    _offline = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_in.shown || !OwnPlace.appIsOpen) return;
      final online = MapLibreNetwork.deviceOnline ?? true;
      // With a weak connection it is worth a try from time to time.
      if (online && (!was || timer.tick >= 40)) return _in.onAgain();
      was = online;
    });
  }

  void _failed() {
    _tooLong?.cancel();
    if (mounted && _style == null && !_in.empty) _in.onFailed();
  }

  void _onStyle(StyleController style) {
    if (!mounted) return;
    _tooLong?.cancel();
    _style = style;
    final all = style.layers.toList();
    final photo = all.indexWhere((l) => l.id == 'photo');
    _overPhoto = photo < 0
        ? const []
        : [
            for (final l in all.skip(photo + 1))
              if (l.visible && !l.id.startsWith(_area)) l,
          ];
    _showNames();
    style.sky
      ..skyColor = const .literal(Color(0xFF8FC1EA))
      ..horizonColor = const .literal(Color(0xFFE6EEF5))
      ..fogColor = const .literal(Color(0xFFE6EEF5))
      ..fogGroundBlend = const .literal(0.8);
    _showRelief();
  }

  void _showNames() {
    if (_style == null) return;
    for (final l in _overPhoto) {
      l.visible = _in.names;
    }
  }

  void _showRelief() {
    final style = _style;
    if (style == null || _in.empty) return;
    style.setTerrain(_in.threeD ? const StyleTerrain(sourceId: relief) : null);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _onFinger(),
    onPointerUp: (_) => _hold.up(),
    onPointerCancel: (_) => _hold.up(),
    child: _build(context),
  );

  Widget _build(BuildContext context) => MapLibreMap(
    paused: !_in.shown,
    options: MapOptions(
      style: _in.style.startsWith('{')
          ? MapStyle.json(_in.style)
          : MapStyle.url(_in.style),
      initCamera: CameraUpdate.position(
        center: Geographic(lon: _in.start.at.lon, lat: _in.start.at.lat),
        zoom: _in.start.zoom,
        pitch: _in.threeD ? MapCamera.tilt : 0,
      ),
      minZoom: 4,
      maxZoom: 18,
      maxPitch: const PitchLimit.fixed(75),
      // Without 3D, north is always up, so that nobody gets lost by a wrong
      // touch.
      movements: MapMovements(
        rotate: _in.threeD && !_in.turning,
        pitch: _in.threeD,
      ),
    ),
    onMapCreated: (map) {
      _map = map;
      if (_early case final c?) _go(c);
      _early = null;
    },
    onStyleLoaded: _onStyle,
    onError: (e) {
      if (e.kind == MapErrorKind.style || e.kind == MapErrorKind.styleParse) {
        _failed();
      }
    },
    onClick: (_) => _in.onGround(),
    onLongClick: _in.onHold == null
        ? null
        : (e) => _in.onHold?.call(Spot(e.point.lat, e.point.lon)),
    onCameraMoveEnd: _onMoveEnd,
    layers: [
      if (_in.saved.isNotEmpty)
        PolylineLayer(
          id: '$_area-saved',
          polylines: [
            for (final a in _in.saved)
              Feature(
                geometry: LineString.from([
                  for (final s in [...a, a.first])
                    Geographic(lon: s.lon, lat: s.lat),
                ]),
              ),
          ],
          color: const .literal(KaridaLightColors.action),
          width: const .literal(3),
        ),
      if (_in.area case final a?) ...[
        PolygonLayer(
          id: '$_area-fill',
          polygons: [
            Feature(
              geometry: Polygon.from([
                [for (final s in a) Geographic(lon: s.lon, lat: s.lat)],
              ]),
            ),
          ],
          color: const .literal(KaridaLightColors.sky),
          opacity: const .literal(0.2),
          outlineColor: const .literal(Color(0x00000000)),
        ),
        PolylineLayer(
          id: '$_area-line',
          polylines: [
            Feature(
              geometry: LineString.from([
                for (final s in a) Geographic(lon: s.lon, lat: s.lat),
              ]),
            ),
          ],
          color: const .literal(Color(0xFF3B4D8F)),
          width: const .literal(2),
          dashArray: const .literal([3, 2]),
        ),
      ],
    ],
    children: [
      // Without a known place there is no dot, not even an old one.
      ListenableBuilder(
        listenable: Listenable.merge([_own, _compass, _compass.rough]),
        builder: (_, _) => _own.value == null
            ? const SizedBox.shrink()
            : UserLocationLayer(
                locations: _ownPlaces,
                // Without news the last direction stays, so that the map does
                // not jump when the compass is good again.
                headings: _compass.headings,
                headingSource: UserHeadingSource.compass,
                animationDuration: const Duration(milliseconds: 300),
                tracking: _in.turning && !_animating && !_hold.held
                    // An old direction is worse than none.
                    ? _compass.value == CompassState.good
                          ? UserLocationTracking.positionAndHeading
                          : UserLocationTracking.position
                    : UserLocationTracking.none,
                trackingAlignment: _in.turning ? _low : null,
                style: switch (_compass.value) {
                  CompassState.good =>
                    (_compass.rough.value ? _wideCone : _cone) ?? ownDot,
                  _ => ownDot,
                },
              ),
      ),
      if (_in.frame case final metres?) FrameLayer(metres),
      PeopleLayer(_in),
    ],
  );
}
