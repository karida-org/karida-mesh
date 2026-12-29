import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/waypoint.dart';
import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../app_controller.dart';
import '../person_list.dart';
import '../phone.dart';
import 'areas_screen.dart';
import 'compass.dart';
import 'geo.dart';
import 'map_buttons.dart';
import 'map_input.dart';
import 'map_kind.dart';
import 'map_kind_sheet.dart';
import 'map_settings.dart';
import 'map_text.dart';
import 'own_place.dart';
import 'person_panel.dart';
import 'saved_areas.dart';
import 'search/found_panel.dart';
import 'search/found_place.dart';
import 'search/search_screen.dart';
import 'waypoints/records_sheet.dart';
import 'waypoints/waypoint_flow.dart';
import 'waypoints/waypoint_panel.dart';
import 'waypoints/waypoints.dart';

/// Where is everybody, and where am I?
class MapPage extends StatefulWidget {
  const MapPage(
    this.c, {
    required this.visible,
    required this.map,
    required this.areas,
    required this.search,
    super.key,
  });
  final AppController c;
  final bool visible;
  final MapBuilder map;
  final AreaStore areas;
  final PlaceSearch search;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  /// From then on a position is shown pale.
  static const _long = Duration(minutes: 15);
  static const _patience = Duration(seconds: 20);

  late final _settings = MapSettings(widget.c.folder);
  late final _areas = SavedAreas(widget.areas);
  late final _waypoints = Waypoints(widget.c.store.waypoints);
  late final _flow = WaypointFlow(
    _waypoints,
    map: widget.map,
    settings: _settings,
  );
  final _mover = MapMover();
  final _panel = GlobalKey();

  /// The map is made only when somebody looks at it for the first time.
  late bool _made = widget.visible;
  late final Timer _clock, _net;
  bool _online = true, _wasOnline = true;
  Size _size = Size.zero;

  MapCamera? _start;
  late MapCamera _camera;

  /// The map already shows a place that makes sense.
  bool _placed = false;
  bool _failed = false;
  int? _selected;

  /// The waypoint with the open panel. Never together with a person.
  int? _pin;

  /// The place somebody searched for. Never together with the other two.
  FoundPlace? _found;

  /// A sheet is open. The map behind stays as it is, and keeps the own place.
  bool _sheet = false;

  Spot? _own;
  bool _allowed = false;
  Timer? _searching;

  /// The map goes to the own place as soon as that is known, unless the user
  /// has moved it since then. This is what it showed at that time.
  MapCamera? _waiting;

  /// The map turns with the phone and follows the own place.
  bool _turning = false;
  CompassState _compass = CompassState.waiting;

  /// The own place is in the middle, and close enough to turn around it.
  bool get _atOwn => switch (_own) {
    null => false,
    final own =>
      _camera.zoom >= 8 && distance(own, _camera.at) <= nearby(_camera.zoom),
  };

  /// The direction at the top. Only the button for north listens to it.
  final _bearing = ValueNotifier(0.0);
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_redraw);
    // The user may have changed something in the settings of the phone.
    _life = AppLifecycleListener(
      onResume: () {
        if (widget.visible) _look();
      },
    );
    // The ages on the map.
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!widget.visible) return;
      if (_turning && !identical(_settings.camera, _camera)) {
        _settings.camera = _camera;
      }
      _redraw();
    });
    _areas.addListener(_redraw);
    _waypoints.addListener(_redraw);
    _net = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!widget.visible || _areas.online == _wasOnline) return;
      _wasOnline = _areas.online;
      _redraw();
      // From now on it matters.
      if (!_wasOnline) unawaited(_areas.refresh());
    });
    if (widget.visible) _look();
  }

  /// Somebody looks at the map.
  void _look() {
    unawaited(_checkOwn());
    unawaited(_areas.refresh());
  }

  @override
  void didUpdateWidget(MapPage old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) {
      _made = true;
      _look();
    }
  }

  @override
  void dispose() {
    _clock.cancel();
    _net.cancel();
    _areas
      ..removeListener(_redraw)
      ..dispose();
    _waypoints.dispose();
    _life.dispose();
    _searching?.cancel();
    _settings.dispose();
    _bearing.dispose();
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// People with a position, the newest first.
  List<Peer> get _people =>
      widget.c.others.where((p) => p.place != null).toList()..sort((a, b) {
        final x = a.place!.time, y = b.place!.time;
        if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
        return y.compareTo(x);
      });

  static Spot _spot(Peer p) => Spot(p.place!.lat, p.place!.lon);

  static bool _isOld(Peer p) =>
      p.place!.time == null ||
      DateTime.now().difference(p.place!.time!) >= _long;

  Mark _mark(L10n t, Peer p) => Mark(
    p.num,
    _spot(p),
    letter: p.name.characters.firstOrNull?.toUpperCase() ?? '?',
    name: p.label,
    age: switch (p.place!.time) {
      null => null,
      final time => shortAge(t, time),
    },
    old: _isOld(p),
  );

  MapCamera _everybody(List<Peer> people) => around(
    [for (final p in people) _spot(p)],
    max(120, _size.width - 160),
    max(120, _size.height - 200),
  );

  // Own place.

  /// The user has asked for it before: show it, but never ask again here.
  Future<void> _checkOwn() async {
    if (!_settings.own) return;
    // Off for the whole phone: the place comes when it is on again.
    final allowed = await Phone.location(ask: false) != 'denied';
    if (mounted) setState(() => _allowed = allowed);
  }

  void _tapOwn() => switch (_ownTap) {
    OwnTap.show => unawaited(_showOwn()),
    OwnTap.turn => _turn(),
    OwnTap.stop => _northAtOwn(),
  };

  OwnTap get _ownTap => _turning
      ? OwnTap.stop
      : _atOwn
      ? OwnTap.turn
      : OwnTap.show;

  void _turn() {
    if (_compass == CompassState.missing) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(L10n.of(context).compassMissing)),
        );
      return;
    }
    setState(() => _turning = true);
  }

  void _stopTurning() {
    if (_turning) setState(() => _turning = false);
  }

  /// North is up again, and the own place stays in view.
  void _northAtOwn() {
    _stopTurning();
    final own = _own;
    if (own == null) return _mover.north();
    _mover.goNorth(MapCamera(own, _camera.zoom));
  }

  Future<void> _showOwn() async {
    final answer = await Phone.location(ask: true);
    if (!mounted) return;
    if (answer != 'granted') {
      setState(() => _allowed = false);
      return showLocationProblem(context, off: answer == 'off');
    }
    _settings.own = true;
    setState(() => _allowed = true);
    if (_own case final own?) return _goOwn(own);
    _waiting = _camera;
    _searching?.cancel();
    setState(
      () => _searching = Timer(_patience, () {
        if (!mounted) return;
        setState(() => _searching = null);
        if (!widget.visible) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(L10n.of(context).ownSearching)));
      }),
    );
  }

  void _onOwn(Spot? at) {
    setState(() {
      _own = at;
      if (at == null) {
        // Not known any more. It is also gone while nobody looks at the map,
        // and then the map goes on turning later.
        if (widget.visible && OwnPlace.appIsOpen) _turning = false;
        return;
      }
      _searching?.cancel();
      _searching = null;
    });
    if (at != null && _waiting != null) _goOwn(at);
  }

  void _goOwn(Spot at) {
    _placed = true;
    _waiting = null;
    _close();
    _mover.go(MapCamera(at, max(14, _camera.zoom)));
  }

  // One person.

  void _select(Peer p) {
    setState(() {
      _selected = p.num;
      _pin = null;
      _found = null;
    });
    _reveal(_spot(p), radius: p.place!.radius);
  }

  /// Moves the map so that the panel does not cover [at]. The circle with
  /// [radius] fits above the panel, but the map does not come closer than it
  /// was. A [found] place decides by itself how much is shown.
  void _reveal(Spot at, {double? radius, FoundPlace? found}) {
    _waiting = null;
    _stopTurning();
    // The panel covers a part of the map. Its height is known only later.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = _panel.currentContext?.size?.height;
      if (!mounted || height == null) return;
      final free = min(max(80.0, _size.height - height), _size.width);
      final now = max(12.0, _camera.zoom);
      final zoom = switch ((found?.metres, found, radius)) {
        (final metres?, _, _) => zoomFor(
          metres,
          at.lat,
          free * 0.85,
        ).clamp(4, 13).toDouble(),
        (_, final place?, _) => place.zoom,
        (_, _, final radius?) => min(
          zoomFor(2 * radius, at.lat, free * 0.7),
          now,
        ),
        _ => now,
      };
      _placed = true;
      _mover.go(above(at, height / 2, zoom, _camera));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _close() {
    if (_selected == null && _pin == null && _found == null) return;
    setState(() {
      _selected = _pin = null;
      _found = null;
    });
  }

  // Search.

  Future<void> _openSearch() async {
    _stopWaiting();
    final place = await Navigator.of(context).push(
      MaterialPageRoute<FoundPlace>(
        builder: (_) => SearchScreen(widget.search, near: _camera),
      ),
    );
    if (place == null || !mounted) return;
    setState(() {
      _selected = _pin = null;
      _found = place;
    });
    // The keyboard still covers a part of the page while it goes away. Only
    // then the panel has its height.
    FocusManager.instance.primaryFocus?.unfocus();
    for (var i = 0; i < 120 && View.of(context).viewInsets.bottom > 0; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    // Closed or replaced since then.
    if (_found == place) _reveal(place.at, found: place);
  }

  // Waypoints.

  void _selectPin(Waypoint w) {
    setState(() {
      _selected = null;
      _pin = w.id;
      _found = null;
    });
    _reveal(w.spot);
  }

  Future<void> _openRecords() async {
    _sheet = true;
    final choice = await showRecords(context, waypoints: _waypoints.all.length);
    // The next page covers the map, and then the own place is gone.
    final own = _allowed ? _own : null;
    _sheet = false;
    _redraw();
    if (choice == null || !mounted) return;
    _stopWaiting();
    await _after(switch (choice) {
      RecordsChoice.setHere => _flow.setHere(
        context,
        own: own,
        camera: _camera,
      ),
      RecordsChoice.waypoints => _flow.list(context, own: own, camera: _camera),
    });
  }

  /// The user does something else now, so the map must not move by itself.
  void _stopWaiting() {
    _waiting = null;
    _searching?.cancel();
    setState(() => _searching = null);
  }

  Future<void> _delete(Waypoint w) async {
    _sheet = true;
    await _flow.delete(context, w);
    _sheet = false;
    _redraw();
  }

  void _onHold(Spot at) {
    _stopWaiting();
    _stopTurning();
    _close();
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_after(_flow.choose(context, MapCamera(at, _camera.zoom))));
  }

  /// Shows the waypoint the user comes back with.
  Future<void> _after(Future<Waypoint?> pages) async {
    final w = await pages;
    if (!mounted) return;
    // The user may have allowed the own place there.
    unawaited(_checkOwn());
    if (w != null) _selectPin(w);
  }

  Future<void> _chooseKind() async {
    _sheet = true;
    final toAreas = await showMapKinds(
      context,
      _settings,
      _areas,
      onChosen: () => setState(() => _failed = false),
    );
    _sheet = false;
    _redraw();
    if (toAreas && mounted) await _openAreas();
  }

  Future<void> _openAreas() async {
    final plan = await Navigator.of(context).push(
      MaterialPageRoute<AreaPlan>(
        builder: (_) => AreasScreen(_areas, map: widget.map, from: _camera),
      ),
    );
    if (plan == null || !mounted) return;
    // Only this map is saved.
    _settings.kind = MapKind.karida;
    _placed = true;
    _waiting = null;
    _stopTurning();
    _close();
    _mover.go(
      MapCamera(
        plan.centre,
        zoomFor(
          plan.km * 1000,
          plan.centre.lat,
          max(120, min(_size.width, _size.height) * 0.9),
        ),
      ),
    );
  }

  /// Without internet: what can the user expect from the map?
  Widget? _offlineNote(L10n t) {
    if (_online) return null;
    // Then only a map that can be shown instead helps.
    if (_failed && _settings.kind == MapKind.karida) return null;
    if (_areas.ready.isEmpty) return _failed ? null : MapNote(t.offNone);
    final here = _areas.ready.any(
      (a) => inSquare(_camera.at, a.plan.centre, a.plan.km * 1000),
    );
    if (!here) return _failed ? null : MapNote(t.offBeyond);
    if (_settings.kind == MapKind.karida) return MapNote(t.offSaved);
    return MapNote(
      t.offOther,
      action: t.offShow,
      onTap: () {
        _failed = false;
        _settings.kind = MapKind.karida;
      },
    );
  }

  void _onMoved(MapCamera now) {
    final moved =
        (now.zoom - _start!.zoom).abs() > 0.2 ||
        (now.at.lat - _start!.at.lat).abs() > 0.2 ||
        (now.at.lon - _start!.at.lon).abs() > 0.2;
    final was = _atOwn;
    _camera = now;
    _bearing.value = now.bearing;
    if (moved) _placed = true;
    // This comes with every small turn. The clock saves the place.
    if (_turning) return;
    // Do not take the user away from what they look at.
    if (_waiting case final from? when movedAway(from, now)) _waiting = null;
    if (_atOwn != was || !_online || !_areas.online) setState(() {});
    // The first view of all of Japan is not worth keeping.
    if (_placed) _settings.camera = now;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _size = box.biggest;
      if (!_made) return const SizedBox();
      final t = L10n.of(context);
      final people = _people;
      if (_start == null) {
        _start =
            _settings.camera ??
            (people.isEmpty ? MapCamera.japan : _everybody(people));
        _camera = _settings.threeD
            ? MapCamera(_start!.at, _start!.zoom, pitch: MapCamera.tilt)
            : _start!;
        _placed = _settings.camera != null || people.isNotEmpty;
      } else if (!_placed && _waiting == null && people.isNotEmpty) {
        _placed = true;
        final everybody = _everybody(people);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _mover.go(everybody),
        );
      }
      _online = _areas.online;
      final chosen = people.where((p) => p.num == _selected).firstOrNull;
      final pin = _waypoints.find(_pin);
      final found = _found;
      final panel = chosen != null || pin != null || found != null;
      final radius = chosen?.place!.radius;
      final threeD = _settings.threeD && !_failed;
      final shown = widget.visible || _sheet;
      final language = t.localeName == 'ja' ? 'ja' : 'en';
      return PopScope(
        canPop: !panel || !widget.visible,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _close();
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (_) {
                  if (!_failed) _settings.seeSources(_settings.kind);
                },
                child: widget.map(
                  MapInput(
                    kind: _settings.kind,
                    names: _settings.names,
                    threeD: threeD,
                    language: language,
                    empty: _failed,
                    start: _start!,
                    marks: [for (final p in people) _mark(t, p)],
                    selected: chosen?.num,
                    pins: [for (final w in _waypoints.all) Pin.of(w)],
                    selectedPin: pin?.id,
                    found: found == null ? null : (found.at, found.title(t)),
                    onPin: (id) {
                      final w = _waypoints.find(id);
                      if (w != null) _selectPin(w);
                    },
                    onHold: _onHold,
                    area: radius == null
                        ? null
                        : circle(_spot(chosen!), radius),
                    saved: [
                      if (!_online && _settings.kind == MapKind.karida)
                        for (final a in _areas.ready)
                          square(a.plan.centre, a.plan.km * 1000),
                    ],
                    shown: shown,
                    showOwn: _allowed && shown,
                    turning: _turning,
                    onStopped: _stopTurning,
                    onCompass: (now) => setState(() => _compass = now),
                    mover: _mover,
                    onMark: (who) {
                      final p = _people.where((p) => p.num == who).firstOrNull;
                      if (p != null) _select(p);
                    },
                    onGround: _close,
                    onOwn: _onOwn,
                    onMoved: _onMoved,
                    onFailed: () => setState(() => _failed = true),
                    onAgain: () => setState(() => _failed = false),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  // Not on the right, where the other buttons can reach up to here.
                  MapButton(
                    t.searchPlace,
                    _openSearch,
                    const Icon(Icons.search_rounded, size: 26),
                  ),
                  Expanded(
                    child: Column(
                      spacing: 8,
                      children: [
                        if (_failed)
                          MapNote(
                            t.mapFailed,
                            action: t.tryAgain,
                            onTap: () => setState(() => _failed = false),
                          ),
                        if (_turning && _compass == CompassState.bad)
                          MapNote(t.compassBad),
                        ?_offlineNote(t),
                        if (people.isEmpty && widget.c.current != null)
                          MapNote(t.mapPeople),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!panel)
                    MapButtons(
                      low: _size.height < 360,
                      searching: _searching != null,
                      threeD: _failed ? null : threeD,
                      bearing: _bearing,
                      ownTap: _ownTap,
                      onNorth: _turning ? _northAtOwn : _mover.north,
                      on3d: () => _settings.threeD = !threeD,
                      onKinds: _chooseKind,
                      onOwn: _tapOwn,
                      onRecords: _openRecords,
                    ),
                  MapCredit(
                    _settings.kind,
                    language,
                    threeD: threeD,
                    full:
                        widget.visible &&
                        !_failed &&
                        !_settings.sourcesSeen(_settings.kind),
                    onSeen: () => _settings.seeSources(_settings.kind),
                  ),
                  if (panel)
                    Flexible(
                      child: ConstrainedBox(
                        key: _panel,
                        constraints: BoxConstraints(
                          maxHeight: max(120, _size.height * 0.75),
                        ),
                        child: chosen != null
                            ? PersonPanel(
                                chosen,
                                own: _allowed ? _own : null,
                                onClose: _close,
                                onMessage: () =>
                                    tapPerson(context, widget.c, chosen),
                              )
                            : found != null
                            ? FoundPanel(
                                found,
                                own: _allowed ? _own : null,
                                onClose: _close,
                                onKeep: () => _after(
                                  _flow.write(
                                    context,
                                    found.at,
                                    name: found.title(t),
                                  ),
                                ),
                              )
                            : WaypointPanel(
                                pin!,
                                own: _allowed ? _own : null,
                                onClose: _close,
                                onEdit: () => _after(
                                  _flow.write(context, pin.spot, old: pin),
                                ),
                                onDelete: () => _delete(pin),
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
