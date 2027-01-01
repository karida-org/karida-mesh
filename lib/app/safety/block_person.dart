import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import '../app_controller.dart';
import '../page_width.dart';

/// Says what blocking does and what it cannot do, then blocks.
Future<void> askToBlock(BuildContext context, AppController c, int num) async {
  final t = L10n.of(context);
  final name = c.peers[num]?.label ?? RadioSnapshot.idOf(num);
  final yes = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.blockAsk(name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [Text(t.blockWhat), Text(t.blockLimit)],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(x, false),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.block),
        ),
      ],
    ),
  );
  if (yes ?? false) c.block(num);
}

/// Instead of the field to write, in the messages with somebody blocked.
class BlockedNote extends StatelessWidget {
  const BlockedNote(this.c, this.num, {this.low = false, super.key});
  final AppController c;
  final int num;

  /// Little room: only the button.
  final bool low;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Material(
      color: Theme.of(context).cardTheme.color,
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (!low)
                Text(
                  t.blockedNote,
                  style: TextStyle(color: MeshColors.of(context).muted),
                ),
              OutlinedButton(
                onPressed: () => c.unblock(num),
                child: Text(t.unblock),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
