import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../backup/backup_scope.dart';
import 'account_parts.dart';

/// The way to delete the account. Google Play and the App Store want it in every
/// app that can create one. Only Karida Cloud can delete everything, so this
/// opens its page.
class DeleteAccount extends StatelessWidget {
  const DeleteAccount(this.page, {super.key});
  final Uri page;

  Future<void> _ask(BuildContext context) async {
    final t = L10n.of(context);
    final saves = BackupScope.exists(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.deleteAccountQuestion),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(t.deleteAccountWhat),
            if (saves) Text(t.backupWithAccount),
            Muted('${page.host}${page.path}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => _open(context),
            child: Text(t.deleteAccountOpen),
          ),
        ],
      ),
    );
  }

  /// Without a browser the dialog stays, with the address to type elsewhere.
  Future<void> _open(BuildContext context) async {
    try {
      final opened = await launchUrl(
        page,
        mode: LaunchMode.externalApplication,
      );
      if (opened && context.mounted) Navigator.of(context).pop();
    } on PlatformException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: Theme.of(context).colorScheme.error,
    ),
    onPressed: () => _ask(context),
    child: Text(L10n.of(context).deleteAccount),
  );
}
