import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../app_controller.dart';
import 'block_person.dart';

/// What somebody can do about another person.
class PersonMenu extends StatelessWidget {
  const PersonMenu(this.c, this.num, {this.color, super.key});
  final AppController c;
  final int num;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return PopupMenuButton<void Function()>(
      tooltip: t.personMenu,
      icon: Icon(Icons.more_vert_rounded, color: color),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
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
