import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'person_list.dart';
import 'widgets.dart';

class TeamPage extends StatelessWidget {
  const TeamPage(this.c, {super.key});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final d = c.current;
    final title = d?.channelId == null
        ? t.tabTeam
        : (d!.channelName.isEmpty ? t.standardChannel : d.channelName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageTitle(title),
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
        Expanded(child: PersonList(c)),
      ],
    );
  }
}
