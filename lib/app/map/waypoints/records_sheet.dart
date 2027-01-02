import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../sideways.dart';
import '../sheet_title.dart';
import '../tracks/track_phone.dart';

enum RecordsChoice { setHere, recordTrack, waypoints, tracks, plans }

/// What the user can keep, and what is there already.
Future<RecordsChoice?> showRecords(
  BuildContext context, {
  required int waypoints,
  required int tracks,
  required bool mayRecord,
  String? plans,
}) => showPanel<RecordsChoice>(
  context,
  builder: (context) =>
      _Records(waypoints, tracks, mayRecord: mayRecord, plans: plans),
);

class _Records extends StatelessWidget {
  const _Records(
    this.waypoints,
    this.tracks, {
    required this.mayRecord,
    required this.plans,
  });
  final int waypoints, tracks;

  /// Not while a track is being recorded.
  final bool mayRecord;

  /// What to say about the plans. Null: this build has none.
  final String? plans;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    // Everything fits without scrolling then, but the hint comes last.
    final side = isSideways(context);
    final hint = Text(
      t.holdHint,
      textAlign: TextAlign.center,
      style: TextStyle(color: m.muted),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, side ? 8 : 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: side ? 6 : 12,
          children: [
            SheetTitle(plans == null ? t.records : t.recordsAndPlans),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, RecordsChoice.setHere),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(t.setHere),
            ),
            if (!side) hint,
            if (mayRecord)
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, RecordsChoice.recordTrack),
                icon: const Icon(Icons.route_rounded),
                label: Text(t.recordTrack),
              ),
            const Divider(height: 1),
            _list(
              context,
              Icons.place_outlined,
              t.waypoints,
              t.waypointCount(waypoints),
              RecordsChoice.waypoints,
            ),
            // Without a way to record one, an empty list helps nobody.
            if (TrackPhone.supported || tracks > 0)
              _list(
                context,
                Icons.route_rounded,
                t.tracks,
                t.waypointCount(tracks),
                RecordsChoice.tracks,
              ),
            if (plans case final plans?)
              _list(
                context,
                Icons.map_outlined,
                t.plans,
                plans,
                RecordsChoice.plans,
              ),
            if (side) hint,
          ],
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    IconData icon,
    String name,
    String about,
    RecordsChoice choice,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    visualDensity: isSideways(context)
        ? const VisualDensity(vertical: -4)
        : null,
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(about),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => Navigator.pop(context, choice),
  );
}
