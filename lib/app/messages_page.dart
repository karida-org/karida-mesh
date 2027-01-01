import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'chat_view.dart';
import 'page_width.dart';
import 'person_list.dart';
import 'widgets.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage(
    this.c, {
    required this.visible,
    required this.team,
    required this.onTeam,
    super.key,
  });
  final AppController c;
  final bool visible;

  /// The whole team, or one person.
  final bool team;
  final ValueChanged<bool> onTeam;

  @override
  Widget build(BuildContext context) => LowRoom(builder: _page);

  Widget _page(BuildContext context, bool low, bool tight) {
    final t = L10n.of(context);
    final d = c.current;
    final public = d?.channelId != null && d!.isPublic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!low) PageWidth(child: PageTitle(t.tabMessages)),
        if (!low)
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    label: _label(t.teamEverybody, c.unseen(c.teamTalk)),
                  ),
                  ButtonSegment(
                    value: false,
                    label: _label(
                      t.toOnePerson,
                      c.unseenTotal - c.unseen(c.teamTalk),
                    ),
                  ),
                ],
                selected: {team},
                onSelectionChanged: (s) => onTeam(s.first),
              ),
            ),
          ),
        if (team && public && !low)
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Text(
                t.standardChannelNote,
                style: TextStyle(color: MeshColors.of(context).warning),
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('talk'),
          child: team
              ? ChatView(
                  c,
                  // Nothing written in the demo goes to a real team.
                  key: ValueKey(c.isDemo),
                  low: tight,
                  visible: visible,
                )
              : PageWidth(child: PersonList(c)),
        ),
      ],
    );
  }

  static Widget _label(String text, int unseen) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Flexible(child: Text(text)),
      if (unseen > 0) NewCount(unseen),
    ],
  );
}
