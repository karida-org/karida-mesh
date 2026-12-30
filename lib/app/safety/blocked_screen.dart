import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../app_controller.dart';
import '../widgets.dart';

/// Everybody the user has blocked, to undo it. Also people the device has
/// forgotten.
class BlockedScreen extends StatelessWidget {
  const BlockedScreen(this.c, {super.key});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.blockedPeople)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => c.blocked.isEmpty
              ? EmptyNote(t.nobodyBlocked)
              : ListView(
                  children: [
                    for (final MapEntry(key: num, value: name)
                        in c.blocked.entries)
                      ListTile(
                        leading: Initial(name),
                        title: Text(name),
                        trailing: TextButton(
                          onPressed: () => c.unblock(num),
                          child: Text(
                            t.unblock,
                            semanticsLabel: '${t.unblock}: $name',
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(t.blockLimit),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
