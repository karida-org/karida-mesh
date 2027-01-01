import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/message.dart';
import '../data/messenger.dart';
import '../l10n/app_localizations.dart';
import '../radio/radio_snapshot.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'close_keyboard.dart';
import 'page_width.dart';
import 'safety/block_person.dart';
import 'safety/chat_rules.dart';
import 'safety/person_menu.dart';
import 'waypoint_card.dart';
import 'widgets.dart';

/// The messages of the team, or with one [person], and the field to write.
class ChatView extends StatefulWidget {
  const ChatView(
    this.c, {
    this.person,
    this.low = false,
    this.visible = true,
    super.key,
  });
  final AppController c;

  /// Little height, see [LowRoom].
  final bool low;

  /// False while another tab or screen covers it.
  final bool visible;
  final int? person;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _text = TextEditingController();
  AppController get c => widget.c;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _tooLong =>
      utf8.encode(_text.text.trim()).length > Messenger.maxBytes;

  bool get _canSend =>
      c.canSend && (widget.person == null || _peer?.hasKey == true);

  Peer? get _peer => c.peers[widget.person];

  /// Also false if another app has changed the team in the meantime.
  Future<bool> _agreed() async {
    final team = c.teamTalk;
    return await askForRules(context, c) &&
        mounted &&
        _canSend &&
        c.teamTalk == team;
  }

  Future<void> _send(String text, {bool typed = false}) async {
    if (!_canSend || text.isEmpty) return;
    if (!await _agreed()) return;
    // Only now, so that the text stays if somebody does not agree.
    if (typed) setState(_text.clear);
    await c.send(text, to: widget.person == null ? null : _peer);
  }

  Future<void> _sendAgain(Message m) async {
    if (!await _agreed()) return;
    await c.sendAgain(m, to: widget.person == null ? null : _peer);
  }

  bool get _isRead =>
      widget.visible && c.isRead && (ModalRoute.of(context)?.isCurrent ?? true);

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    final list = person == null ? c.teamMessages : c.personMessages(person);
    final blocked = person != null && c.blocked.containsKey(person);
    final t = L10n.of(context);
    final talk = person == null ? c.teamTalk : c.personTalk(person);
    if (talk != null && _isRead && c.unseen(talk) > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // A tap on a notification may have opened something else by now.
        if (mounted && _isRead) c.markSeen(talk);
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: list.isEmpty
              ? (blocked ? const SizedBox() : EmptyNote(t.noMessages))
              : PageWidth(
                  child: ListView.builder(
                    reverse: true,
                    keyboardDismissBehavior: CloseKeyboard.onPull,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _Bubble(
                      c,
                      list[list.length - 1 - i],
                      c.peers[list[list.length - 1 - i].from]?.label,
                      onRetry: _canSend && !blocked ? _sendAgain : null,
                    ),
                  ),
                ),
        ),
        blocked
            ? BlockedNote(c, person, low: widget.low)
            : _composer(context, t),
      ],
    );
  }

  Widget _composer(BuildContext context, L10n t) {
    final m = MeshColors.of(context);
    final why = !c.isReady
        ? t.connectToSend
        : !c.data!.canSend
        ? t.notSetUp
        : (_canSend || widget.low ? null : t.noKeyNow);
    return Material(
      color: Theme.of(context).cardTheme.color,
      child: PageWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (why != null) Text(why, style: TextStyle(color: m.warning)),
              if (!widget.low)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final q in [t.quickOk, t.quickArrived, t.quickBreak])
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          onPressed: _canSend ? () => _send(q) : null,
                          child: Text(q),
                        ),
                    ],
                  ),
                ),
              Row(
                // Keeps the text and the keyboard when the rows above disappear.
                key: const ValueKey('write'),
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 8,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      onChanged: (_) => setState(() {}),
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: t.writeMessage,
                        errorText: _tooLong ? t.tooLong : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: t.send,
                    constraints: const BoxConstraints(
                      minWidth: 50,
                      minHeight: 50,
                    ),
                    onPressed:
                        _canSend && !_tooLong && _text.text.trim().isNotEmpty
                        ? () => _send(_text.text.trim(), typed: true)
                        : null,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
              if (!widget.low)
                Text(
                  t.noEmergency,
                  style: TextStyle(fontSize: 13, color: m.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.app, this.m, this.name, {this.onRetry});
  final AppController app;
  final Message m;
  final String? name;
  final void Function(Message)? onRetry;

  static String _when(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today =
        time.year == now.year && time.month == now.month && time.day == now.day;
    final clock = DateFormat.Hm(locale).format(time);
    return today ? clock : '${DateFormat.Md(locale).format(time)} $clock';
  }

  String _state(L10n t) => switch (m.delivery!) {
    Delivery.sending => t.dSending,
    Delivery.sent => t.dSent,
    Delivery.passedOn => t.dPassedOn,
    Delivery.received => t.dReceived,
    Delivery.failed =>
      m.talk.startsWith('c:') ? t.dFailedTeam : t.dFailedPerson,
  };

  /// Next to the message, because nobody finds a long press.
  Widget _withMenu(Widget text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: text),
      PersonMenu(app, m.from, message: m),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = Theme.of(context).colorScheme;
    final c = MeshColors.of(context);
    final mine = m.isMine;
    final failed = m.delivery == Delivery.failed;
    final when = _when(context, m.time);
    final small = TextStyle(fontSize: 14, color: failed ? s.error : c.muted);
    const r = Radius.circular(20), corner = Radius.circular(6);
    final text = m.waypoint != null
        ? WaypointCard(app, m)
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: mine ? s.primary : Theme.of(context).cardTheme.color,
              border: mine ? null : Border.all(color: c.line),
              borderRadius: BorderRadius.only(
                topLeft: r,
                topRight: r,
                bottomLeft: mine ? r : corner,
                bottomRight: mine ? corner : r,
              ),
            ),
            child: Text(
              m.text,
              style: TextStyle(
                fontSize: 17,
                color: mine ? s.onPrimary : s.onSurface,
              ),
            ),
          );
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        // The button next to it does not make the message narrower.
        constraints: BoxConstraints(maxWidth: mine ? 310 : 358),
        margin: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          spacing: 3,
          children: [
            if (!mine) Text('${name ?? '?'} · $when', style: small),
            if (mine) text else _withMenu(text),
            if (mine)
              Text(
                '${_state(t)} · $when',
                textAlign: TextAlign.end,
                style: small,
              ),
            if (failed && onRetry != null)
              TextButton(
                onPressed: () => onRetry!(m),
                child: Text(t.sendAgain),
              ),
          ],
        ),
      ),
    );
  }
}
