import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/team_waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../geo.dart';
import '../map_panel.dart';
import '../map_text.dart';
import 'waypoint_kinds.dart';
import 'waypoint_panel.dart';

/// "Today" for a waypoint that ends with the day, else the time.
String untilText(L10n t, DateTime? until) {
  if (until == null) return t.untilNone;
  final now = DateTime.now();
  final today = DateUtils.isSameDay(until, now);
  if (today && until.hour == 23 && until.minute == 59) return t.untilToday;
  return today
      ? DateFormat.Hm(t.localeName).format(until)
      : (until.year == now.year
                ? DateFormat.MMMd(t.localeName)
                : DateFormat.yMMMd(t.localeName))
            .add_Hm()
            .format(until);
}

/// Only the time if it was today.
String momentText(L10n t, DateTime at) =>
    (DateUtils.isSameDay(at, DateTime.now())
            ? DateFormat.Hm(t.localeName)
            : DateFormat.MMMd(t.localeName).add_Hm())
        .format(at);

/// A waypoint that somebody else in the team has set.
class TeamWaypointPanel extends StatelessWidget {
  const TeamWaypointPanel(
    this.w, {
    required this.who,
    required this.own,
    required this.onClose,
    required this.onKeep,
    required this.onHide,
    super.key,
  });
  final TeamWaypoint w;

  /// The name of the person who set it.
  final String who;
  final Spot? own;
  final VoidCallback onClose, onHide;

  /// Null: it cannot be kept, because it is made up or was kept before.
  final VoidCallback? onKeep;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return MapPanel(
      title: w.kind.title(t, w.name),
      lines: waypointLines(
        context,
        word: w.name.isEmpty ? null : w.kind.word(t),
        away: own == null ? null : awayText(t, own!, Place(w.lat, w.lon)),
      ),
      onClose: onClose,
      children: [
        if (w.note.isNotEmpty)
          Text(w.note, style: const TextStyle(fontSize: 16)),
        Column(
          children: [
            PanelRow(t.waypointBy, '$who · ${momentText(t, w.time)}'),
            PanelRow(t.waypointUntil, untilText(t, w.until)),
          ],
        ),
        Row(
          spacing: 12,
          children: [
            if (onKeep case final onKeep?)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onKeep,
                  icon: const Icon(Icons.place_outlined),
                  label: Text(t.keepForMe),
                ),
              ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onHide,
                icon: const Icon(Icons.visibility_off_outlined),
                label: Text(t.hideWaypoint),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
