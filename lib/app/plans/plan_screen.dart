import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../data/plan.dart';
import '../../l10n/app_localizations.dart';
import '../map/geo.dart';
import '../map/map_buttons.dart';
import '../map/map_input.dart';
import '../map/map_settings.dart';
import '../map/saved_areas.dart';
import '../page_width.dart';
import 'plan_map_card.dart';
import 'plan_text.dart';
import 'plans_scope.dart';

/// One plan, only to look at. Closes with true when the user wants it on the
/// large map.
class PlanScreen extends StatefulWidget {
  const PlanScreen(
    this.plan, {
    required this.map,
    required this.settings,
    required this.areas,
    super.key,
  });
  final Plan plan;
  final MapBuilder map;
  final MapSettings settings;
  final SavedAreas areas;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final _mover = MapMover();
  late Plan _plan = widget.plan;
  bool _failed = false;
  Size _size = Size.zero;

  MapCamera _camera(List<Spot> spots) =>
      around(spots, max(80, _size.width - 80), max(80, _size.height - 90));

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final now = PlansScope.of(context)?.find(widget.plan.id);
    if (now == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_plan.name)),
        body: PageArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(t.planGone),
          ),
        ),
      );
    }
    final changed = now != _plan;
    _plan = now;
    final spots = now.spots;
    if (changed && spots.isNotEmpty && !_size.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _mover.go(_camera(spots)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(now.name)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => ListView(
            children: [
              if (spots.isNotEmpty)
                SizedBox(
                  height: max(160, box.maxHeight * 0.4),
                  child: LayoutBuilder(
                    builder: (_, box) {
                      _size = box.biggest;
                      return _map(t, spots);
                    },
                  ),
                ),
              PageWidth(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            now.dayText(t),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(now.lengthLine(t)),
                        ],
                      ),
                      if (now.note.trim().isNotEmpty)
                        Text(
                          now.note.trim(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      FilledButton.icon(
                        onPressed: spots.isEmpty
                            ? null
                            : () => Navigator.pop(context, true),
                        icon: const Icon(Icons.map_outlined),
                        label: Text(t.planShow),
                      ),
                      if (spots.isNotEmpty)
                        PlanMapCard(
                          name: now.name,
                          spots: now.closeSpots,
                          areas: widget.areas,
                          map: widget.map,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The page scrolls when somebody pulls here.
  Widget _map(L10n t, List<Spot> spots) {
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: widget.map(
                MapInput(
                  kind: widget.settings.kind,
                  names: widget.settings.names,
                  threeD: false,
                  language: language,
                  empty: _failed,
                  start: _camera(spots),
                  marks: const [],
                  plan: _plan,
                  pins: [
                    for (final (i, p) in _plan.points.indexed) Pin.ofPlan(i, p),
                  ],
                  selected: null,
                  area: null,
                  shown: true,
                  showOwn: false,
                  mover: _mover,
                  onMark: (_) {},
                  onGround: () {},
                  onOwn: (_) {},
                  onMoved: (_) {},
                  onFailed: () => setState(() => _failed = true),
                  onAgain: () => setState(() => _failed = false),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: MapCredit(widget.settings.kind, language, threeD: false),
        ),
      ],
    );
  }
}
