import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_localizations.dart';
import '../team/team_link.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'join_confirm_screen.dart';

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
                    child: _Camera(_found),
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
          ],
        ),
      ),
    );
  }
}

class _Camera extends StatefulWidget {
  const _Camera(this.found);
  final ValueChanged<String> found;

  @override
  State<_Camera> createState() => _CameraState();
}

class _CameraState extends State<_Camera> {
  final _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return MobileScanner(
      controller: _scanner,
      onDetect: (codes) {
        for (final c in codes.barcodes) {
          if (c.rawValue case final text?) return widget.found(text);
        }
      },
      errorBuilder: (context, e) => ColoredBox(
        color: MeshColors.of(context).skyTint,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      e.errorCode == MobileScannerErrorCode.permissionDenied
                          ? t.cameraRefused
                          : t.noCamera,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                // After allowing the camera in the settings of the phone.
                TextButton(
                  onPressed: () =>
                      _scanner.start().catchError((Object _) => null),
                  child: Text(t.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
