import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/radio_snapshot.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'device_line.dart';
import 'chat_view.dart';
import 'safety/person_menu.dart';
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
  const PersonList(this.c, {this.top, super.key});
  final AppController c;

  /// Scrolls with the list: with large text there is little room.
  final Widget? top;

  /// From then on the time is shown as a warning.
  static const _long = Duration(minutes: 30);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final people = c.others;
    if (people.isEmpty) {
      final note = EmptyNote(t.noPeople);
      return top == null ? note : ListView(children: [top!, note]);
    }
    final first = top == null ? 0 : 1;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: people.length + first,
      separatorBuilder: (_, i) => i < first
          ? const SizedBox.shrink()
          : Divider(height: 1, color: m.line),
      itemBuilder: (context, i) {
        if (i < first) return top!;
        final p = people[i - first];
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
            [
              if (c.blocked.containsKey(p.num)) t.blockedTag,
              heardText(t, p.lastHeard),
            ].join(' · '),
            style: TextStyle(color: old ? m.warning : m.muted),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (c.unseen(c.personTalk(p.num)) case final n when n > 0)
                NewCount(n),
              if (p.battery case final b?) Text(batteryText(t, b)),
            ],
          ),
          onTap: () => tapPerson(context, c, p),
        );
      },
    );
  }
}

/// Opens the messages with this person, or says why that is not possible.
void tapPerson(BuildContext context, AppController c, Peer p) {
  final t = L10n.of(context);
  // With somebody blocked the messages are hidden, but there is the button to
  // undo it.
  if (!p.hasKey &&
      !c.blocked.containsKey(p.num) &&
      c.personMessages(p.num).isEmpty) {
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
  openPerson(context, c, p.num);
}

/// Opens the messages with one person.
void openPerson(BuildContext context, AppController c, int num) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: Text(c.peers[num]?.label ?? RadioSnapshot.idOf(num)),
          actions: [PersonMenu(c, num)],
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: c,
            builder: (_, _) => Column(
              children: [
                DeviceLine(c),
                Expanded(
                  child: LowRoom(
                    builder: (_, _, tight) =>
                        ChatView(c, person: num, low: tight),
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
