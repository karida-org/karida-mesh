import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'chat_view.dart';
import 'person_list.dart';
import 'widgets.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage(this.c, {required this.visible, super.key});
  final AppController c;
  final bool visible;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  bool _team = true;

  @override
  Widget build(BuildContext context) => LowRoom(builder: _page);

  Widget _page(BuildContext context, bool low, bool tight) {
    final t = L10n.of(context);
    final d = widget.c.current;
    final public = d?.channelId != null && d!.channelName.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!low) PageTitle(t.tabMessages),
        if (!low)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  label: _label(
                    t.teamEverybody,
                    widget.c.unseen(widget.c.teamTalk),
                  ),
                ),
                ButtonSegment(
                  value: false,
                  label: _label(
                    t.toOnePerson,
                    widget.c.unseenTotal - widget.c.unseen(widget.c.teamTalk),
                  ),
                ),
              ],
              selected: {_team},
              onSelectionChanged: (s) => setState(() => _team = s.first),
            ),
          ),
        if (_team && public && !low)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              t.standardChannelNote,
              style: TextStyle(color: MeshColors.of(context).warning),
            ),
          ),
        Expanded(
          key: const ValueKey('talk'),
          child: _team
              ? ChatView(widget.c, low: tight, visible: widget.visible)
              : PersonList(widget.c),
        ),
      ],
    );
  }

  static Widget _label(String text, int unseen) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Flexible(child: Text(text)),
      if (unseen > 0) NewCount(unseen),
    ],
  );
}
