import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../../../theme/mesh_theme.dart';
import '../geo.dart';
import '../map_panel.dart';
import '../map_text.dart';
import 'waypoint_kinds.dart';

/// How far a waypoint is. Null if the own place is not known well enough.
String? waypointAway(L10n t, Spot? own, Waypoint w) =>
    own == null ? null : awayText(t, own, Place(w.lat, w.lon));

/// Below the title: what the icon means, and how far it is.
List<Widget> waypointLines(
  BuildContext context, {
  required String? word,
  required String? away,
}) => [
  if (word != null)
    Text(
      word,
      style: TextStyle(fontSize: 16, color: MeshColors.of(context).muted),
    ),
  if (away != null)
    Text(
      away,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
];

/// What we know about one waypoint on the map.
class WaypointPanel extends StatelessWidget {
  const WaypointPanel(
    this.w, {
    required this.own,
    required this.onClose,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });
  final Waypoint w;
  final Spot? own;
  final VoidCallback onClose, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return MapPanel(
      title: w.title(t),
      lines: waypointLines(
        context,
        word: w.kindWord(t),
        away: waypointAway(t, own, w),
      ),
      onClose: onClose,
      children: [
        if (w.note.isNotEmpty)
          Text(w.note, style: const TextStyle(fontSize: 16)),
        Column(
          children: [
            PanelRow(
              t.waypointMade,
              DateFormat.yMMMd(t.localeName).add_Hm().format(w.made),
            ),
            PanelRow(t.whoSees, t.onlyMe),
          ],
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: Text(t.edit),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(t.deleteArea),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
