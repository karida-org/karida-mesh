import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import 'account_parts.dart';

/// The terms and the privacy policy to read, and the button to go on. It works
/// only after the person agreed.
class TermsBox extends StatefulWidget {
  const TermsBox({
    required this.button,
    required this.onAccepted,
    this.busy = false,
    super.key,
  });
  final String button;
  final VoidCallback onAccepted;
  final bool busy;

  @override
  State<TermsBox> createState() => _TermsBoxState();
}

class _TermsBoxState extends State<TermsBox> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final site = languageOf(context) == 'ja' ? 'karida.jp' : 'karida.info';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Page(t.terms, site, 'terms'),
        _Page(t.privacy, site, 'privacy'),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.agreeTerms),
          value: _agreed,
          onChanged: widget.busy
              ? null
              : (v) => setState(() => _agreed = v ?? false),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _agreed && !widget.busy ? widget.onAccepted : null,
          child: Text(widget.button),
        ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page(this.title, this.site, this.path);
  final String title;
  final String site;
  final String path;

  Future<void> _open() async {
    try {
      await launchUrl(
        Uri.https(site, path),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return; // No browser. The address is on the screen.
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text('$site/$path'),
      trailing: const Icon(Icons.open_in_new_rounded),
      onTap: _open,
    ),
  );
}
