import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../widgets.dart';
import 'area_new_screen.dart';
import 'geo.dart';
import 'map_input.dart';
import 'saved_areas.dart';

/// The maps on the phone. Closes with the area the user wants to see.
class AreasScreen extends StatelessWidget {
  const AreasScreen(
    this.areas, {
    required this.map,
    required this.from,
    super.key,
  });
  final SavedAreas areas;
  final MapBuilder map;

  /// Where the map is now, to begin there with a new area.
  final MapCamera from;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.offlineMaps)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: areas,
          builder: (context, _) => Column(
            children: [
              Expanded(
                child: areas.all.isEmpty
                    ? EmptyNote(t.areasEmpty)
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: areas.all.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _AreaCard(areas, areas.all[i]),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AreaNewScreen(areas, map: map, from: from),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(t.saveMap),
                    ),
                    if (areas.megabytes > 0)
                      Text(
                        t.areasTotal(areas.megabytes),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: MeshColors.of(context).muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard(this.areas, this.a);
  final SavedAreas areas;
  final SavedArea a;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final muted = TextStyle(color: m.muted);
    // The estimate can be a little too small.
    final about = AreaPlan.megabytes(a.plan.km);
    final all = about > a.megabytes ? about : a.megabytes;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    a.plan.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: m.heading,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _delete(context),
                  tooltip: t.deleteArea,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            if (a.running)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: LinearProgressIndicator(
                  value: a.state == AreaState.waiting ? 0 : a.share,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            Semantics(
              liveRegion: a.state != AreaState.saving,
              child: switch (a.state) {
                AreaState.waiting => Text(t.areaQueued),
                AreaState.saving => Text(t.areaSaving(a.megabytes, all)),
                AreaState.noInternet => Text(t.areaNoNet),
                AreaState.trouble => Text(t.areaTrouble),
                AreaState.failed => _word(
                  Icons.warning_amber_rounded,
                  t.areaFailed,
                  m.warning,
                ),
                AreaState.stopped => _word(
                  Icons.warning_amber_rounded,
                  t.areaPartly,
                  m.warning,
                ),
                AreaState.ready => _word(
                  Icons.check_rounded,
                  t.areaReady,
                  m.leaf,
                ),
              },
            ),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  if (a.running)
                    Text(t.areaSavingNote, style: muted)
                  else if (a.ready)
                    Text(
                      t.areaSaved(
                        a.megabytes,
                        DateFormat.MMMd(t.localeName).format(a.plan.made),
                      ),
                      style: muted,
                    )
                  else
                    Text(t.areaSize(a.megabytes), style: muted),
                  if (a.running)
                    OutlinedButton(
                      onPressed: () => areas.pause(a),
                      child: Text(t.pauseSaving),
                    )
                  else if (a.ready)
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(a.plan),
                      child: Text(t.showOnMap),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => areas.resume(a, language: t.localeName),
                      child: Text(t.continueSaving),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _word(IconData icon, String text, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Icon(icon, size: 20, color: color),
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
      ),
    ],
  );

  Future<void> _delete(BuildContext context) async {
    final t = L10n.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        title: Text(t.deleteAreaAsk(a.plan.name)),
        content: Text(t.deleteAreaNote),
        actions: [
          TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(x, true),
            child: Text(t.deleteArea),
          ),
        ],
      ),
    );
    if (yes ?? false) await areas.delete(a);
  }
}
