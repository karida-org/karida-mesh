import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../radio/device_settings.dart';
import '../team/team_link.dart';
import 'app_controller.dart';
import 'join_confirm_screen.dart';
import 'page_width.dart';
import 'team_text.dart';
import 'widgets.dart';

/// The channels on the device that are not in use, to switch to one of them or
/// to remove it.
class OtherTeamsScreen extends StatelessWidget {
  const OtherTeamsScreen(this.c, {super.key});
  final AppController c;

  /// Each one once: after an interrupted change one can be there twice.
  static List<ChannelSettings> _others(DeviceSettings d) {
    final seen = <String>{};
    final all = d.inUse.where((s) => seen.add(DeviceSettings.idOf(s)));
    return all.toList().skip(1).toList();
  }

  void _open(BuildContext context, ChannelSettings s, {bool remove = false}) =>
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => JoinConfirmScreen(
            c,
            TeamLink([s]),
            alreadyThere: true,
            remove: remove,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.otherTeams)),
      body: PageArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => c.isReady
              ? ListView(
                  children: [
                    for (final s in _others(c.data!.settings))
                      ListTile(
                        leading: Initial(teamName(t, s)),
                        title: Text(teamName(t, s)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.useTeam),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              tooltip: t.removeNamed(teamName(t, s)),
                              onPressed: () => _open(context, s, remove: true),
                            ),
                          ],
                        ),
                        onTap: () => _open(context, s),
                      ),
                  ],
                )
              : EmptyNote(t.deviceNeeded),
        ),
      ),
    );
  }
}
