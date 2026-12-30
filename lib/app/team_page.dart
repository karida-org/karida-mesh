import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'create_team_screen.dart';
import 'invite_screen.dart';
import 'join_screen.dart';
import 'other_teams_screen.dart';
import 'person_list.dart';
import 'safety/blocked_screen.dart';
import 'widgets.dart';

class TeamPage extends StatelessWidget {
  const TeamPage(this.c, {super.key});
  final AppController c;

  Widget _actions(BuildContext context, L10n t) {
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
    final more = c.isReady && c.data!.channels.length > 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: c.isReady ? () => open(JoinScreen(c)) : null,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: Text(t.joinTeam),
          ),
          OutlinedButton.icon(
            onPressed: c.isReady ? () => open(CreateTeamScreen(c)) : null,
            icon: const Icon(Icons.group_add_outlined),
            label: Text(t.createTeam),
          ),
          OutlinedButton.icon(
            onPressed: c.isReady ? () => open(InviteScreen(c)) : null,
            icon: const Icon(Icons.person_add_alt_rounded),
            label: Text(t.invite),
          ),
          if (more)
            OutlinedButton.icon(
              onPressed: () => open(OtherTeamsScreen(c)),
              icon: const Icon(Icons.layers_outlined),
              label: Text(t.otherTeams),
            ),
          if (c.blocked.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => open(BlockedScreen(c)),
              icon: const Icon(Icons.block_rounded),
              label: Text(t.blockedPeople),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final d = c.current;
    final title = d?.channelId == null
        ? t.tabTeam
        : d!.channelName.isNotEmpty
        ? d.channelName
        : d.isPublic
        ? t.standardChannel
        : t.unnamedTeam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageTitle(title),
        Expanded(child: PersonList(c, top: _top(context, t))),
      ],
    );
  }

  Widget _top(BuildContext context, L10n t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _actions(context, t),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        // Not "members": a device hears others too.
        child: Text(
          t.people,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: MeshColors.of(context).heading,
          ),
        ),
      ),
    ],
  );
}
