import 'package:material_ui/material_ui.dart';

import '../../data/message.dart';
import '../../l10n/app_localizations.dart';
import '../app_controller.dart';
import 'block_person.dart';
import 'report_message.dart';

/// What somebody can do about another person.
class PersonMenu extends StatelessWidget {
  const PersonMenu(this.c, this.num, {this.message, super.key});
  final AppController c;
  final int num;

  /// The one the button is next to.
  final Message? message;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return PopupMenuButton<void Function()>(
      tooltip: t.personMenu,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => reportPerson(context, c, num, message: message),
          child: Text(message == null ? t.reportPerson : t.reportMessage),
        ),
        if (c.blocked.containsKey(num))
          PopupMenuItem(value: () => c.unblock(num), child: Text(t.unblock))
        else
          PopupMenuItem(
            value: () => askToBlock(context, c, num),
            child: Text(t.blockPerson),
          ),
      ],
    );
  }
}
