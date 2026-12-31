import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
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
    this.waypoints, {
    required this.map,
    required this.settings,
  });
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
          pins: [for (final w in waypoints.all) Pin.of(w)],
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
    final yes = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        title: Text(t.deleteAreaAsk(w.title(t))),
        content: Text(t.deleteWaypointNote),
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
    if (waypoints.delete(w)) return clearSharedFiles();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.deleteWaypointFailed)));
  }
}
