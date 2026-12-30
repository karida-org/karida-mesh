import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:karida_mesh/app/account/account_controller.dart';
import 'package:karida_mesh/app/account/account_scope.dart';
import 'package:karida_mesh/app/account/cloud_settings.dart';
import 'package:karida_mesh/app/account/session_store.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_cloud.dart';

class _Store implements SessionStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String text, {bool fresh = false}) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  const me = 'person@example.com';

  for (final (lang, theme) in [
    ('ja', MeshTheme.light),
    ('en', MeshTheme.dark),
  ]) {
    testWidgets('new account and sign out on a small phone, $lang', (t) async {
      final semantics = t.ensureSemantics();
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      var now = DateTime(2026, 12, 29, 12);
      final cloud = FakeCloud(clock: () => now);
      final account = AccountController(
        const CloudSettings(
          url: 'https://cloud.test',
          key: 'k',
          site: 'https://site.test',
        ),
        folder: folder,
        log: AppLog(null),
        store: _Store(),
        client: MockClient(cloud.call),
        clock: () => now,
      );
      final l = lookupL10n(Locale(lang));

      Future<void> tap(String text) async {
        final f = find.text(text).last;
        await t.scrollUntilVisible(
          f,
          80,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      bool works(String text) =>
          t
              .widget<ButtonStyleButton>(
                find.ancestor(
                  of: find.text(text),
                  matching: find.bySubtype<ButtonStyleButton>(),
                ),
              )
              .onPressed !=
          null;

      await t.pumpWidget(
        AccountScope(
          account,
          child: MaterialApp(
            locale: Locale(lang),
            theme: theme,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(body: ListView(children: const [AccountEntry()])),
          ),
        ),
      );
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await account.begin();
      await t.pump();
      expect(find.text(l.accountNone), findsOneWidget);
      await tap(l.account);
      expect(find.text(l.accountIntro), findsOneWidget);
      expect(find.text(l.accountNoSync), findsOneWidget);

      // The texts around it are not part of its name.
      expect(
        t.getSemantics(find.byType(TextField)).label,
        isNot(contains(l.accountNoSync)),
      );

      await t.enterText(find.byType(TextField), 'person');
      await tap(l.sendCode);
      expect(find.text(l.badEmail), findsOneWidget);
      expect(
        t.getSemantics(find.text(l.badEmail)),
        isSemantics(isLiveRegion: true),
      );
      await t.enterText(find.byType(TextField), me);
      await tap(l.sendCode);

      // First the question, then the terms, then the account.
      expect(find.text(l.noAccountText(me)), findsOneWidget);
      expect(find.text(l.agreeTerms), findsNothing);
      await tap(l.newAccount);
      final site = lang == 'ja' ? 'karida.jp' : 'karida.info';
      expect(find.text('$site/terms'), findsOneWidget);
      expect(find.text('$site/privacy'), findsOneWidget);
      expect(works(l.createAccount), isFalse);
      await tap(l.agreeTerms);
      expect(works(l.createAccount), isTrue);
      expect(cloud.people, isEmpty);
      await tap(l.createAccount);

      expect(find.text(l.codeSent(me)), findsOneWidget);
      expect(find.text(l.newCodeIn(60)), findsOneWidget);
      expect(works(l.newCodeIn(60)), isFalse);
      now = now.add(const Duration(seconds: 25));
      await t.pump(const Duration(seconds: 1));
      expect(find.text(l.newCodeIn(35)), findsOneWidget);
      now = now.add(const Duration(seconds: 35));
      await t.pump(const Duration(seconds: 1));
      await t.enterText(find.byType(TextField), '99');
      await tap(l.newCode);
      expect(find.text(l.newestCode), findsOneWidget);
      expect(find.text('99'), findsNothing);
      expect(works(l.signIn), isFalse);

      await t.enterText(find.byType(TextField), '999999');
      await tap(l.signIn);
      expect(find.text(l.wrongCode), findsOneWidget);
      await t.enterText(find.byType(TextField), '１２３４５７');
      await t.pump();
      expect(find.text(l.wrongCode), findsNothing);
      await tap(l.signIn);

      expect(find.text(me), findsOneWidget);
      expect(find.text(l.staysSignedIn), findsOneWidget);
      expect(find.text(l.accountNoSync), findsOneWidget);
      // Deleting happens on the website. Without a browser the address stays.
      final opened = <Object?>[];
      var browser = false;
      const pages = MethodChannel('plugins.flutter.io/url_launcher');
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(pages, (
        call,
      ) async {
        opened.add((call.arguments as Map)['url']);
        return browser;
      });
      await tap(l.deleteAccount);
      expect(find.text('site.test/app/account/security'), findsOneWidget);
      expect(opened, isEmpty);
      await tap(l.deleteAccountOpen);
      expect(opened, ['https://site.test/app/account/security#delete-account']);
      expect(find.text(l.deleteAccountWhat), findsOneWidget);
      browser = true;
      await tap(l.deleteAccountOpen);
      expect(find.text(l.deleteAccountWhat), findsNothing);
      expect(account.state, AccountState.signedIn);

      await tap(l.signOut);
      expect(find.text(l.signOutNote), findsOneWidget);
      await tap(l.cancel);
      expect(account.state, AccountState.signedIn);
      await tap(l.signOut);
      await tap(l.signOut);
      expect(account.state, AccountState.signedOut);
      expect(find.text(l.accountIntro), findsOneWidget);
      semantics.dispose();

      await t.pumpWidget(const SizedBox());
      account.dispose();
    });
  }

  testWidgets('a build without a server does not mention an account', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: const AccountScope(null, child: Scaffold(body: AccountEntry())),
      ),
    );
    expect(find.byType(ListTile), findsNothing);
  });
}
