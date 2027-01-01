import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../page_width.dart';
import 'geo.dart';
import 'map_buttons.dart';
import 'map_input.dart';
import 'map_kind.dart';
import 'saved_areas.dart';

/// Which part of the map should be on the phone?
class AreaNewScreen extends StatefulWidget {
  const AreaNewScreen(
    this.areas, {
    required this.map,
    required this.from,
    super.key,
  });
  final SavedAreas areas;
  final MapBuilder map;
  final MapCamera from;

  @override
  State<AreaNewScreen> createState() => _AreaNewScreenState();
}

class _AreaNewScreenState extends State<AreaNewScreen> {
  static const _sizes = [5.0, 10.0, 15.0, 20.0];

  final _mover = MapMover();
  final _name = TextEditingController();
  late Spot _at = widget.from.at;

  /// The map may still be moving. What the user sees in the frame counts.
  Spot get _here => _mover.now?.call()?.at ?? _at;
  late final Timer _clock;
  late double _zoom = widget.from.zoom;
  double _km = 10;
  Size _size = Size.zero;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Is there internet?
    _clock = Timer.periodic(const Duration(seconds: 3), (_) => setState(() {}));
  }

  bool _named = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_named) return;
    _named = true;
    final t = L10n.of(context);
    final taken = {for (final a in widget.areas.all) a.plan.name};
    var n = 1;
    while (taken.contains(t.areaDefault(n))) {
      n++;
    }
    _name.text = t.areaDefault(n);
  }

  @override
  void dispose() {
    _clock.cancel();
    _name.dispose();
    super.dispose();
  }

  /// The frame takes most of the map.
  MapCamera _camera(Spot at) => MapCamera(
    at,
    zoomFor(
      _km * 1000,
      at.lat,
      max(80, min(_size.width, _size.height) * 0.7),
    ).clamp(4, 16),
  );

  /// With all of Japan on the screen nobody can choose a place, and the middle
  /// of it is the sea.
  bool _far(double zoom) => pointsFor(5000, _at.lat, zoom) < 12;

  void _choose(double km) {
    setState(() => _km = km);
    if (!_far(_zoom)) _mover.go(_camera(_here));
  }

  void _moved(MapCamera c) {
    final far = _far(_zoom);
    _at = c.at;
    _zoom = c.zoom;
    if (far != _far(_zoom)) setState(() {});
  }

  void _save() {
    final t = L10n.of(context);
    final made = DateTime.now();
    final name = _name.text.trim();
    widget.areas.save(
      AreaPlan(
        key: '${made.microsecondsSinceEpoch}',
        name: name.isEmpty ? t.areaDefault(widget.areas.all.length + 1) : name,
        centre: _here,
        km: _km,
        made: made,
      ),
      language: t.localeName == 'ja' ? 'ja' : 'en',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    final can = widget.areas.online && !_failed && !_far(_zoom);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: Text(t.chooseArea)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // The keyboard takes height, but the screen was not turned.
            final wide =
                box.maxWidth > box.maxHeight + keyboard && box.maxWidth > 560;
            final choices = SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: PageWidth(child: _choices(t, can)),
            );
            return Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              children: [
                Expanded(child: _map(t, language)),
                ConstrainedBox(
                  constraints: wide
                      ? BoxConstraints(maxWidth: box.maxWidth * 0.5)
                      : BoxConstraints(maxHeight: box.maxHeight * 0.6),
                  child: choices,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// After the phone was turned the frame has to fit again. Not while
  /// somebody writes: the keyboard goes away again.
  void _fit(Size now) {
    if (now == _size || MediaQuery.viewInsetsOf(context).bottom > 0) return;
    final first = _size == Size.zero;
    _size = now;
    if (first) {
      _start = _far(_zoom) ? widget.from : _camera(_at);
    } else if (!_far(_zoom)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mover.go(_camera(_here));
      });
    }
  }

  Widget _map(L10n t, String language) => LayoutBuilder(
    builder: (context, box) {
      _fit(box.biggest);
      return Stack(
        children: [
          Positioned.fill(
            child: widget.map(
              MapInput(
                kind: MapKind.karida,
                names: true,
                threeD: false,
                language: language,
                empty: _failed,
                start: _start,
                marks: const [],
                selected: null,
                area: null,
                frame: _km * 1000,
                saved: [
                  for (final a in widget.areas.ready)
                    square(a.plan.centre, a.plan.km * 1000),
                ],
                shown: true,
                showOwn: false,
                mover: _mover,
                onMark: (_) {},
                onGround: () => FocusScope.of(context).unfocus(),
                onOwn: (_) {},
                onMoved: _moved,
                onFailed: () => setState(() => _failed = true),
                onAgain: () => setState(() => _failed = false),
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
            child: MapCredit(MapKind.karida, language, threeD: false),
          ),
        ],
      );
    },
  );

  late MapCamera _start;

  Widget _choices(L10n t, bool can) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(
        liveRegion: true,
        child: Text(_far(_zoom) ? t.chooseAreaFar : t.chooseAreaHint),
      ),
      Text(t.frameSize, style: const TextStyle(fontWeight: FontWeight.w500)),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final km in _sizes)
            ChoiceChip(
              label: Text('${km.round()} km'),
              selected: _km == km,
              onSelected: (_) => _choose(km),
            ),
        ],
      ),
      TextField(
        controller: _name,
        maxLength: 40,
        decoration: InputDecoration(labelText: t.areaName, counterText: ''),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.aboutSize(AreaPlan.megabytes(_km)),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: MeshColors.of(context).heading,
            ),
          ),
          Text(
            widget.areas.online ? t.wifiTip : t.saveNeedsNet,
            style: TextStyle(color: MeshColors.of(context).muted),
          ),
        ],
      ),
      FilledButton.icon(
        onPressed: can ? _save : null,
        icon: const Icon(Icons.download_rounded),
        label: Text(t.saveArea),
      ),
    ],
  );
}
