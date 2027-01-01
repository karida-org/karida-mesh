import 'package:material_ui/material_ui.dart';

import '../data/message.dart';
import '../data/team_waypoint.dart';
import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'map/waypoints/waypoint_kinds.dart';

/// A message that brought a waypoint. A tap shows it on the map.
class WaypointCard extends StatelessWidget {
  const WaypointCard(this.c, this.m, {super.key});
  final AppController c;
  final Message m;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = Theme.of(context).colorScheme;
    final colors = MeshColors.of(context);
    final w = c.teamWaypoints.where((w) => w.id == m.waypoint).firstOrNull;
    return Material(
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: m.isMine ? s.primary : colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: w == null
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.text, style: const TextStyle(fontSize: 17)),
                  Text(t.waypointOver, style: TextStyle(color: colors.muted)),
                ],
              ),
            )
          : Semantics(
              button: true,
              child: InkWell(
                onTap: () => c.showWaypoint(w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _what(t, s, colors, w),
                    Divider(height: 1, color: colors.line),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.map_outlined, size: 20, color: s.primary),
                          Expanded(
                            child: Text(
                              t.showOnMap,
                              style: TextStyle(
                                color: s.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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

  Widget _what(L10n t, ColorScheme s, MeshColors colors, TeamWaypoint w) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          spacing: 12,
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: s.primary,
              child: Icon(w.kind.icon, color: s.onPrimary),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.kind.title(t, w.name),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (w.note.isNotEmpty)
                    Text(
                      w.note,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}
