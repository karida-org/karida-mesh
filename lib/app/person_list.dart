import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/radio_snapshot.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'chat_view.dart';
import 'widgets.dart';

String heardText(L10n t, DateTime? time) {
  if (time == null) return t.neverHeard;
  final d = DateTime.now().difference(time);
  if (d.inMinutes < 1) return t.justNow;
  if (d.inHours < 1) return t.minutesAgo(d.inMinutes);
  if (d.inDays < 1) return t.hoursAgo(d.inHours);
  return t.daysAgo(d.inDays);
}

/// Everybody our device has heard. A tap opens the messages with this person.
class PersonList extends StatelessWidget {
  const PersonList(this.c, {super.key});
  final AppController c;

  /// From then on the time is shown as a warning.
  static const _long = Duration(minutes: 30);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final people = c.others;
    if (people.isEmpty) return EmptyNote(t.noPeople);
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: people.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: m.line),
      itemBuilder: (context, i) {
        final p = people[i];
        final old =
            p.lastHeard == null ||
            DateTime.now().difference(p.lastHeard!) > _long;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: Initial(p.name),
          title: Text(
            p.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            heardText(t, p.lastHeard),
            style: TextStyle(color: old ? m.warning : m.muted),
          ),
          trailing: p.battery == null ? null : Text(batteryText(t, p.battery!)),
          onTap: () => _open(context, t, p),
        );
      },
    );
  }

  void _open(BuildContext context, L10n t, Peer p) {
    if (!p.hasKey && c.personMessages(p.num).isEmpty) {
      showDialog<void>(
        context: context,
        builder: (x) => AlertDialog(
          title: Text(t.noKeyTitle),
          content: Text(t.noKey(p.label)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(x), child: Text(t.close)),
          ],
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(p.label)),
          body: SafeArea(
            child: ListenableBuilder(
              listenable: c,
              builder: (_, _) => Column(
                children: [
                  LinkLine(c),
                  Expanded(
                    child: LowRoom(
                      builder: (_, _, tight) =>
                          ChatView(c, person: p.num, low: tight),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
