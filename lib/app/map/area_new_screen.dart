import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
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
  late final Timer _clock;
  double _km = 10;
  Size _size = Size.zero;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Is there internet?
    _clock = Timer.periodic(const Duration(seconds: 3), (_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isNotEmpty) return;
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

  void _choose(double km) {
    setState(() => _km = km);
    _mover.go(_camera(_at));
  }

  void _save() {
    final t = L10n.of(context);
    final made = DateTime.now();
    final name = _name.text.trim();
    widget.areas.save(
      AreaPlan(
        key: '${made.microsecondsSinceEpoch}',
        name: name.isEmpty ? t.areaDefault(widget.areas.all.length + 1) : name,
        centre: _at,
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
    final can = widget.areas.online && !_failed;
    return Scaffold(
      appBar: AppBar(title: Text(t.chooseArea)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              Expanded(child: _map(t, language)),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: _choices(t, can),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _map(L10n t, String language) => LayoutBuilder(
    builder: (context, box) {
      final first = _size == Size.zero;
      _size = box.biggest;
      if (first) _start = _camera(_at);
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
                onMoved: (c) => _at = c.at,
                onFailed: () => setState(() => _failed = true),
                onAgain: () => setState(() => _failed = false),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Center(
              child: _failed
                  ? MapNote(
                      t.mapFailed,
                      action: t.tryAgain,
                      onTap: () => setState(() => _failed = false),
                    )
                  : MapNote(t.chooseAreaHint),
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
            can ? t.wifiTip : t.saveNeedsNet,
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
