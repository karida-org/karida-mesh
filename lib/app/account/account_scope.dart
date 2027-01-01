import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../backup/backup_scope.dart';
import 'account_controller.dart';
import 'account_screen.dart';

/// Gives the account to the screens. A build without the settings for Karida
/// Cloud has none, and then the app does not mention it.
class AccountScope extends InheritedNotifier<AccountController> {
  const AccountScope(
    AccountController? account, {
    required super.child,
    super.key,
  }) : super(notifier: account);

  static AccountController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>()?.notifier;
}

/// The way to the account, on the page with the devices.
class AccountEntry extends StatelessWidget {
  const AccountEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    if (account == null) return const SizedBox.shrink();
    final t = L10n.of(context);
    final asks = BackupScope.of(context)?.asks ?? false;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(
          Icons.account_circle_outlined,
          color: MeshColors.of(context).muted,
        ),
        title: Text(t.account),
        subtitle: switch (account.state) {
          AccountState.loading => null,
          AccountState.signedIn => Text(switch (account.setup) {
            AccountSetup.done when asks => t.backupAsk,
            AccountSetup.done ||
            AccountSetup.working => account.email ?? t.signedInAs,
            AccountSetup.open || AccountSetup.needsTerms => t.setupShort,
          }),
          AccountState.signedOut => Text(
            account.signInAgain ? t.accountAgain : t.accountNone,
          ),
        },
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => AccountScreen(account))),
      ),
    );
  }
}
