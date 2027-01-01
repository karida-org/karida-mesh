import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../report/error_reports.dart';
import '../theme/mesh_theme.dart';
import 'page_width.dart';
import 'phone.dart';
import 'safety/chat_rules.dart';
import 'safety/report_message.dart';

/// Version, licences and the notices we owe to others.
class AboutScreen extends StatefulWidget {
  const AboutScreen(this.reports, {super.key});
  final ErrorReports reports;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final _version = Phone.info().then((i) => i['version'] as String?);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final muted = TextStyle(color: MeshColors.of(context).muted);
    return Scaffold(
      appBar: AppBar(title: Text(t.aboutApp)),
      body: PageArea(
        child: FutureBuilder(
          future: _version,
          builder: (context, version) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _heading('Karida Mesh'),
              if (version.data case final v?) Text(t.version(v)),
              const Text('© 2026 Karida'),
              const SizedBox(height: 12),
              Text(t.aboutLicence),
              _Link(t.sourceCode, 'karida-org/karida-mesh'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.allLicences),
                subtitle: Text(t.allLicencesNote),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Karida Mesh',
                  applicationVersion: version.data,
                  applicationLegalese: '© 2026 Karida, GPL-3.0',
                ),
              ),
              if (widget.reports.available)
                ListenableBuilder(
                  listenable: widget.reports,
                  builder: (_, _) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.errorReports),
                    subtitle: Text(t.errorReportsNote),
                    value: widget.reports.allowed ?? false,
                    onChanged: (v) => widget.reports.answer(send: v),
                  ),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.rulesTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showRules(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.contact),
                subtitle: const Text(supportAddress),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: writeToSupport,
              ),
              const SizedBox(height: 20),
              _heading('Meshtastic'),
              Text(t.aboutMeshtastic),
              _Link(t.messageDefinitions, 'meshtastic/protobufs'),
              const SizedBox(height: 8),
              Text(t.trademark, style: muted),
              const SizedBox(height: 12),
              Text(t.independent, style: muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: MeshColors.of(context).heading,
        ),
      ),
    ),
  );
}

/// Opens in the browser. The address is always shown, so that it also helps
/// on a phone where that does not work.
class _Link extends StatelessWidget {
  const _Link(this.title, this.path);
  final String title;
  final String path;

  Future<void> _open() async {
    try {
      await launchUrl(
        Uri.https('github.com', path),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return; // No browser.
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text('github.com/$path'),
      trailing: const Icon(Icons.open_in_new_rounded),
      onTap: _open,
    ),
  );
}
