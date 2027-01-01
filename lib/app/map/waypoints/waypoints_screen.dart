import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../page_width.dart';
import '../../widgets.dart';
import '../geo.dart';
import '../gpx/gpx.dart';
import '../gpx/share_gpx.dart';
import 'waypoint_kinds.dart';
import 'waypoint_panel.dart';
import 'waypoints.dart';

/// What the user wants after the list: see a waypoint, or set a new one.
class WaypointsAnswer {
  const WaypointsAnswer.show(Waypoint this.waypoint);
  const WaypointsAnswer.add() : waypoint = null;
  final Waypoint? waypoint;
}

/// All waypoints, the nearest first.
class WaypointsScreen extends StatelessWidget {
  const WaypointsScreen(this.waypoints, {required this.own, super.key});
  final Waypoints waypoints;
  final Spot? own;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final all = waypoints.from(own);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.waypoints),
        actions: [
          if (all.isNotEmpty)
            Builder(
              builder: (button) => IconButton(
                onPressed: () => shareGpx(
                  button,
                  title: t.shareWaypointsAsk,
                  note: t.shareWaypointsNote,
                  name: 'Karida Mesh ${t.waypoints}',
                  content: () => gpxOfWaypoints(
                    waypoints.all,
                    title: (w) => w.title(t),
                    kind: (w) => w.kind.word(t),
                  ),
                ),
                tooltip: t.shareGpx,
                icon: const Icon(Icons.share_outlined),
              ),
            ),
        ],
      ),
      body: PageArea(
        child: Column(
          children: [
            Expanded(
              child: all.isEmpty
                  ? EmptyNote(t.waypointsEmpty)
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: all.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, indent: 20, endIndent: 20),
                      itemBuilder: (_, i) => _row(context, t, all[i]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () =>
                      Navigator.pop(context, const WaypointsAnswer.add()),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t.addWaypoint),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, L10n t, Waypoint w) {
    final away = waypointAway(t, own, w);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(
        w.kind.icon,
        color: Theme.of(context).colorScheme.primary,
        semanticLabel: w.kindWord(t),
      ),
      title: Text(
        w.title(t),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: away == null && w.note.isEmpty
          ? null
          : Text(
              away ?? w.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: MeshColors.of(context).muted),
            ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.pop(context, WaypointsAnswer.show(w)),
    );
  }
}
