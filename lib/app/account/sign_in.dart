import 'package:flutter/foundation.dart';
import 'package:gotrue/gotrue.dart';

import 'account_controller.dart';
import 'typed_text.dart';

enum SignInStep { email, noAccount, code }

enum SignInProblem {
  badEmail,
  wrongCode,
  tooManyTries,
  justSent,
  tooManyEmails,
  offline,
  other,
}

/// The steps from the email address to the code. Kept while the app runs, so
/// that people can look into their emails and come back.
class SignIn extends ChangeNotifier {
  SignIn(this._account);
  final AccountController _account;

  /// The server sends one address not more than one email in this time.
  static const pause = Duration(seconds: 60);

  SignInStep step = SignInStep.email;
  String email = '';
  bool busy = false;
  SignInProblem? problem;

  /// Emails for this address. Only the code of the newest one works.
  int sent = 0;
  DateTime? _sentAt;
  bool _create = false;

  int get secondsLeft {
    final at = _sentAt;
    if (at == null) return 0;
    final gone = _account.clock().difference(at);
    // The clock of the phone was changed.
    if (gone.isNegative) return 0;
    return gone >= pause ? 0 : (pause - gone).inSeconds.clamp(1, 60);
  }

  Future<void> start(String typed, String language) async {
    if (busy) return;
    final address = cleanEmail(typed);
    if (!isEmail(address)) {
      problem = SignInProblem.badEmail;
      return notifyListeners();
    }
    if (address != email) {
      email = address;
      sent = 0;
      _sentAt = null;
      _create = false;
    } else if (secondsLeft > 0) {
      // The person went back. The code is still on its way.
      step = SignInStep.code;
      problem = null;
      return notifyListeners();
    }
    await _send(language);
  }

  /// After the person accepted the terms and the privacy policy.
  Future<void> createAccount(String language) {
    _create = true;
    return _send(language);
  }

  Future<void> sendAgain(String language) async {
    if (secondsLeft == 0) await _send(language);
  }

  Future<void> _send(String language) => _run(() async {
    await _account.requestCode(email, create: _create, language: language);
    _sentAt = _account.clock();
    sent++;
    step = SignInStep.code;
  });

  Future<void> check(String typed, String language) => _run(() async {
    await _account.checkCode(email, cleanCode(typed), language: language);
    _forget();
  });

  void otherAddress() {
    if (busy) return;
    step = SignInStep.email;
    problem = null;
    notifyListeners();
  }

  void typing() {
    if (problem == null) return;
    problem = null;
    notifyListeners();
  }

  void _forget() {
    step = SignInStep.email;
    email = '';
    sent = 0;
    _sentAt = null;
    _create = false;
  }

  Future<void> _run(Future<void> Function() work) async {
    if (busy) return;
    busy = true;
    problem = null;
    notifyListeners();
    try {
      await work();
    } catch (e) {
      _failed(e);
    }
    busy = false;
    if (!_disposed) notifyListeners();
  }

  void _failed(Object e) {
    final code = e is AuthException ? e.code : null;
    final status = e is AuthException ? e.statusCode : null;
    if (code == 'otp_disabled' && !_create) {
      step = SignInStep.noAccount;
      return;
    }
    // The text of the error can hold the address, so only the code.
    _account.log.add('account_sign_in_failed', {
      'reason': '${e.runtimeType}',
      'code': ?code,
      'status': ?status,
    });
    final checking = step == SignInStep.code;
    if (code == 'over_email_send_rate_limit') {
      final wait = RegExp(r'after (\d+) second')
          .firstMatch((e as AuthException).message);
      if (wait == null) {
        problem = SignInProblem.tooManyEmails;
        return;
      }
      // This address got an email a moment ago, for example because the answer
      // to an earlier try got lost.
      final left = Duration(seconds: int.parse(wait.group(1)!));
      _sentAt = _account.clock().subtract(pause - left);
      sent++;
      step = SignInStep.code;
      problem = SignInProblem.justSent;
      return;
    }
    problem = switch (code) {
      'otp_expired' => SignInProblem.wrongCode,
      'email_address_invalid' ||
      'validation_failed' when !checking => SignInProblem.badEmail,
      _ when e is AuthRetryableFetchException => SignInProblem.offline,
      _ when status == '429' => SignInProblem.tooManyTries,
      // Not from the server, for example the page of a public Wi-Fi.
      _ when e is AuthUnknownException => SignInProblem.offline,
      _ => SignInProblem.other,
    };
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
