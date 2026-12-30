import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../team/new_team.dart';
import '../team/team_link.dart';
import 'app_controller.dart';
import 'join_confirm_screen.dart';
import 'qr_scanner.dart';

/// Scan the code of an invitation, or paste the link.
class JoinScreen extends StatefulWidget {
  const JoinScreen(this.c, {super.key});
  final AppController c;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  String? _problem;
  bool _done = false;

  void _found(String text) {
    if (_done || !mounted) return;
    final t = L10n.of(context);
    try {
      final link = TeamLink.parse(text);
      _done = true;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => JoinConfirmScreen(widget.c, link),
        ),
      );
    } on LinkRefused catch (e) {
      setState(
        () => _problem = switch (e.problem) {
          LinkProblem.notAnInvitation => t.notAnInvitation,
          LinkProblem.damaged => t.linkDamaged,
          LinkProblem.otherCountry => t.otherCountry,
          LinkProblem.unusualRadio => t.unusualRadio,
        },
      );
    }
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    if (!mounted) return;
    if (text.trim().isEmpty) {
      setState(() => _problem = L10n.of(context).nothingToPaste);
    } else {
      _found(text);
    }
  }

  /// Nobody is there who could show a code. Read like any other invitation.
  void _demoInvitation() {
    final c = widget.c;
    if (!c.isReady) return;
    final link = NewTeam.create('Hike (Demo)', c.data!.settings);
    _found('${link.toUri()}');
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.joinTeam)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(t.joinHint),
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: QrScanner(_found),
                  ),
                ),
              ),
            ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _problem!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste_rounded),
              label: Text(t.pasteLink),
            ),
            if (widget.c.isDemo) ...[
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _demoInvitation,
                child: Text(t.useDemoInvitation),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
