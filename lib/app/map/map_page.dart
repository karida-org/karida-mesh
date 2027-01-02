import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/plan.dart';
import '../../data/team_waypoint.dart';
import '../../data/track.dart';
import '../../data/waypoint.dart';
import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../app_controller.dart';
import '../person_list.dart';
import '../phone.dart';
import '../account/account_scope.dart';
import '../plans/plan_text.dart';
import '../plans/plans_scope.dart';
import '../plans/plans_screen.dart';
import '../sideways.dart';
import 'areas_screen.dart';
import 'geo.dart';
import 'map_buttons.dart';
import 'map_frame.dart';
import 'map_input.dart';
import 'map_kind.dart';
import 'map_kind_sheet.dart';
import 'map_settings.dart';
import 'map_text.dart';
import 'own_place.dart';
import 'person_panel.dart';
import 'saved_areas.dart';
import 'plans/plan_bar.dart';
import 'plans/plan_flow.dart';
import 'plans/plan_point_panel.dart';
import 'search/found_panel.dart';
import 'search/found_place.dart';
import 'search/search_screen.dart';
import 'tracks/recording_panel.dart';
import 'tracks/track_actions.dart';
import 'tracks/track_flow.dart';
import 'tracks/track_pace.dart';
import 'tracks/track_panel.dart';
import 'tracks/track_phone.dart';
import 'tracks/tracks.dart';
import 'waypoints/records_sheet.dart';
import 'waypoints/send_waypoint.dart';
import 'waypoints/team_waypoint_panel.dart';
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
    this.header = const SizedBox.shrink(),
    this.inFront = true,
    super.key,
  });
  final AppController c;
  final bool visible;
  final MapBuilder map;
  final AreaStore areas;
  final PlaceSearch search;

  /// Above the map.
  final Widget header;

  /// The tab of the map is chosen, also if something is open over it.
  final bool inFront;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  /// From then on a position is shown pale.
  static const _long = Duration(minutes: 15);
  static const _patience = Duration(seconds: 20);

  late final _settings = MapSettings(widget.c.folder);
  late final _areas = SavedAreas(widget.areas);
  late final _waypoints = Waypoints(widget.c.waypoints);
  late final _flow = WaypointFlow(
    widget.c,
    _waypoints,
    map: widget.map,
    settings: _settings,
  );
  late final TrackFlow _tracks;
  late final _plans = PlanFlow(widget.c)..addListener(_redraw);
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
  late bool _demo = widget.c.isDemo;

  /// The [Pin] with the open panel. Never together with a person or a track.
  int? _pin;

  /// The place somebody searched for. Never together with the other two.
  FoundPlace? _found;

  /// How many sheets and questions are open. One can open while another still
  /// closes. The map behind stays as it is, and keeps the own place.
  int _sheets = 0;
  bool _recordsOpen = false;

  /// The phone is held sideways, so panels are beside the map.
  bool _side = false;

  Spot? _own;
  bool _allowed = false;
  Timer? _searching;

  /// The map goes to the own place as soon as that is known, unless the user
  /// has moved it since then. This is what it showed at that time.
  MapCamera? _waiting;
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
      if (widget.visible) _redraw();
    });
    _areas.addListener(_redraw);
    _waypoints.addListener(_redraw);
    widget.c.openWaypoint.addListener(_openWaypoint);
    widget.c.arrivals.addListener(_onArrived);
    OpenPanels.now.addListener(_redraw);
    _tracks = TrackFlow(
      widget.c.recorder,
      Tracks(widget.c.tracks),
      map: widget.map,
      settings: _settings,
      onShown: _onTrack,
      onNothing: () => _say((t) => t.trackNothing),
    )..addListener(_redraw);
    _net = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!widget.visible || _areas.online == _wasOnline) return;
      _wasOnline = _areas.online;
      _redraw();
      // From now on it matters.
      if (!_wasOnline) unawaited(_areas.refresh());
    });
    if (widget.visible) _look();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _plans.plans = PlansScope.of(context);
  }

  /// Somebody looks at the map.
  void _look() {
    unawaited(_checkOwn());
    unawaited(_areas.refresh());
    if (_toTrack) _revealTrack();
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
    widget.c.openWaypoint.removeListener(_openWaypoint);
    widget.c.arrivals.removeListener(_onArrived);
    OpenPanels.now.removeListener(_redraw);
    _tracks.dispose();
    _plans.dispose();
    _life.dispose();
    _searching?.cancel();
    _settings.dispose();
    super.dispose();
  }

  void _onArrived() {
    _waypoints.refresh();
    _tracks.tracks.refresh();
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

  String _name(int num) =>
      widget.c.peers[num]?.label ?? RadioSnapshot.idOf(num);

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
    max(120, _size.width - (_side ? 240 : 160)),
    max(120, _size.height - (_side ? 180 : 200)),
  );

  // Own place.

  /// The user has asked for it before: show it, but never ask again here.
  Future<void> _checkOwn() async {
    if (!_settings.own) return;
    // Off for the whole phone: the place comes when it is on again.
    final allowed = await Phone.location(ask: false) != 'denied';
    if (mounted) setState(() => _allowed = allowed);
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
      if (at == null) return;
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
    _tracks.close();
    _plans.closePanel();
    setState(() {
      _selected = p.num;
      _pin = null;
      _found = null;
    });
    _reveal(_spot(p), radius: p.place!.radius);
  }

  /// How much the open panel covers, on the right or at the bottom. Null
  /// without a panel. Only known after it was drawn.
  ({double right, double bottom})? get _covers =>
      switch (_panel.currentContext?.size) {
        null => null,
        final size when _side => (right: size.width, bottom: 0),
        final size => (right: 0, bottom: size.height),
      };

  /// Does it again after the phone was turned, because the panel is somewhere
  /// else then. Not if the user has moved the map since then.
  VoidCallback? _again;
  Offset _down = Offset.zero;

  /// Something on the map was chosen without a tap next to the open sheet, for
  /// example with a screen reader.
  void _closeSheets() {
    if (widget.inFront && OpenPanels.now.any) closePanels(context);
  }

  /// Moves the map so that the panel does not cover [at]. The circle with
  /// [radius] fits next to the panel, but the map does not come closer than it
  /// was. A [found] place decides by itself how much is shown.
  void _reveal(Spot at, {double? radius, FoundPlace? found}) {
    _closeSheets();
    _again = () => _moveTo(at, radius: radius, found: found);
    _again!();
  }

  void _moveTo(Spot at, {double? radius, FoundPlace? found}) {
    _waiting = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final covers = _covers;
      if (!mounted || covers == null) return;
      final free = min(
        max(80.0, _size.height - covers.bottom),
        max(80.0, _size.width - covers.right),
      );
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
      _mover.go(_free(at, zoom, covers));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Shows [at] in the middle of what the panel leaves of the map.
  MapCamera _free(Spot at, double zoom, ({double right, double bottom}) c) =>
      beside(at, zoom, _camera, up: c.bottom / 2, left: c.right / 2);

  /// The map was touched next to an open sheet, which closes only that.
  void _onGround() {
    if (!OpenPanels.now.closedByTap) _close();
  }

  void _close() {
    _tracks.close();
    _plans.closePanel();
    if (_selected == null && _pin == null && _found == null) return;
    setState(() {
      _selected = _pin = null;
      _found = null;
    });
  }

  // Search.

  Future<void> _openSearch() async {
    closePanels(context);
    _stopWaiting();
    final place = await Navigator.of(context).push(
      MaterialPageRoute<FoundPlace>(
        builder: (_) => SearchScreen(widget.search, near: _camera),
      ),
    );
    if (place == null || !mounted) return;
    _tracks.close();
    _plans.closePanel();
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

  void _selectPin(Waypoint w) => _selectAt(w.id, w.spot);

  void _selectTeam(TeamWaypoint w) =>
      _selectAt(Pin.teamId(w.id), Spot(w.lat, w.lon));

  void _selectAt(int pin, Spot at) {
    _tracks.close();
    _plans.closePanel();
    setState(() {
      _selected = null;
      _pin = pin;
      _found = null;
    });
    _reveal(at);
  }

  /// The user wants to go there, also if the map was never open before.
  MapCamera? _first;

  /// Somebody tapped a waypoint in the messages.
  void _openWaypoint() {
    final id = widget.c.openWaypoint.value;
    if (id == null) return;
    widget.c.openWaypoint.value = null;
    final w = widget.c.teamWaypoints.where((w) => w.id == id).firstOrNull;
    if (w == null) return;
    _stopWaiting();
    if (_start == null) _first = MapCamera(Spot(w.lat, w.lon), 14);
    if (w.isOfPlan) {
      // The place the team sees, also if the open plan has it there.
      final point = _plans.pointOf(w.own!);
      return point != null && !w.isElsewhere(_plans.waypoint(point))
          ? _selectPoint(point)
          : _selectSent(w);
    }
    final ours = w.own == null ? null : _waypoints.find(w.own);
    ours == null ? _selectTeam(w) : _selectPin(ours);
  }

  bool _isKept(TeamWaypoint w) => _waypoints.all.any(
    (x) => (x.lat, x.lon, x.name, x.kind) == (w.lat, w.lon, w.name, w.kind),
  );

  void _keep(TeamWaypoint w) {
    final t = L10n.of(context);
    final kept = _waypoints.save(
      Waypoint(
        lat: w.lat,
        lon: w.lon,
        name: w.name,
        kind: w.kind,
        note: w.note,
        made: DateTime.now(),
      ),
    );
    // The note covers the buttons, and one copy is enough.
    if (kept != null) _close();
    _say((_) => kept == null ? t.waypointFailed : t.keptForMe);
  }

  void _hide(TeamWaypoint w) {
    _close();
    widget.c.hideWaypoint(w);
    _say((t) => t.hiddenWaypoint);
  }

  Future<void> _openRecords() async {
    Spot? own;
    final choice = await _overMap(() async {
      setState(() => _recordsOpen = true);
      final choice = await showRecords(
        context,
        waypoints: _waypoints.all.length,
        tracks: _tracks.tracks.all.length,
        mayRecord: TrackPhone.supported && !_tracks.records,
        plans: switch (_plans.plans) {
          null => null,
          final plans => aboutPlans(
            L10n.of(context),
            plans,
            AccountScope.of(context)?.state,
          ),
        },
      );
      _recordsOpen = false;
      // The next page covers the map, and then the own place is gone.
      own = _allowed ? _own : null;
      return choice;
    });
    if (choice == null || !mounted) return;
    _stopWaiting();
    if (choice == RecordsChoice.recordTrack) return _record();
    if (choice == RecordsChoice.tracks) return _openTracks();
    if (choice == RecordsChoice.plans) return _openPlans();
    await _after(switch (choice) {
      RecordsChoice.setHere => _flow.setHere(
        context,
        own: own,
        camera: _camera,
      ),
      _ => _flow.list(context, own: own, camera: _camera),
    });
  }

  // Plans.

  Future<void> _openPlans() async {
    final id = await Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (_) =>
            PlansScreen(map: widget.map, settings: _settings, areas: _areas),
      ),
    );
    if (id == null || !mounted) return;
    _close();
    _plans.show(id);
    final spots = _plans.plan?.spots ?? const [];
    if (spots.isEmpty) return;
    _placed = true;
    // Between the bar above and the buttons below.
    _mover.go(
      around(
        spots,
        max(80, _size.width - (_side ? 180 : 100)),
        max(80, _size.height - (_side ? 150 : 280)),
      ),
    );
  }

  /// What the team has of a plan.
  void _selectSent(TeamWaypoint w) {
    _close();
    _plans.chooseSent(w.own!);
    _reveal(Spot(w.lat, w.lon));
  }

  void _selectPoint(PlanPoint p) {
    _close();
    _plans.choose(p.id);
    _reveal(Spot(p.lat, p.lon));
  }

  /// Asks, and sends the point as it is in the plan now.
  Future<void> _sendPoint(Plan plan, PlanPoint p) async {
    final w = _plans.plans?.toSend(plan, p);
    if (w == null) return _say((t) => t.waypointNotSent);
    await _overMap(() => askToSend(context, widget.c, w));
  }

  Future<void> _endPoint(TeamWaypoint w) async {
    if (!await _overMap(() => askToEnd(context, w)) || !mounted) return;
    if (!await widget.c.endWaypoint(w)) _say((t) => t.deleteTeamFailed);
  }

  Widget _pointPanel() {
    final left = _plans.sent;
    final from = left == null
        ? (_plans.plan!, _plans.point)
        : _plans.plans?.origin(left.own!);
    final plan = from?.$1, point = from?.$2;
    final now = point == null ? null : _plans.plans!.waypoint(plan!, point);
    return PlanPointPanel(
      widget.c,
      plan: plan?.name,
      now: now,
      sent: left ?? widget.c.sentToTeam(now!),
      atOld: left != null,
      own: _allowed ? _own : null,
      onClose: _close,
      onSend: () => _sendPoint(plan!, point!),
      onEnd: () => _endPoint(left ?? widget.c.sentToTeam(now!)!),
    );
  }

  // Tracks.

  /// The map still has to move to the track that is shown.
  bool _toTrack = false;

  Future<void> _record() async {
    _close();
    final runs = await _overMap(
      () => startTrack(
        context,
        widget.c.recorder,
        _settings,
        DevicePace.of(widget.c.data),
      ),
    );
    // The recording needs the own place, so the map may show it too.
    if (runs && mounted && widget.visible) await _showOwn();
  }

  Future<void> _openTracks() async {
    final answer = await _tracks.openList(context);
    if (answer == null || !mounted) return;
    final id = answer.track;
    id == null ? await _record() : _tracks.show(id);
  }

  void _onTrack() {
    _closeSheets();
    _stopWaiting();
    _plans.closePanel();
    setState(() {
      _selected = _pin = null;
      _found = null;
    });
    _toTrack = true;
    if (widget.visible && OwnPlace.appIsOpen) _revealTrack();
  }

  /// All of it, next to the panel.
  void _revealTrack() {
    _toTrack = false;
    _again = _revealTrack;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final covers = _covers;
      final track = _tracks.chosen;
      if (!mounted || covers == null || track == null) return;
      final way = _tracks.tracks.shape(track.id).all;
      // From another phone, and its points are still on their way.
      if (way.isEmpty) return;
      final all = around(
        way,
        max(80, _size.width - covers.right - (_side ? 160 : 80)),
        max(80, _size.height - covers.bottom - 100),
      );
      _placed = true;
      _mover.go(_free(all.at, all.zoom, covers));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _say(String Function(L10n t) text) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(text(L10n.of(context)))));
      });

  /// A sheet or a question. The map behind it stays as it is.
  Future<T> _overMap<T>(Future<T> Function() question) async {
    _sheets++;
    _redraw();
    try {
      return await question();
    } finally {
      _sheets--;
      _redraw();
    }
  }

  /// The user does something else now, so the map must not move by itself.
  void _stopWaiting() {
    _waiting = null;
    _searching?.cancel();
    setState(() => _searching = null);
  }

  Future<void> _delete(Waypoint w) async {
    await _overMap(() => _flow.delete(context, w));
  }

  void _onHold(Spot at) {
    closePanels(context);
    _stopWaiting();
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
    final toAreas = await _overMap(
      () => showMapKinds(
        context,
        _settings,
        _areas,
        onChosen: () => setState(() => _failed = false),
      ),
    );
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
    final turned = now.bearing != _camera.bearing;
    _camera = now;
    // Do not take the user away from what they look at.
    if (_waiting case final from? when movedAway(from, now)) _waiting = null;
    if (turned || !_online || !_areas.online) setState(() {});
    if (moved) _placed = true;
    // The first view of all of Japan is not worth keeping.
    // Nor is where the made-up people are.
    if (_placed && !_demo) _settings.camera = now;
  }

  /// The demo shows its people. After it the map is as it was before, and
  /// still goes to the first real people.
  void _onDemo() {
    _demo = widget.c.isDemo;
    _selected = null;
    _placed = false;
    if (_demo || _start == null) return;
    final before = _settings.camera;
    _placed = before != null;
    final to = _start = _camera = before ?? MapCamera.japan;
    WidgetsBinding.instance.addPostFrameCallback((_) => _mover.go(to));
  }

  Widget _trackPanel(Track track) => _tracks.fresh
      ? SavedPanel(
          track,
          _tracks.tracks,
          key: ValueKey(track.id),
          onClose: _close,
        )
      : TrackPanel(track, onClose: _close);

  /// What is known about the chosen thing. Null: nothing is chosen.
  Widget? _panelOf({
    required Peer? chosen,
    required Track? track,
    required TeamWaypoint? teamPin,
    required Waypoint? pin,
  }) {
    final found = _found;
    final own = _allowed ? _own : null;
    if (chosen != null) {
      return PersonPanel(
        chosen,
        own: own,
        onClose: _close,
        onMessage: () => tapPerson(context, widget.c, chosen),
      );
    }
    if (track != null) return _trackPanel(track);
    if (found != null) {
      return FoundPanel(
        found,
        own: own,
        onClose: _close,
        onKeep: () => _after(
          _flow.write(context, found.at, name: found.title(L10n.of(context))),
        ),
      );
    }
    if (_plans.hasPanel) return _pointPanel();
    if (teamPin != null) {
      return TeamWaypointPanel(
        teamPin,
        who: _name(teamPin.from),
        own: own,
        onClose: _close,
        // Nothing made up stays on the phone.
        onKeep: _demo || _isKept(teamPin) ? null : () => _keep(teamPin),
        onHide: () => _hide(teamPin),
      );
    }
    if (pin == null) return null;
    return WaypointPanel(
      pin,
      own: own,
      onClose: _close,
      onEdit: () => _after(_flow.write(context, pin.spot, old: pin)),
      onDelete: () => _delete(pin),
      c: widget.c,
      onSend: () => _overMap(() => askToSend(context, widget.c, pin)),
    );
  }

  /// Where the map starts, or where it goes as soon as there are people.
  void _place(List<Peer> people) {
    if (_start == null) {
      final before = _first ?? (_demo ? null : _settings.camera);
      _start =
          before ?? (people.isEmpty ? MapCamera.japan : _everybody(people));
      _camera = _settings.threeD
          ? MapCamera(_start!.at, _start!.zoom, pitch: MapCamera.tilt)
          : _start!;
      _placed = before != null || people.isNotEmpty;
    } else if (!_placed && _waiting == null && people.isNotEmpty) {
      _placed = true;
      final everybody = _everybody(people);
      WidgetsBinding.instance.addPostFrameCallback((_) => _mover.go(everybody));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_demo != widget.c.isDemo) _onDemo();
    final people = _people;
    final chosen = people.where((p) => p.num == _selected).firstOrNull;
    final pin = _waypoints.find(_pin);
    final team = [
      for (final w in widget.c.teamWaypoints)
        if (!w.hidden && w.own == null) w,
    ];
    final teamPin = team.where((w) => Pin.teamId(w.id) == _pin).firstOrNull;
    _plans.settle();
    final track = _tracks.chosen;
    final about = _made
        ? _panelOf(chosen: chosen, track: track, teamPin: teamPin, pin: pin)
        : null;
    final side = isSideways(context);
    if (side != _side) {
      _side = side;
      if (about != null) _again?.call();
    }
    final covered = side && (about != null || OpenPanels.now.any);
    return PopScope(
      canPop: !(about != null || _plans.plan != null) || !widget.visible,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        about != null ? _close() : _plans.close();
      },
      child: MapFrame(
        header: widget.header,
        covered: covered,
        panel: side && about != null
            ? KeyedSubtree(key: _panel, child: about)
            : null,
        map: LayoutBuilder(
          builder: (context, box) {
            _size = box.biggest;
            if (!_made) return const SizedBox();
            _place(people);
            return _map(
              context,
              people: people,
              chosen: chosen,
              pin: pin,
              team: team,
              teamPin: teamPin,
              covered: covered,
              below: side ? null : about,
            );
          },
        ),
      ),
    );
  }

  /// The map with its buttons. [below]: the panel, if the phone is held
  /// upright.
  Widget _map(
    BuildContext context, {
    required List<Peer> people,
    required Peer? chosen,
    required Waypoint? pin,
    required List<TeamWaypoint> team,
    required TeamWaypoint? teamPin,
    required bool covered,
    required Widget? below,
  }) {
    final t = L10n.of(context);
    _online = _areas.online;
    final found = _found;
    // No room for both above the panel: they would cover its point.
    final tight = below != null && _size.height < 360;
    final radius = chosen?.place!.radius;
    final threeD = _settings.threeD && !_failed;
    final shown =
        widget.visible ||
        _sheets > 0 ||
        (_side && widget.inFront && OpenPanels.now.any);
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    // What is not for the buttons: a panel, or the camera of the phone.
    final right = covered
        ? panelWidth(context)
        : MediaQuery.paddingOf(context).right;
    final credit = MapCredit(
      _settings.kind,
      language,
      threeD: threeD,
      full:
          widget.visible && !_failed && !_settings.sourcesSeen(_settings.kind),
      onSeen: () => _settings.seeSources(_settings.kind),
    );
    final buttons = MapButtons(
      low: _size.height < (_tracks.records ? 480 : 360),
      side: !_side
          ? null
          : (
              above: credit,
              below: _tracks.records ? RecordingLine(_tracks.recorder) : null,
            ),
      searching: _searching != null,
      threeD: _failed ? null : threeD,
      bearing: _camera.bearing,
      onNorth: _mover.north,
      on3d: () => _settings.threeD = !threeD,
      onKinds: _chooseKind,
      onOwn: _showOwn,
      onRecords: _side && _recordsOpen ? null : _openRecords,
    );
    final notes = Column(
      spacing: 8,
      crossAxisAlignment: _side
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (_plans.plan case final plan? when !tight)
          PlanBar(plan, checked: _plans.plans!.checked, onClose: _plans.close),
        if (_failed)
          MapNote(
            t.mapFailed,
            action: t.tryAgain,
            onTap: () => setState(() => _failed = false),
          ),
        if (!tight) ?_offlineNote(t),
        if (people.isEmpty && widget.c.current != null) MapNote(t.mapPeople),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerMove: (e) {
              if ((e.position - _down).distance > kTouchSlop) _again = null;
            },
            onPointerDown: (e) {
              _down = e.position;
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
                pins: [
                  // Above the one it is a copy of.
                  for (final w in _waypoints.all)
                    Pin.of(w, team: widget.c.sentToTeam(w) != null),
                  for (final w in team) Pin.ofTeam(w),
                  ..._plans.pins(t),
                ],
                selectedPin:
                    _plans.selectedPin ??
                    (pin == null && teamPin == null ? null : _pin),
                found: found == null ? null : (found.at, found.title(t)),
                onPin: (id) {
                  if (_waypoints.find(id) case final w?) {
                    _selectPin(w);
                  } else if (_plans.pointOfPin(id) case final p?) {
                    _selectPoint(p);
                  } else if ([
                        ...team,
                        ..._plans.left,
                      ].where((w) => Pin.teamId(w.id) == id).firstOrNull
                      case final w?) {
                    w.isOfPlan ? _selectSent(w) : _selectTeam(w);
                  }
                },
                onHold: _onHold,
                area: radius == null ? null : circle(_spot(chosen!), radius),
                saved: [
                  if (!_online && _settings.kind == MapKind.karida)
                    for (final a in _areas.ready)
                      square(a.plan.centre, a.plan.km * 1000),
                ],
                plan: _plans.plan,
                tracks: _tracks.shapes,
                shown: shown,
                showOwn: _allowed && shown,
                mover: _mover,
                onMark: (who) {
                  final p = _people.where((p) => p.num == who).firstOrNull;
                  if (p != null) _select(p);
                },
                onGround: _onGround,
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
          right: right + 16,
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
                child: _side
                    ? Align(
                        alignment: Alignment.topLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.textScalerOf(context)
                                .scale(280),
                          ),
                          child: notes,
                        ),
                      )
                    : notes,
              ),
            ],
          ),
        ),
        if (_side)
          Positioned(
            left: 0,
            right: right,
            bottom: MediaQuery.paddingOf(context).bottom + 8,
            // The buttons shrink before they reach out of the map.
            height: max(
              0,
              _size.height - MediaQuery.paddingOf(context).bottom - 16,
            ),
            child: buttons,
          )
        else
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (below == null) buttons,
                credit,
                if (below == null && _tracks.records)
                  RecordingPanel(
                    _tracks.recorder,
                    // Large letters need more height.
                    low:
                        _size.height <
                        MediaQuery.textScalerOf(context).scale(480),
                  ),
                if (below != null)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: max(120, _size.height * 0.75),
                      ),
                      child: KeyedSubtree(key: _panel, child: below),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
