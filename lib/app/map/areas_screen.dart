import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../page_width.dart';
import '../widgets.dart';
import 'area_new_screen.dart';
import 'geo.dart';
import 'map_input.dart';
import 'saved_areas.dart';

/// The maps on the phone. Closes with the area the user wants to see.
class AreasScreen extends StatefulWidget {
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
  State<AreasScreen> createState() => _AreasScreenState();
}

class _AreasScreenState extends State<AreasScreen> {
  SavedAreas get areas => widget.areas;

  @override
  void initState() {
    super.initState();
    // Is everything still there?
    unawaited(areas.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.offlineMaps)),
      body: PageArea(
        child: ListenableBuilder(
          listenable: areas,
          builder: (context, _) => Column(
            children: [
              if (areas.unknown && areas.all.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _unknown(t),
                ),
              Expanded(
                child: !areas.loaded
                    ? const Center(child: CircularProgressIndicator())
                    : areas.unknown && areas.all.isEmpty
                    ? _unknown(t)
                    : areas.all.isEmpty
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
                          builder: (_) => AreaNewScreen(
                            areas,
                            map: widget.map,
                            from: widget.from,
                          ),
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

  Widget _unknown(L10n t) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 12,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(t.areasUnknown, textAlign: TextAlign.center),
      ),
      OutlinedButton(onPressed: areas.refresh, child: Text(t.tryAgain)),
    ],
  );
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
                  onPressed: a.state == AreaState.deleting
                      ? null
                      : () => _delete(context),
                  tooltip: '${t.deleteArea}: ${a.plan.name}',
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
                  semanticsLabel: a.plan.name,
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
                AreaState.deleting => Text(t.areaDeleting),
                AreaState.missing => _word(
                  Icons.warning_amber_rounded,
                  t.areaMissing,
                  m.warning,
                ),
                AreaState.stuck => _word(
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
                        DateFormat.yMMMd(t.localeName).format(a.plan.made),
                      ),
                      style: muted,
                    )
                  else
                    Text(t.areaSize(a.megabytes), style: muted),
                  if (a.running)
                    OutlinedButton(
                      onPressed: () => areas.pause(a),
                      child: _named(t.pauseSaving),
                    )
                  else if (a.ready)
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(a.plan),
                      child: _named(t.showOnMap),
                    )
                  else if (a.state != AreaState.deleting)
                    OutlinedButton(
                      onPressed: () => areas.resume(a, language: t.localeName),
                      child: _named(t.continueSaving),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Several cards have the same buttons. Read aloud they need the name.
  Widget _named(String text) =>
      Text(text, semanticsLabel: '$text: ${a.plan.name}');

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
    if (!(yes ?? false)) return;
    final gone = await areas.delete(a);
    if (gone || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.deleteAreaFailed)));
  }
}
