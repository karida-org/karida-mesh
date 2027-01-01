import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../page_width.dart';
import 'account_controller.dart';
import 'account_parts.dart';
import 'delete_account.dart';
import 'sign_in_view.dart';
import 'terms_box.dart';

/// Sign in, or see who is signed in. Nothing in the app needs this.
class AccountScreen extends StatelessWidget {
  const AccountScreen(this.account, {super.key});
  final AccountController account;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(L10n.of(context).account)),
    body: PageArea(
      child: ListenableBuilder(
        listenable: account,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            switch (account.state) {
              AccountState.loading => const LinearProgressIndicator(),
              AccountState.signedOut => SignInView(account),
              AccountState.signedIn => _SignedIn(account),
            },
          ],
        ),
      ),
    ),
  );
}

class _SignedIn extends StatelessWidget {
  const _SignedIn(this.account);
  final AccountController account;

  Future<void> _signOut(BuildContext context) async {
    final t = L10n.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.signOutQuestion),
        content: Text(t.signOutNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.signOut),
          ),
        ],
      ),
    );
    if (yes ?? false) await account.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Parts([
      MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Muted(t.signedInAs),
            Text(
              account.email ?? '-',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      ...switch (account.setup) {
        AccountSetup.done => const [],
        AccountSetup.working => const [LinearProgressIndicator()],
        AccountSetup.open => [
          ProblemText(t.setupOpen),
          FilledButton(onPressed: account.finishSetup, child: Text(t.tryAgain)),
        ],
        AccountSetup.needsTerms => [
          Text(t.setupTerms),
          TermsBox(
            button: t.acceptTerms,
            onAccepted: () => account.finishSetup(
              acceptedAt: account.clock(),
              language: languageOf(context),
            ),
          ),
        ],
      },
      Text(t.staysSignedIn),
      Text(t.accountNoSync),
      OutlinedButton(
        onPressed: () => _signOut(context),
        child: Text(t.signOut),
      ),
      DeleteAccount(account.deletePage),
    ]);
  }
}
