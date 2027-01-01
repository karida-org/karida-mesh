import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../backup/backup_scope.dart';
import 'account_controller.dart';
import 'account_parts.dart';
import 'sign_in.dart';
import 'terms_box.dart';
import 'typed_text.dart';

/// Email address, then the code from the email.
class SignInView extends StatelessWidget {
  const SignInView(this.account, {super.key});
  final AccountController account;

  @override
  Widget build(BuildContext context) {
    final s = account.signIn;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => switch (s.step) {
        SignInStep.email => _EmailStep(account),
        SignInStep.noAccount => _NoAccountStep(s),
        SignInStep.code => _CodeStep(s),
      },
    );
  }
}

List<Widget> _status(BuildContext context, SignIn s) {
  final t = L10n.of(context);
  final text = switch (s.problem) {
    null => null,
    SignInProblem.badEmail => t.badEmail,
    SignInProblem.wrongCode => t.wrongCode,
    SignInProblem.tooManyTries => t.tooManyTries,
    SignInProblem.justSent => t.justSent,
    SignInProblem.tooManyEmails => t.tooManyEmails,
    SignInProblem.offline => t.accountOffline,
    SignInProblem.other => t.accountProblem,
  };
  return [
    if (text != null) ProblemText(text),
    if (s.busy) const LinearProgressIndicator(),
  ];
}

class _EmailStep extends StatefulWidget {
  const _EmailStep(this.account);
  final AccountController account;

  @override
  State<_EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends State<_EmailStep> {
  late final SignIn s = widget.account.signIn;
  late final _text = TextEditingController(
    text: s.email.isEmpty ? widget.account.email : s.email,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() => s.start(_text.text, languageOf(context));

  void _forget() {
    _text.clear();
    widget.account.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final again = widget.account.signInAgain;
    return Parts([
      if (again) Heading(t.accountAgain),
      Text(
        again
            ? t.accountEnded
            : BackupScope.of(context) == null
            ? t.accountIntro
            : t.backupIntro,
      ),
      Text(BackupScope.of(context) == null ? t.accountNoSync : t.backupBefore),
      TextField(
        controller: _text,
        enabled: !s.busy,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: t.emailLabel,
          helperText: t.codeByEmail,
          helperMaxLines: 4,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => s.typing(),
        onSubmitted: (_) => _send(),
      ),
      ..._status(context, s),
      FilledButton(onPressed: s.busy ? null : _send, child: Text(t.sendCode)),
      if (again)
        TextButton(
          onPressed: s.busy ? null : _forget,
          child: Text(t.staySignedOut),
        ),
    ]);
  }
}

class _NoAccountStep extends StatefulWidget {
  const _NoAccountStep(this.s);
  final SignIn s;

  @override
  State<_NoAccountStep> createState() => _NoAccountStepState();
}

class _NoAccountStepState extends State<_NoAccountStep> {
  /// First the question about another address: many people have an account
  /// with the one of their Google login, and would get a second, empty one.
  bool _create = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = widget.s;
    final other = OutlinedButton(
      onPressed: s.busy ? null : s.otherAddress,
      child: Text(t.otherAddress),
    );
    return Parts([
      if (_create) ...[
        Heading(t.newAccount),
        Text(s.email),
        TermsBox(
          button: t.createAccount,
          busy: s.busy,
          onAccepted: () => s.createAccount(languageOf(context)),
        ),
        ..._status(context, s),
        other,
      ] else ...[
        Heading(t.noAccountTitle),
        Text(t.noAccountText(s.email)),
        other,
        OutlinedButton(
          onPressed: () => setState(() => _create = true),
          child: Text(t.newAccount),
        ),
      ],
    ]);
  }
}

class _CodeStep extends StatefulWidget {
  const _CodeStep(this.s);
  final SignIn s;

  @override
  State<_CodeStep> createState() => _CodeStepState();
}

class _CodeStepState extends State<_CodeStep> {
  final _text = TextEditingController();
  late int _sent;

  // For the seconds until a new code can be sent.
  late final Timer _tick;
  bool _waiting = true;

  @override
  void initState() {
    super.initState();
    _sent = widget.s.sent;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_waiting) setState(() => _waiting = widget.s.secondsLeft > 0);
    });
  }

  @override
  void didUpdateWidget(_CodeStep old) {
    super.didUpdateWidget(old);
    _waiting = true;
    if (_sent == widget.s.sent) return;
    _sent = widget.s.sent;
    _text.clear(); // The old code no longer works.
  }

  @override
  void dispose() {
    _tick.cancel();
    _text.dispose();
    super.dispose();
  }

  void _check() {
    if (isCode(cleanCode(_text.text))) {
      widget.s.check(_text.text, languageOf(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = widget.s;
    final left = s.secondsLeft;
    return Parts([
      Semantics(liveRegion: true, child: Text(t.codeSent(s.email))),
      if (s.sent > 1) Text(t.newestCode),
      TextField(
        controller: _text,
        enabled: !s.busy,
        autofocus: true,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        textInputAction: TextInputAction.done,
        style: const TextStyle(fontSize: 22, letterSpacing: 4),
        decoration: InputDecoration(
          labelText: t.codeLabel,
          helperText: t.codeNote,
          helperMaxLines: 8,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          s.typing();
          setState(() {});
        },
        onSubmitted: (_) => _check(),
      ),
      ..._status(context, s),
      FilledButton(
        onPressed: s.busy || !isCode(cleanCode(_text.text)) ? null : _check,
        child: Text(t.signIn),
      ),
      OutlinedButton(
        onPressed: s.busy || left > 0
            ? null
            : () => s.sendAgain(languageOf(context)),
        child: Text(left > 0 ? t.newCodeIn(left) : t.newCode),
      ),
      TextButton(
        onPressed: s.busy ? null : s.otherAddress,
        child: Text(t.otherAddress),
      ),
    ]);
  }
}
