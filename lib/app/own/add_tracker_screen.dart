import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../app_controller.dart';
import '../page_width.dart';
import '../person_list.dart';
import '../widgets.dart';
import 'own_trackers.dart';
import 'tracker_form.dart';

/// Which of the devices our device has heard belongs to the user?
class AddTrackerScreen extends StatelessWidget {
  const AddTrackerScreen(this.c, {super.key});
  final AppController c;

  Future<void> _choose(BuildContext context, Peer p) async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) =>
            TrackerForm(c, Tracker(p.num, p.label, TrackerKind.animal)),
      ),
    );
    if (saved == true && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.ownAdd)),
      body: PageArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) {
            final heard = [
              for (final p in c.others)
                if (c.trackers.of(p.num) == null) p,
            ];
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        t.ownChoose,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(t.ownChooseNote),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (heard.isEmpty) EmptyNote(t.ownNobody),
                for (final p in heard)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Initial(p.name),
                    title: Text(p.label),
                    subtitle: Text(heardText(t, p.lastHeard)),
                    onTap: () => unawaited(_choose(context, p)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
