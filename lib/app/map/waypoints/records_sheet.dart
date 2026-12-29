import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';

enum RecordsChoice { setHere, waypoints }

/// What the user can keep, and what is there already.
Future<RecordsChoice?> showRecords(
  BuildContext context, {
  required int waypoints,
}) => showModalBottomSheet<RecordsChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Theme.of(context).cardTheme.color,
  builder: (context) => _Records(waypoints),
);

class _Records extends StatelessWidget {
  const _Records(this.waypoints);
  final int waypoints;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      t.records,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: m.heading,
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => Navigator.pop(context),
                  tooltip: t.close,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, RecordsChoice.setHere),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(t.setHere),
            ),
            Text(
              t.holdHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: m.muted),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.place_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                t.waypoints,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(t.waypointCount(waypoints)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(context, RecordsChoice.waypoints),
            ),
          ],
        ),
      ),
    );
  }
}
