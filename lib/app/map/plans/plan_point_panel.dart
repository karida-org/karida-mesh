import 'package:material_ui/material_ui.dart';

import '../../../data/message.dart';
import '../../../data/team_waypoint.dart';
import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../../../theme/mesh_theme.dart';
import '../../app_controller.dart';
import '../../team_text.dart';
import '../geo.dart';
import '../map_panel.dart';
import '../map_text.dart';
import '../waypoints/team_waypoint_panel.dart' show momentText, untilText;
import '../waypoints/waypoint_kinds.dart';
import '../waypoints/waypoint_panel.dart' show waypointLines;

/// A point of a plan, or what the team still has of one.
class PlanPointPanel extends StatelessWidget {
  const PlanPointPanel(
    this.c, {
    required this.plan,
    required this.now,
    required this.sent,
    required this.atOld,
    required this.own,
    required this.onClose,
    required this.onSend,
    required this.onEnd,
    super.key,
  }) : assert(now != null || sent != null);
  final AppController c;

  /// The name of the plan. Null if it is no longer on this phone.
  final String? plan;

  /// As it is in the plan. Null if it is no longer there.
  final Waypoint? now;

  /// As the current team sees it.
  final TeamWaypoint? sent;

  /// The user tapped the place the team sees, and not the one in the plan.
  final bool atOld;
  final Spot? own;
  final VoidCallback onClose, onSend, onEnd;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final now = this.now, sent = this.sent;
    final kind = now?.kind ?? sent!.kind;
    final title = kind.title(t, now?.name ?? sent!.name);
    final note = now?.note ?? sent!.note;
    final word = kind.word(t);
    final at = atOld || now == null
        ? Place(sent!.lat, sent.lon)
        : Place(now.lat, now.lon);
    final message = sent == null ? null : c.messageOf(sent);
    final old = sent != null && now != null && sent.differs(now);
    final failed = message?.delivery == Delivery.failed;
    final warning = switch ((now, sent)) {
      (_, null) => null,
      (null, _) => plan == null ? t.planNotHere : t.planPointGone,
      (final now?, final sent?) when sent.isElsewhere(now) => t.planMoved,
      _ when old => t.planSentChanged,
      _ when failed => t.maybeNotThere,
      _ => null,
    };
    return MapPanel(
      title: title,
      lines: waypointLines(
        context,
        word: atOld && (old || now == null)
            ? t.planOldPlace
            : word == title
            ? null
            : word,
        away: own == null ? null : awayText(t, own!, at),
      ),
      onClose: onClose,
      children: [
        if (note.isNotEmpty) Text(note, style: const TextStyle(fontSize: 16)),
        Column(
          children: [
            if (plan != null) PanelRow(t.plan, plan!),
            if (sent != null) ...[
              PanelRow(t.whoSees, t.theTeam(teamOf(t, c.current!))),
              PanelRow(t.waypointUntil, untilText(t, sent.until)),
            ] else if (c.teamTalk != null)
              PanelRow(
                t.tabTeam,
                now != null && c.sentTo(now).isNotEmpty
                    ? t.anotherTeam
                    : t.planNotSent,
              ),
            if (message != null)
              PanelRow(
                t.waypointSent,
                '${deliveryText(t, message)} · ${momentText(t, message.time)}',
              ),
          ],
        ),
        if (warning != null) Text(warning, style: TextStyle(color: m.warning)),
        if (now != null &&
            c.teamTalk != null &&
            (sent == null || old || failed))
          ..._send(t, m, now),
        if (sent != null)
          c.mayEnd(sent)
              ? OutlinedButton.icon(
                  onPressed: onEnd,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(t.deleteForTeam, textAlign: TextAlign.center),
                )
              : Text(t.planEndHow, style: TextStyle(color: m.muted)),
      ],
    );
  }

  List<Widget> _send(L10n t, MeshColors m, Waypoint now) {
    final problem = c.waypointProblem;
    final other = c.isFromOtherDevice(now);
    return [
      if (problem != null || other)
        Text(switch (problem) {
          WaypointProblem.public => t.sendNotPublic,
          WaypointProblem.notSetUp => t.notSetUp,
          WaypointProblem.notConnected => t.sendWhenConnected,
          null => t.sentByOther,
        }, style: TextStyle(color: m.muted)),
      if (problem != WaypointProblem.public)
        FilledButton.icon(
          onPressed: problem == null && !other ? onSend : null,
          icon: const Icon(Icons.send_rounded),
          label: Text(sent == null ? t.sendToTeam : t.sendAgain),
        ),
    ];
  }
}

/// Deleting it for the team needs a question, because it cannot be taken back.
Future<bool> askToEnd(BuildContext context, TeamWaypoint w) async {
  final t = L10n.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.deleteAreaAsk(w.kind.title(t, w.name))),
      content: Text(t.deleteTeamNote),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.deleteForTeam),
        ),
      ],
    ),
  );
  return yes ?? false;
}
