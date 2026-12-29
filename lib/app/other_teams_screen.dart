import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../team/team_link.dart';
import 'app_controller.dart';
import 'join_confirm_screen.dart';
import 'team_text.dart';
import 'widgets.dart';

/// The channels on the device that are not in use, to switch to one of them.
class OtherTeamsScreen extends StatelessWidget {
  const OtherTeamsScreen(this.c, {super.key});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.otherTeams)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => c.isReady
              ? ListView(
                  children: [
                    for (final s in c.data!.settings.inUse.skip(1))
                      ListTile(
                        leading: Initial(teamName(t, s)),
                        title: Text(teamName(t, s)),
                        trailing: Text(t.useTeam),
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => JoinConfirmScreen(
                              c,
                              TeamLink([s]),
                              alreadyThere: true,
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              : EmptyNote(t.deviceNeeded),
        ),
      ),
    );
  }
}
