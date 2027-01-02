import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:gotrue/gotrue.dart';
import 'package:http/http.dart' as http;

import '../../log/app_log.dart';
import 'account_row.dart';
import 'cloud_client.dart';
import 'cloud_settings.dart';
import 'session_store.dart';
import 'sign_in.dart';

enum AccountState { loading, signedOut, signedIn }

/// What is left to do after signing in, see [AccountRow].
enum AccountSetup { done, working, open, needsTerms }

/// The login of this phone. "Signed in" means that there is a login on the
/// phone. It does not matter if it has expired: it is renewed when there is
/// internet, and until then nothing changes for the person.
///
/// The log never gets an email address, a code, a key or the text of an error,
/// because these can be part of it.
class AccountController extends ChangeNotifier with WidgetsBindingObserver {
  AccountController(
    CloudSettings settings, {
    required Directory folder,
    required this.log,
    this.store = const PhoneSessionStore(),
    http.Client? client,
    this.clock = DateTime.now,
  }) : _settings = settings,
       _here = File('${folder.path}/account_here') {
    final cloud = _client = client ?? CloudClient();
    _row = AccountRow(settings, cloud);
    _auth = GoTrueClient(
      url: '${settings.url}/auth/v1',
      headers: {'apikey': settings.key},
      httpClient: cloud,
      autoRefreshToken: false, // Started below, only with a screen.
      // The link in the email is for the browser. The other way would work
      // only on the phone that asked for the email.
      flowType: AuthFlowType.implicit,
    );
    signIn = SignIn(this);
  }

  final CloudSettings _settings;
  Uri get deletePage => _settings.deletePage;
  final SessionStore store;
  final AppLog log;
  final DateTime Function() clock;
  late final http.Client _client;
  late final GoTrueClient _auth;
  late final AccountRow _row;
  late final SignIn signIn;

  /// The iPhone keeps the protected storage when the app is deleted. This file
  /// goes with the app, so that a new installation starts signed out.
  final File _here;

  StreamSubscription<AuthState>? _events;
  bool _disposed = false;

  /// What is on the phone could not be read. It stays there.
  bool _unread = true;
  bool _started = false;

  AccountState get state => !_started
      ? AccountState.loading
      : _auth.currentSession == null
      ? AccountState.signedOut
      : AccountState.signedIn;

  String? get email => _auth.currentSession?.user.email ?? _endedEmail;

  /// The server ended the login. The address is kept to sign in again.
  bool get signInAgain =>
      state == AccountState.signedOut && _endedEmail != null;
  String? _endedEmail;

  /// There is a login on the phone, but not one this version understands.
  bool _damaged = false;

  /// For sure: not if the phone could not read the login.
  bool get isSignedOut =>
      state == AccountState.signedOut && !signInAgain && !_unread && !_damaged;

  /// Also while the account is not complete yet.
  String? get userId => _auth.currentSession?.user.id;

  AccountSetup _setup = AccountSetup.done;
  AccountSetup get setup => _setup;

  /// Who is signed in with a complete account. Only then there is a place for
  /// this person in Karida Cloud.
  String? get person =>
      state == AccountState.signedIn && _setup == AccountSetup.done
      ? _auth.currentSession?.user.id
      : null;

  /// For requests to Karida Cloud. Renews the login if needed, and fails if
  /// that does not work. Never goes into the log.
  Future<String?> token() async => (await _auth.getSession())?.accessToken;

  Future<void> begin() async {
    WidgetsBinding.instance.addObserver(this);
    // Without onError, being offline would count as a crash.
    _events = _auth.onAuthStateChange.listen(_onEvent, onError: (_) {});
    await _load();
    _started = true;
    _changed();
    // Null: the system started the app without a screen, for the radio. Then
    // the internet is left alone, which saves the battery.
    final screen = WidgetsBinding.instance.lifecycleState;
    if (screen == AppLifecycleState.resumed ||
        screen == AppLifecycleState.inactive) {
      _online();
    }
  }

  /// The app is on the screen.
  bool _front = false;
  Timer? _setupLater;

  /// Renews the login when needed, and tries again every 10 seconds.
  void _online() {
    _front = true;
    _auth.startAutoRefresh();
    if (_setup == AccountSetup.open) unawaited(finishSetup(quiet: true));
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_started && _unread && _auth.currentSession == null) {
          await _load();
          _changed();
        }
        if (_unsaved) unawaited(_save());
        if (!_disposed) _online();
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _front = false;
        _setupLater?.cancel();
        _auth.stopAutoRefresh();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
    }
  }

  Future<void> _load() async {
    final String? text;
    try {
      text = await store.read();
    } catch (e) {
      log.add('account_not_read', {'reason': '${e.runtimeType}'});
      return;
    }
    // Somebody signed in while it was read.
    if (_disposed || _auth.currentSession != null) return;
    _unread = false;
    if (text == null) return;
    if (!_here.existsSync()) return _save(); // From an earlier installation.
    try {
      final m = jsonDecode(text) as Map<String, dynamic>;
      // A build for another server: its logins are of no use here.
      if (m['server'] != _settings.url) return;
      _endedEmail = m['ended'] as String?;
      if (m['session'] case final Map<String, dynamic> session) {
        _setup = m['ready'] == true ? AccountSetup.done : AccountSetup.open;
        _acceptedAt = DateTime.tryParse('${m['accepted']}');
        await _auth.setInitialSession(jsonEncode(session));
      }
    } catch (e) {
      _damaged = true;
      log.add('account_not_read', {'reason': '${e.runtimeType}'});
    }
  }

  void _onEvent(AuthState event) {
    if (_disposed) return;
    switch (event.event) {
      case AuthChangeEvent.tokenRefreshed:
        unawaited(_save());
        if (_setup == AccountSetup.open) unawaited(finishSetup(quiet: true));
      case AuthChangeEvent.signedOut
          when event.signOutReason == SignOutReason.sessionExpired &&
              _auth.currentSession == null:
        _endedEmail = _lastEmail;
        log.add('account_login_ended');
        unawaited(_save());
      default:
        return;
    }
    _changed();
  }

  /// The library forgets the address before it says that the login has ended.
  String? _lastEmail;

  void _changed() {
    if (_disposed) return;
    if (_auth.currentSession?.user.email case final e?) _lastEmail = e;
    notifyListeners();
  }

  // Saving: always what is true now, one after the other.

  bool _unsaved = false;
  Future<void> _writing = Future.value();

  Future<void> _save({bool fresh = false}) =>
      _writing = _writing.then((_) async {
        final session = _auth.currentSession;
        try {
          if (session == null && _endedEmail == null) {
            await store.clear();
          } else {
            await store.write(
              jsonEncode({
                'server': _settings.url,
                'session': ?session?.toJson(),
                if (session != null) 'ready': _setup == AccountSetup.done,
                if (session != null)
                  'accepted': ?_acceptedAt?.toUtc().toIso8601String(),
                if (session == null) 'ended': _endedEmail,
              }),
              fresh: fresh,
            );
          }
          _unsaved = false;
        } catch (e) {
          _unsaved = true; // Again when the app is opened the next time.
          log.add('account_not_saved', {'reason': '${e.runtimeType}'});
        }
      });

  // Signing in, used by [SignIn].

  /// Without [create], the server refuses if there is no account.
  Future<void> requestCode(
    String email, {
    required bool create,
    required String language,
  }) => _auth.signInWithOtp(
    email: email,
    shouldCreateUser: create,
    emailRedirectTo: _settings.confirmPage,
    data: {
      'language': language,
      if (create) 'terms_accepted_at': clock().toUtc().toIso8601String(),
    },
  );

  Future<void> checkCode(
    String email,
    String code, {
    required String language,
  }) async {
    final answer = await _auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.email,
    );
    if (answer.session == null) throw AuthSessionMissingException();
    _endedEmail = null;
    _unread = _damaged = false;
    _language = language;
    _acceptedAt = null;
    _setup = AccountSetup.open;
    log.add('account_signed_in');
    try {
      _here.writeAsStringSync('');
    } on FileSystemException catch (e) {
      log.add('account_not_saved', {'reason': '${e.osError?.errorCode}'});
    }
    _changed();
    await _save(fresh: true);
    unawaited(finishSetup());
  }

  /// The language the person signed in with. After a restart the one that the
  /// server knows.
  String? _language;

  /// The terms were accepted on this phone, but the server may not know yet.
  DateTime? _acceptedAt;

  /// The person whose account is being checked.
  String? _checking;

  /// Makes sure that the account is complete on the server. Can be repeated.
  /// [acceptedAt]: the person has just accepted the terms. With [quiet], for
  /// tries nobody asked for, the screen does not change until it worked.
  Future<void> finishSetup({
    DateTime? acceptedAt,
    String? language,
    bool quiet = false,
  }) async {
    _language = language ?? _language;
    final user = _auth.currentSession?.user.id;
    if (user == null || _setup == AccountSetup.done) return;
    _setupLater?.cancel();
    if (acceptedAt != null) {
      _acceptedAt = acceptedAt;
      unawaited(_save());
    }
    if (!quiet) {
      _setup = AccountSetup.working;
      _changed();
    }
    if (_checking == user) return;
    _checking = user;
    AccountSetup result;
    try {
      final session = await _auth.getSession();
      if (session == null) throw AuthSessionMissingException();
      final complete = await _row.ensure(
        session,
        language: _language ?? _languageOf(session),
        acceptedAt: _acceptedAt,
      );
      result = complete ? AccountSetup.done : AccountSetup.needsTerms;
    } catch (e) {
      result = AccountSetup.open;
      if (!quiet) {
        log.add('account_setup_open', {
          'reason': '${e.runtimeType}',
          if (e is AccountRowProblem) 'status': e.status,
        });
      }
    }
    if (_checking == user) _checking = null;
    // Signed out in the meantime, or somebody else signed in.
    if (_disposed || _auth.currentSession?.user.id != user) return;
    // Accepted while the answer was on its way.
    if (result == AccountSetup.needsTerms && _acceptedAt != null) {
      return finishSetup();
    }
    _setup = result;
    _changed();
    if (result == AccountSetup.open && _front) {
      _setupLater = Timer(
        const Duration(seconds: 30),
        () => finishSetup(quiet: true),
      );
    }
    if (result == AccountSetup.done) {
      _acceptedAt = null;
      await _save();
    }
  }

  static String _languageOf(Session session) =>
      session.user.userMetadata?['language'] == 'en' ? 'en' : 'ja';

  /// Only this phone. Works without internet too: the login is deleted here.
  /// The server is told if it can be reached and the login has not expired.
  Future<void> signOut() async {
    try {
      // First, so that the login is not used again if deleting it fails.
      if (_here.existsSync()) _here.deleteSync();
    } on FileSystemException catch (e) {
      log.add('account_not_saved', {'reason': '${e.osError?.errorCode}'});
    }
    _setupLater?.cancel();
    unawaited(_auth.signOut().catchError((Object _) {}));
    _endedEmail = null;
    _acceptedAt = null;
    _setup = AccountSetup.done;
    log.add('account_signed_out');
    _changed();
    await _save();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _events?.cancel();
    _setupLater?.cancel();
    signIn.dispose();
    _auth.dispose();
    _client.close();
    super.dispose();
  }
}
