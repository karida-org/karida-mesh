import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/message.dart';
import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../../../theme/mesh_theme.dart';
import '../../app_controller.dart';
import '../../team_text.dart';
import '../geo.dart';
import '../map_panel.dart';
import '../map_text.dart';
import 'team_waypoint_panel.dart' show momentText, untilText;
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
    required this.c,
    required this.onSend,
    super.key,
  });
  final AppController c;
  final Waypoint w;
  final Spot? own;
  final VoidCallback onClose, onEdit, onDelete, onSend;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sent = c.sentToTeam(w);
    final message = sent == null ? null : c.messageOf(sent);
    final old = sent?.differs(w) ?? false;
    final problem = c.waypointProblem;
    final failed = message?.delivery == Delivery.failed;
    final other = c.isFromOtherDevice(w);
    // Without a device there is no team.
    final may = c.teamTalk != null && (sent == null || old || failed);
    final send = may && problem != WaypointProblem.public
        ? FilledButton.icon(
            onPressed: problem == null && !other ? onSend : null,
            icon: const Icon(Icons.send_rounded),
            label: Text(sent == null ? t.sendToTeam : t.sendAgain),
          )
        : null;
    final change = Row(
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
    );
    return MapPanel(
      title: w.title(t),
      lines: waypointLines(
        context,
        word: w.kindWord(t),
        away: waypointAway(t, own, w),
      ),
      onClose: onClose,
      main: send ?? change,
      after: [if (send != null) change],
      children: [
        if (w.note.isNotEmpty)
          Text(w.note, style: const TextStyle(fontSize: 16)),
        Column(
          children: [
            PanelRow(
              t.waypointMade,
              DateFormat.yMMMd(t.localeName).add_Hm().format(w.made),
            ),
            PanelRow(
              t.whoSees,
              sent != null
                  ? t.theTeam(teamOf(t, c.current!))
                  : c.sentTo(w).isEmpty
                  ? t.onlyMe
                  : t.anotherTeam,
            ),
            if (sent != null)
              PanelRow(t.waypointUntil, untilText(t, sent.until)),
            if (message != null)
              PanelRow(
                t.waypointSent,
                '${deliveryText(t, message)} · '
                '${momentText(t, message.time)}',
              ),
          ],
        ),
        if (old || failed)
          Text(
            old ? t.oldVersion : t.maybeNotThere,
            style: TextStyle(color: MeshColors.of(context).warning),
          ),
        if (may) ...[
          if (problem == null && other)
            Text(
              t.sentByOther,
              style: TextStyle(color: MeshColors.of(context).muted),
            ),
          if (problem != null)
            Text(switch (problem) {
              WaypointProblem.public => t.sendNotPublic,
              WaypointProblem.notSetUp => t.notSetUp,
              WaypointProblem.notConnected => t.sendWhenConnected,
            }, style: TextStyle(color: MeshColors.of(context).muted)),
        ],
      ],
    );
  }
}
