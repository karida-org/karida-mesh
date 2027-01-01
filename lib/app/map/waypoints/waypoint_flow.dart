import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../app_controller.dart';
import '../../backup/backup_scope.dart';
import '../geo.dart';
import '../gpx/share_gpx.dart';
import '../map_input.dart';
import '../map_settings.dart';
import 'place_screen.dart';
import 'waypoint_form.dart';
import 'waypoint_kinds.dart';
import 'waypoints.dart';
import 'waypoints_screen.dart';

/// The pages to set, change and delete waypoints, one after the other. Each
/// step returns the waypoint the map should show then, or null.
class WaypointFlow {
  const WaypointFlow(
    this.c,
    this.waypoints, {
    required this.map,
    required this.settings,
  });
  final AppController c;
  final Waypoints waypoints;
  final MapBuilder map;
  final MapSettings settings;

  Future<Waypoint?> list(
    BuildContext context, {
    required Spot? own,
    required MapCamera camera,
  }) async {
    final answer = await Navigator.of(context).push(
      MaterialPageRoute<WaypointsAnswer>(
        builder: (_) => WaypointsScreen(waypoints, own: own),
      ),
    );
    if (answer == null || !context.mounted) return null;
    if (answer.waypoint case final w?) return w;
    // [own] is from before the list. The user may have walked on since then.
    return choose(
      context,
      MapCamera(own ?? camera.at, camera.zoom),
      toOwn: true,
    );
  }

  /// At the own place. If that is not known well, the user chooses on the map.
  Future<Waypoint?> setHere(
    BuildContext context, {
    required Spot? own,
    required MapCamera camera,
  }) async => own != null && isExact(own)
      ? write(context, own)
      : choose(context, MapCamera(own ?? camera.at, camera.zoom), toOwn: true);

  /// Choose the place on the map first.
  Future<Waypoint?> choose(
    BuildContext context,
    MapCamera from, {
    bool toOwn = false,
  }) async {
    final at = await Navigator.of(context).push(
      MaterialPageRoute<Spot>(
        builder: (_) => PlaceScreen(
          map: map,
          settings: settings,
          from: from,
          pins: [
            for (final w in waypoints.all)
              Pin.of(w, team: c.sentToTeam(w) != null),
          ],
          toOwn: toOwn,
        ),
      ),
    );
    if (at == null || !context.mounted) return null;
    return write(context, at);
  }

  /// The page for a new waypoint, or for [old]. A new one can begin with a
  /// [name].
  Future<Waypoint?> write(
    BuildContext context,
    Spot at, {
    Waypoint? old,
    String name = '',
  }) => Navigator.of(context).push(
    MaterialPageRoute<Waypoint>(
      builder: (_) => WaypointForm(
        c,
        waypoints,
        map: map,
        settings: settings,
        at: at,
        old: old,
        name: name,
      ),
    ),
  );

  Future<void> delete(BuildContext context, Waypoint w) async {
    final t = L10n.of(context);
    final sent = c.sentToTeam(w);
    final saves = BackupScope.isOn(context);
    final choice = await showDialog<_Delete>(
      context: context,
      builder: (x) => sent == null
          ? AlertDialog(
              title: Text(t.deleteAreaAsk(w.title(t))),
              content: Text(
                c.sentTo(w).isEmpty
                    ? saves
                          ? t.backupDeletesAll
                          : t.deleteWaypointNote
                    : [
                        t.otherTeamKeeps,
                        if (saves) t.backupDeletesToo,
                      ].join('\n\n'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(x),
                  child: Text(t.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(x, _Delete.here),
                  child: Text(t.deleteArea),
                ),
              ],
            )
          : _askTeam(x, t, w, mayEnd: c.mayEnd(sent), saves: saves),
    );
    if (choice == null) return;
    final ended = choice == _Delete.here || await c.endWaypoint(sent!);
    // Another team, or one of the user's other devices. Without the waypoint
    // here nobody could delete it there any more.
    final elsewhere = choice == _Delete.team && c.sentTo(w).isNotEmpty;
    if (ended && !elsewhere && waypoints.delete(w)) {
      c.forgetSent(w);
      return clearSharedFiles();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !ended
              ? t.deleteTeamFailed
              : elsewhere
              ? t.stillElsewhere
              : t.deleteWaypointFailed,
        ),
      ),
    );
  }

  /// The team has it too.
  Widget _askTeam(
    BuildContext x,
    L10n t,
    Waypoint w, {
    required bool mayEnd,
    required bool saves,
  }) => AlertDialog(
    scrollable: true,
    title: Text(t.deleteAreaAsk(w.title(t))),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(mayEnd ? t.deleteTeamNote : t.deleteTeamHow),
        Text(t.deleteMineNote),
        if (saves) Text(t.backupDeletesToo),
        OutlinedButton(
          onPressed: mayEnd ? () => Navigator.pop(x, _Delete.team) : null,
          child: Text(t.deleteForTeam, textAlign: TextAlign.center),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(x, _Delete.here),
          child: Text(t.deleteOnlyMine, textAlign: TextAlign.center),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
    ],
  );
}

enum _Delete { team, here }
