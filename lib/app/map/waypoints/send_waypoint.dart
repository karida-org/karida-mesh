import 'package:material_ui/material_ui.dart';

import '../../../data/team_waypoint.dart';
import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../app_controller.dart';
import '../../safety/chat_rules.dart';
import '../../sideways.dart';
import '../../team_text.dart';
import '../map_panel.dart';
import '../sheet_title.dart';
import 'waypoint_kinds.dart';

/// How long the team sees a waypoint.
enum ShowUntil {
  /// Until midnight. Late in the evening that would be too short.
  today,
  threeDays,
  never;

  static bool _late(DateTime now) => now.hour >= 23;

  DateTime? from(DateTime now) => switch (this) {
    never => null,
    today => _endOf(now, _late(now) ? 1 : 0),
    threeDays => _endOf(now, _late(now) ? 3 : 2),
  };

  static DateTime _endOf(DateTime now, int days) =>
      DateTime(now.year, now.month, now.day + days, 23, 59);

  String word(L10n t, DateTime now) => switch (this) {
    never => t.untilNone,
    today => _late(now) ? t.untilTomorrow : t.untilToday,
    threeDays => t.untilDays,
  };

  /// What comes closest to what was chosen before.
  static ShowUntil of(TeamWaypoint? w) => switch (w) {
    null => today,
    TeamWaypoint(until: null) => never,
    TeamWaypoint(:final until?) =>
      until.isAfter(today.from(DateTime.now())!) ? threeDays : today,
  };
}

/// What the team gets, and for how long.
class SendOptions extends StatelessWidget {
  const SendOptions({
    required this.team,
    required this.name,
    required this.note,
    required this.until,
    required this.onUntil,
    this.ofPlan = false,
    super.key,
  });
  final String team, name, note;
  final ShowUntil until;
  final ValueChanged<ShowUntil> onUntil;

  /// A point of a plan.
  final bool ofPlan;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final now = DateTime.now();
    final shortName = TeamWaypoint.fitting(name, TeamWaypoint.maxName);
    final shortNote = TeamWaypoint.fitting(note, TeamWaypoint.maxNote);
    final cut = shortName != name.trim() || shortNote != note.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(t.sendsExact(team)),
        if (ofPlan) Text(t.planSendRest),
        if (cut)
          Text(
            t.shortened(
              [shortName, shortNote].where((s) => s.isNotEmpty).join(' / '),
            ),
            style: TextStyle(color: MeshColors.of(context).warning),
          ),
        Text(
          t.waypointUntil,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        SegmentedButton<ShowUntil>(
          showSelectedIcon: false,
          segments: [
            for (final u in ShowUntil.values)
              ButtonSegment(value: u, label: Text(u.word(t, now))),
          ],
          selected: {until},
          onSelectionChanged: (s) => onUntil(s.first),
        ),
      ],
    );
  }
}

/// One question, then the waypoint goes to the team.
Future<void> askToSend(
  BuildContext context,
  AppController c,
  Waypoint w,
) async {
  final talk = c.teamTalk;
  final until = await showPanel<ShowUntil>(
    context,
    builder: (_) => _SendSheet(c, w),
  );
  if (until == null || !context.mounted) return;
  if (!await askForRules(context, c)) return;
  if (!context.mounted) return;
  // Another app may have changed the team in the meantime.
  await sendNow(context, c, c.teamTalk == talk ? w : null, until);
}

/// Sends [w], or tells that it was not sent. [context] may close meanwhile.
Future<void> sendNow(
  BuildContext context,
  AppController c,
  Waypoint? w,
  ShowUntil until,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = L10n.of(context);
  if (w != null && await c.sendWaypoint(w, until: until.from(DateTime.now()))) {
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(t.waypointNotSent)));
}

class _SendSheet extends StatefulWidget {
  const _SendSheet(this.c, this.w);
  final AppController c;
  final Waypoint w;

  @override
  State<_SendSheet> createState() => _SendSheetState();
}

class _SendSheetState extends State<_SendSheet> {
  late ShowUntil _until = ShowUntil.of(widget.c.sentToTeam(widget.w));
  late final String? _talk = widget.c.teamTalk;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final t = L10n.of(context);
      final c = widget.c;
      final ok = c.waypointProblem == null && c.teamTalk == _talk;
      final side = isSideways(context);
      final send = FilledButton.icon(
        onPressed: ok ? () => Navigator.pop(context, _until) : null,
        icon: const Icon(Icons.send_rounded),
        label: Text(t.send),
      );
      final cancel = TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(t.cancel),
      );
      return PanelBody(
        top: 20,
        // Little height: side by side.
        main: side
            ? Row(
                spacing: 12,
                children: [
                  Expanded(child: cancel),
                  Expanded(child: send),
                ],
              )
            : send,
        after: [if (!side) cancel],
        children: [
          if (side)
            SheetTitle(t.sendToTeamAsk)
          else
            Text(
              t.sendToTeamAsk,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: MeshColors.of(context).heading,
              ),
            ),
          Text(widget.w.title(t), style: const TextStyle(fontSize: 16)),
          if (c.current case final device?)
            SendOptions(
              team: teamOf(t, device),
              name: widget.w.name,
              note: widget.w.note,
              until: _until,
              ofPlan: widget.w.id < 0,
              onUntil: (u) => setState(() => _until = u),
            ),
          if (!ok)
            Text(
              t.connectToSend,
              style: TextStyle(color: MeshColors.of(context).warning),
            ),
        ],
      );
    },
  );
}
