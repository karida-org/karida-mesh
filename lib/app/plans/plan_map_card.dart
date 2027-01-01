import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../map/area_new_screen.dart';
import '../map/geo.dart';
import '../map/map_input.dart';
import '../map/plans/plan_area.dart';
import '../map/saved_areas.dart';

/// What of a plan works without a signal: the plan always, the map behind it
/// only if it was saved.
class PlanMapCard extends StatelessWidget {
  const PlanMapCard({
    required this.name,
    required this.spots,
    required this.areas,
    required this.map,
    super.key,
  });
  final String name;
  final List<Spot> spots;
  final SavedAreas areas;
  final MapBuilder map;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: areas,
    builder: (context, _) {
      final t = L10n.of(context);
      final area = PlanArea(spots);
      final saved = area.find(areas);
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              _line(context, t.planHere, ok: true),
              if (areas.unknown)
                Text(t.areasUnknown)
              else if (areas.loaded)
                ..._map(context, t, area, saved),
            ],
          ),
        ),
      );
    },
  );

  List<Widget> _map(
    BuildContext context,
    L10n t,
    PlanArea area,
    SavedArea? saved,
  ) {
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    if (saved != null && saved.ready) {
      return [_line(context, t.planMapHere, ok: true)];
    }
    if (saved != null && saved.running) {
      final about = AreaPlan.megabytes(saved.plan.km);
      return [
        LinearProgressIndicator(
          value: saved.state == AreaState.waiting ? 0 : saved.share,
          minHeight: 8,
          semanticsLabel: saved.plan.name,
          borderRadius: BorderRadius.circular(4),
        ),
        Text(switch (saved.state) {
          AreaState.waiting => t.areaQueued,
          AreaState.noInternet => t.areaNoNet,
          AreaState.trouble => t.areaTrouble,
          _ => t.areaSaving(
            saved.megabytes,
            about > saved.megabytes ? about : saved.megabytes,
          ),
        }),
      ];
    }
    return [
      _line(
        context,
        saved == null ? t.planMapMissing : t.planMapPartly,
        ok: false,
      ),
      if (saved?.state == AreaState.stuck)
        Text(t.areaFailed)
      else if (saved?.state == AreaState.missing)
        Text(t.areaMissing)
      else
        Text(t.planMapWhy),
      if (saved != null)
        OutlinedButton(
          onPressed: () => areas.resume(saved, language: language),
          child: Text(t.continueSaving),
        )
      else if (area.isLarge) ...[
        Text(t.planMapLarge),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AreaNewScreen(
                areas,
                map: map,
                from: MapCamera(spots.first, 11),
              ),
            ),
          ),
          child: Text(t.saveMap),
        ),
      ] else ...[
        OutlinedButton.icon(
          onPressed: areas.online
              ? () => areas.save(area.plan(name), language: language)
              : null,
          icon: const Icon(Icons.download_rounded),
          label: Text(t.planMapSave(AreaPlan.megabytes(area.km))),
        ),
        if (!areas.online) Text(t.saveNeedsNet),
      ],
    ];
  }

  static Widget _line(BuildContext context, String text, {required bool ok}) {
    final m = MeshColors.of(context);
    final color = ok ? m.leaf : m.warning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(
          ok ? Icons.check_rounded : Icons.warning_amber_rounded,
          size: 20,
          color: color,
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    );
  }
}
