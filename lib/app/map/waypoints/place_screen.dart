import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../../page_width.dart';
import '../../phone.dart';
import '../geo.dart';
import '../map_buttons.dart';
import '../map_input.dart';
import '../map_settings.dart';
import '../map_text.dart';
import 'pin_view.dart';

/// Where should the waypoint be? The pin stays in the middle and the map moves
/// below it. Closes with the [Spot].
class PlaceScreen extends StatefulWidget {
  const PlaceScreen({
    required this.map,
    required this.settings,
    required this.from,
    this.kind = WaypointKind.place,
    this.pins = const [],
    this.toOwn = false,
    super.key,
  });
  final MapBuilder map;
  final MapSettings settings;
  final MapCamera from;
  final WaypointKind kind;

  /// The other waypoints.
  final List<Pin> pins;

  /// Go to the own place as soon as it is known.
  final bool toOwn;

  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  static const _patience = Duration(seconds: 20);

  /// Closer than this a finger can hit a place.
  static const _near = 12.0;

  final _mover = MapMover();
  late MapCamera _camera = widget.from;
  bool _failed = false;

  bool _allowed = false;
  Spot? _own;

  /// Following the own place until it is exact, the time is up, or the user
  /// touches the map.
  /// This is what the map should show.
  MapCamera? _waiting;
  Timer? _searching;

  /// The map may still be moving. What the user sees under the pin counts.
  Spot get _here => _mover.now?.call()?.at ?? _camera.at;

  @override
  void initState() {
    super.initState();
    if (widget.toOwn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _useOwn());
    } else {
      unawaited(_check());
    }
  }

  @override
  void dispose() {
    _searching?.cancel();
    super.dispose();
  }

  /// Allowed before: show the own place, but do not ask here.
  Future<void> _check() async {
    if (!widget.settings.own) return;
    final allowed = await Phone.location(ask: false) != 'denied';
    if (mounted) setState(() => _allowed = allowed);
  }

  Future<void> _useOwn() async {
    final answer = await Phone.location(ask: true);
    if (!mounted) return;
    if (answer != 'granted') {
      setState(() => _allowed = false);
      return showLocationProblem(context, off: answer == 'off');
    }
    widget.settings.own = true;
    setState(() => _allowed = true);
    _waiting = _camera;
    _searching?.cancel();
    setState(() => _searching = Timer(_patience, _timeIsUp));
    if (_own case final own?) _onOwn(own);
  }

  /// A place that comes later still moves the map, but only once.
  void _timeIsUp() {
    if (!mounted) return;
    setState(() => _searching = null);
    if (_own == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(L10n.of(context).ownSearching)));
    } else {
      // It does not get better than this, and the page says how good it is.
      _waiting = null;
    }
  }

  void _onOwn(Spot? at) {
    setState(() {
      _own = at;
      if (at != null && isExact(at)) _stopSearching();
    });
    if (at != null && _waiting != null) _goOwn(at);
  }

  /// The user chooses the place now, so the map must not move by itself.
  void _takeOver() {
    if (_waiting == null) return;
    _waiting = null;
    setState(_stopSearching);
  }

  void _stopSearching() {
    _searching?.cancel();
    _searching = null;
  }

  void _goOwn(Spot at) {
    final to = MapCamera(at, max(16, _camera.zoom));
    // The first place can be wrong by a kilometre. Better ones follow.
    _waiting = _searching == null ? null : to;
    _mover.go(to);
  }

  void _onMoved(MapCamera now) {
    // Do not take the user away from a place they have chosen.
    if (_waiting case final from? when movedAway(from, now)) _takeOver();
    setState(() => _camera = now);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.choosePlace)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth > box.maxHeight && box.maxWidth > 560;
            return Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              children: [
                Expanded(child: _map(t)),
                ConstrainedBox(
                  constraints: wide
                      ? BoxConstraints(maxWidth: box.maxWidth * 0.45)
                      : BoxConstraints(maxHeight: box.maxHeight * 0.6),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: PageWidth(child: _choices(t)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _map(L10n t) {
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    final kind = widget.settings.kind;
    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _takeOver(),
            child: widget.map(
              MapInput(
                kind: kind,
                names: widget.settings.names,
                // Flat, so that the pin shows exactly one place.
                threeD: false,
                language: language,
                empty: _failed,
                start: widget.from,
                marks: const [],
                pins: widget.pins,
                selected: null,
                area: null,
                shown: true,
                showOwn: _allowed,
                mover: _mover,
                onMark: (_) {},
                onGround: () {},
                onOwn: _onOwn,
                onMoved: _onMoved,
                onFailed: () => setState(() => _failed = true),
                onAgain: () => setState(() => _failed = false),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: FractionalTranslation(
                translation: const Offset(0, -0.5),
                child: PinView(widget.kind, large: true),
              ),
            ),
          ),
        ),
        if (_failed)
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Center(
              child: MapNote(
                t.mapFailed,
                action: t.tryAgain,
                onTap: () => setState(() => _failed = false),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: MapCredit(kind, language, threeD: false),
        ),
      ],
    );
  }

  Widget _choices(L10n t) {
    final near = _camera.zoom >= _near;
    final away = switch (_own) {
      final own? when near => awayText(
        t,
        own,
        Place(_camera.at.lat, _camera.at.lon),
      ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(liveRegion: true, child: Text(near ? t.pinHint : t.pinFar)),
        if (_own case final own? when !isExact(own))
          Text(t.ownRough(lengthText(own.accuracy))),
        if (away != null)
          Text(away, style: const TextStyle(fontWeight: FontWeight.w700)),
        OutlinedButton.icon(
          onPressed: _useOwn,
          icon: _searching == null
              ? const Icon(Icons.my_location_rounded)
              : const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
          label: Text(t.useMyPlace),
        ),
        FilledButton(
          onPressed: near ? () => Navigator.pop(context, _here) : null,
          child: Text(t.useThisPlace),
        ),
      ],
    );
  }
}
