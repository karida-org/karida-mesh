import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:karida_mesh/app/account/account_controller.dart';
import 'package:karida_mesh/app/account/cloud_client.dart';
import 'package:karida_mesh/app/account/cloud_settings.dart';
import 'package:karida_mesh/app/account/session_store.dart';
import 'package:karida_mesh/app/account/sign_in.dart';
import 'package:karida_mesh/app/account/typed_text.dart';
import 'package:karida_mesh/log/app_log.dart';

import 'fake_cloud.dart';

class MemoryStore implements SessionStore {
  String? text;
  bool broken = false;

  void _check() {
    if (broken) throw StateError('locked');
  }

  @override
  Future<String?> read() async {
    _check();
    return text;
  }

  @override
  Future<void> write(String t, {bool fresh = false}) async {
    _check();
    text = t;
  }

  @override
  Future<void> clear() async {
    _check();
    text = null;
  }
}

const settings = CloudSettings(
  url: 'https://cloud.test',
  key: 'sb_publishable_test',
  site: 'https://site.test',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const me = 'person@example.com';
  late Directory folder;
  late MemoryStore store;
  late FakeCloud cloud;
  late AppLog log;
  late DateTime now;
  final open = <AccountController>[];

  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    store = MemoryStore();
    now = DateTime.now();
    cloud = FakeCloud(clock: () => now);
    log = AppLog(File('${folder.path}/log.jsonl'));
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
  });
  tearDown(() {
    for (final a in open) {
      a.dispose();
    }
    open.clear();
    folder.deleteSync(recursive: true);
  });

  Future<AccountController> start() async {
    final a = AccountController(
      settings,
      folder: folder,
      log: log,
      store: store,
      client: CloudClient(MockClient(cloud.call)),
      clock: () => now,
    );
    open.add(a);
    await a.begin();
    return a;
  }

  /// The system closed the app.
  void close(AccountController a) {
    open.remove(a);
    a.dispose();
  }

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 6000 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  /// Types the code and waits until the account was checked.
  Future<void> check(AccountController a, [String? code]) async {
    await a.signIn.check(code ?? cloud.lastCode, 'en');
    await until(() => a.setup != AccountSetup.working);
  }

  Future<AccountController> signedIn() async {
    if (!cloud.people.containsKey(me)) cloud.addPerson(me);
    final a = await start();
    await a.signIn.start(me, 'en');
    await check(a);
    expect(a.state, AccountState.signedIn);
    return a;
  }

  Map<String, dynamic> stored() =>
      jsonDecode(store.text!) as Map<String, dynamic>;

  /// The phone was away for months.
  void expireStored() {
    final m = stored();
    final old = DateTime(2026, 1, 1);
    (m['session'] as Map)
      ..['access_token'] = FakeCloud.accessToken(old)
      ..['expires_at'] = old.millisecondsSinceEpoch ~/ 1000;
    store.text = jsonEncode(m);
  }

  test('codes and addresses typed with a Japanese keyboard', () {
    expect(cleanCode('１２３　４５６'), '123456');
    expect(cleanCode(' 123-456 '), '123456');
    expect(isCode('12345'), isFalse);
    expect(cleanEmail(' ｐｅｒｓｏｎ＠example．com '), 'person@example.com');
    expect(isEmail('person@example'), isFalse);
  });

  test('a secret key never gets into the app', () {
    String jwt(String role) =>
        'a.${base64Url.encode(utf8.encode('{"role":"$role"}'))}.c';
    CloudSettings? check(String key) =>
        CloudSettings.check('https://a.test/', key, 'https://b.test');
    expect(() => check('sb_secret_x'), throwsArgumentError);
    expect(() => check(jwt('service_role')), throwsArgumentError);
    expect(check(jwt('anon'))!.url, 'https://a.test');
    expect(check('sb_publishable_x'), isNotNull);
    expect(() => check(''), throwsArgumentError);
    expect(CloudSettings.check('', '', ''), isNull);
    expect(CloudSettings.fromBuild(), isNull);
  });

  group('sign in', () {
    test('with an account', () async {
      cloud.addPerson(me);
      final a = await start();
      expect(a.state, AccountState.signedOut);
      await a.signIn.start(' $me ', 'ja');
      expect(a.signIn.step, SignInStep.code);
      final asked = cloud.requests.last;
      expect(asked.url.queryParameters['redirect_to'], settings.confirmPage);
      expect(jsonDecode(asked.body), containsPair('create_user', false));
      // The link has to work in the browser too.
      expect(jsonDecode(asked.body), containsPair('code_challenge', null));

      await check(a, '１２３ ４５６');
      expect(a.state, AccountState.signedIn);
      expect(a.email, me);
      expect(a.setup, AccountSetup.done);
      expect(cloud.accounts, hasLength(1));
      expect(stored()['ready'], isTrue);
    });

    test('a new person: other address?, terms, account', () async {
      final a = await start();
      await a.signIn.start(me, 'en');
      expect(a.signIn.step, SignInStep.noAccount);
      expect(cloud.people, isEmpty);

      await a.signIn.createAccount('en');
      expect(a.signIn.step, SignInStep.code);
      await check(a);
      expect(a.setup, AccountSetup.done);
      final row = cloud.accounts.single;
      expect(DateTime.parse(row['terms_accepted_at']! as String), now.toUtc());
      expect(row['metadata'], {'locale': 'en', 'theme': 'auto'});
      expect(cloud.notifications.single['type'], 'terms_accepted');
      expect(cloud.notifications.single['account_id'], row['id']);
    });

    test('another address after "no account" is not created', () async {
      final a = await start();
      await a.signIn.start(me, 'en');
      await a.signIn.createAccount('en');
      a.signIn.otherAddress();
      await a.signIn.start('other@example.com', 'en');
      expect(a.signIn.step, SignInStep.noAccount);
      expect(cloud.people.keys, [me]);
    });

    test('a login without accepted terms asks for them', () async {
      cloud.addPerson(me, withAccount: false);
      final a = await signedIn();
      expect(a.setup, AccountSetup.needsTerms);
      expect(cloud.accounts, isEmpty);

      // Accepted without internet: not asked again, also after a restart.
      cloud.offline = true;
      final accepted = now;
      await a.finishSetup(acceptedAt: accepted, language: 'ja');
      expect(a.setup, AccountSetup.open);
      await until(() => stored().containsKey('accepted'));
      close(a);
      cloud.offline = false;
      final b = await start();
      await until(() => b.setup == AccountSetup.done);
      expect(
        DateTime.parse(cloud.accounts.single['terms_accepted_at']! as String),
        accepted.toUtc(),
      );
      await until(() => !stored().containsKey('accepted'));
    });

    test('the connection breaks before the account is complete', () async {
      cloud.instead = (r) => r.url.path.startsWith('/rest')
          ? throw http.ClientException('gone')
          : null;
      final a = await start();
      await a.signIn.start(me, 'en');
      await a.signIn.createAccount('en');
      await check(a);
      expect(a.state, AccountState.signedIn);
      expect(a.setup, AccountSetup.open);
      expect(stored()['ready'], isFalse);

      close(a);
      cloud.instead = null;
      final b = await start();
      await until(() => b.setup == AccountSetup.done);
      expect(
        (cloud.accounts.single['metadata']! as Map)['locale'],
        'en',
        reason: 'the language is known after a restart',
      );
      await until(() => stored()['ready'] == true);
    });

    test('the website was faster with the account', () async {
      cloud.addPerson(
        me,
        withAccount: false,
        data: {'terms_accepted_at': '2026-12-01T00:00:00Z'},
      );
      var code = '23503'; // The person was deleted on the server.
      cloud.instead = (r) => r.method == 'POST' && r.url.path.contains('acc')
          ? http.Response('{"code":"$code"}', 409)
          : null;
      final a = await signedIn();
      expect(a.setup, AccountSetup.open);
      code = '23505'; // There is a row for this person.
      await a.finishSetup();
      expect(a.setup, AccountSetup.done);
    });

    test('signing out while the account is checked', () async {
      cloud.addPerson(me);
      cloud.addPerson('other@example.com', withAccount: false);
      final gate = Completer<void>();
      cloud.before = (r) async {
        if (r.url.path.startsWith('/rest')) await gate.future;
      };
      final a = await start();
      await a.signIn.start(me, 'en');
      await a.signIn.check(cloud.lastCode, 'en');
      expect(a.setup, AccountSetup.working);
      await a.signOut();
      expect(a.signIn.busy, isFalse);
      expect(a.signIn.step, SignInStep.email);

      // The old check must not count for the next person.
      await a.signIn.start('other@example.com', 'en');
      await a.signIn.check(cloud.lastCode, 'en');
      gate.complete();
      await until(() => a.setup == AccountSetup.needsTerms);
      expect(a.email, 'other@example.com');
    });

    test('problems are told apart', () async {
      cloud.addPerson(me);
      final a = await start();
      final s = a.signIn;
      await s.start('person', 'en');
      expect(s.problem, SignInProblem.badEmail);
      expect(cloud.requests, isEmpty);

      cloud.offline = true;
      await s.start(me, 'en');
      expect(s.problem, SignInProblem.offline);
      expect(s.step, SignInStep.email);
      cloud.offline = false;

      await s.start(me, 'en');
      await s.check('999999', 'en');
      expect(s.problem, SignInProblem.wrongCode);
      cloud.offline = true;
      await s.check('999999', 'en');
      expect(s.problem, SignInProblem.offline);
      cloud.offline = false;
      cloud.instead = (_) => http.Response('<html>', 403);
      await s.check('999999', 'en');
      expect(s.problem, SignInProblem.offline);
      cloud.instead = (_) =>
          FakeCloud.error(429, 'over_request_rate_limit', 'Rate limit');
      await s.check('999999', 'en');
      expect(s.problem, SignInProblem.tooManyTries);
      cloud.instead = (_) =>
          FakeCloud.error(429, 'over_email_send_rate_limit', 'Rate limit');
      now = now.add(const Duration(minutes: 2));
      await s.sendAgain('en');
      expect(s.problem, SignInProblem.tooManyEmails);
      expect(a.state, AccountState.signedOut);
    });

    test('a new code only after 60 seconds', () async {
      cloud.addPerson(me);
      final a = await start();
      final s = a.signIn;
      await s.start(me, 'en');
      final first = cloud.lastCode;
      expect(s.secondsLeft, 60);
      await s.sendAgain('en');
      expect(s.sent, 1);

      // Back and the same address again: the code is still on its way.
      s.otherAddress();
      await s.start(me, 'en');
      expect(s.step, SignInStep.code);
      expect(s.sent, 1);

      now = now.add(const Duration(seconds: 60));
      expect(s.secondsLeft, 0);
      await s.sendAgain('en');
      expect(s.sent, 2);
      expect(cloud.lastCode, isNot(first));
      now = now.subtract(const Duration(days: 1));
      expect(s.secondsLeft, 0, reason: 'the clock was changed');
    });

    test('the answer got lost, but the email was sent', () async {
      cloud.addPerson(me);
      cloud.sentAt[me] = now.subtract(const Duration(seconds: 20));
      cloud.codes[me] = '777777';
      final a = await start();
      await a.signIn.start(me, 'en');
      expect(a.signIn.problem, SignInProblem.justSent);
      expect(a.signIn.step, SignInStep.code);
      expect(a.signIn.secondsLeft, 40);
      await check(a, '777777');
      expect(a.state, AccountState.signedIn);
    });
  });

  group('stay signed in', () {
    test('expired and offline, then renewed', () async {
      close(await signedIn());
      expireStored();
      final before = store.text;
      cloud.offline = true;
      final a = await start();
      expect(a.state, AccountState.signedIn);
      expect(a.email, me);
      await until(() => cloud.requests.last.url.path.endsWith('/token'));
      expect(a.state, AccountState.signedIn);
      expect(store.text, before);

      cloud.offline = false;
      await until(() => store.text != before);
      expect(a.state, AccountState.signedIn);
      final session = stored()['session'] as Map;
      expect(cloud.logins.keys, [session['refresh_token']]);
    });

    test('without a screen nothing asks the internet', () async {
      close(await signedIn());
      expireStored();
      cloud.requests.clear();
      TestWidgetsFlutterBinding.instance.resetInternalState();
      expect(WidgetsBinding.instance.lifecycleState, isNull);
      final a = await start();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(a.state, AccountState.signedIn);
      expect(cloud.requests, isEmpty);
      await a.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await until(() => cloud.requests.isNotEmpty);
    });

    test('signing out while the login is renewed', () async {
      close(await signedIn());
      expireStored();
      cloud.requests.clear();
      final gate = Completer<void>();
      cloud.before = (_) => gate.future;
      final a = await start();
      await until(() => cloud.requests.isNotEmpty);
      await a.signOut();
      gate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(a.state, AccountState.signedOut);
      expect(store.text, isNull);
    });

    final strange = {
      'the page of a public Wi-Fi': http.Response('<html>', 403),
      'a login page that says OK': http.Response('<html>', 200),
      'an empty answer': http.Response('', 400),
      'something else in JSON': http.Response('{"ok":true}', 200),
      'too many requests': FakeCloud.error(429, 'over_request_rate_limit', ''),
      'a wrong public key': http.Response('{"message":"Invalid key"}', 401),
      'a broken server': http.Response('no', 502),
    };
    for (final MapEntry(key: name, value: answer) in strange.entries) {
      test('$name does not sign out', () async {
        close(await signedIn());
        expireStored();
        final before = store.text;
        var asked = 0;
        cloud.instead = (_) {
          asked++;
          return answer;
        };
        final a = await start();
        await until(() => asked > 1);
        expect(a.state, AccountState.signedIn);
        expect(store.text, before);
      });
    }

    test('the server ended the login', () async {
      close(await signedIn());
      expireStored();
      cloud.logins.clear();
      final a = await start();
      await until(() => a.signInAgain);
      expect(a.state, AccountState.signedOut);
      expect(a.email, me);
      // Somebody outdoors still needs what the app keeps for the person.
      expect(a.isSignedOut, isFalse);
      await until(() => !stored().containsKey('session'));

      close(a);
      final b = await start();
      expect(b.signInAgain, isTrue);
      expect(b.email, me);
      await b.signOut(); // "Stay signed out"
      expect(b.signInAgain, isFalse);
      expect(b.isSignedOut, isTrue);
      expect(b.email, isNull);
      expect(store.text, isNull);
      now = now.add(const Duration(minutes: 2));
      await b.signIn.start(me, 'en');
      await check(b);
      expect(b.signInAgain, isFalse);
      expect(b.state, AccountState.signedIn);
    });

    test('the storage of the phone is still locked at the start', () async {
      close(await signedIn());
      final before = store.text;
      store.broken = true;
      final a = await start();
      expect(a.state, AccountState.signedOut);
      expect(a.isSignedOut, isFalse);
      expect(store.text, before);
      store.broken = false;
      await a.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(a.state, AccountState.signedIn);
    });

    test('a login that could not be saved is saved later', () async {
      cloud.addPerson(me);
      final a = await start();
      store.broken = true;
      await a.signIn.start(me, 'en');
      await check(a);
      expect(a.state, AccountState.signedIn);
      expect(store.text, isNull);
      store.broken = false;
      await a.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await until(() => store.text != null);
    });

    test('a login that this version does not understand', () async {
      close(await signedIn());
      for (final text in [
        '{',
        jsonEncode(stored()..['session'] = {'x': 1}),
      ]) {
        store.text = text;
        final a = await start();
        expect(a.state, AccountState.signedOut);
        expect(a.isSignedOut, isFalse);
        close(a);
      }
    });

    test('a login for another server is not used', () async {
      close(await signedIn());
      store.text = jsonEncode(stored()..['server'] = 'https://old.test');
      final a = await start();
      expect(a.state, AccountState.signedOut);
      expect(a.signInAgain, isFalse);
    });

    test('a new installation starts signed out', () async {
      close(await signedIn());
      File('${folder.path}/account_here').deleteSync();
      final a = await start();
      expect(a.state, AccountState.signedOut);
      expect(store.text, isNull);
    });
  });

  test('signed out also if the phone cannot delete the login', () async {
    final a = await signedIn();
    cloud.offline = true;
    store.broken = true;
    await a.signOut();
    expect(store.text, isNotNull);
    close(a);
    store.broken = false;
    final b = await start();
    expect(b.state, AccountState.signedOut);
    expect(store.text, isNull);
  });

  test('sign out: only this phone, also offline', () async {
    final a = await signedIn();
    await a.signOut();
    expect(a.state, AccountState.signedOut);
    expect(a.signInAgain, isFalse);
    expect(store.text, isNull);
    await until(() => cloud.requests.last.url.path == '/auth/v1/logout');
    final out = cloud.requests.last.url;
    expect(out.queryParameters['scope'], 'local');

    now = now.add(const Duration(minutes: 2));
    await a.signIn.start(me, 'en');
    await check(a);
    cloud.offline = true;
    await a.signOut();
    expect(a.state, AccountState.signedOut);
    expect(store.text, isNull);
  });

  test('no address, code or key in the log', () async {
    final printed = <String>[];
    final old = debugPrint;
    debugPrint = (text, {wrapWidth}) => printed.add('$text');
    addTearDown(() => debugPrint = old);
    final secrets = <String>{me, 'person', 'example.com', settings.key};

    await runZoned(
      () async {
        final a = await start();
        final s = a.signIn;
        cloud.offline = true;
        await s.start(me, 'en');
        cloud.offline = false;
        await s.start(me, 'en');
        // An answer that repeats what was sent.
        cloud.instead = (r) =>
            FakeCloud.error(400, 'validation_failed', 'Bad: ${r.body}');
        await s.createAccount('en');
        cloud.instead = null;
        await s.createAccount('en');
        secrets.add(cloud.lastCode);
        await s.check('999999', 'en');
        cloud.instead = (r) => r.url.path.startsWith('/rest')
            ? http.Response('for $me: ${r.headers}', 500)
            : null;
        await check(a);
        expect(a.setup, AccountSetup.open);
        store.broken = true;
        cloud.instead = null;
        await a.finishSetup();
        store.broken = false;
        secrets.addAll(cloud.logins.keys);
        secrets.add('accesssecret');
        await a.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await until(() => store.text != null);
        close(a);

        expireStored();
        cloud.logins.clear();
        final b = await start();
        await until(() => b.signInAgain);
        await b.signOut();
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    final written = log.file!.readAsStringSync() + printed.join('\n');
    expect(
      written,
      stringContainsInOrder([
        'account_sign_in_failed',
        'account_signed_in',
        'account_setup_open',
        'account_not_saved',
        'account_login_ended',
        'account_signed_out',
      ]),
    );
    for (final secret in secrets) {
      expect(written, isNot(contains(secret)), reason: secret);
    }
  });
}
