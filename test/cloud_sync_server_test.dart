import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:karida_mesh/data/sync/cloud_sync_server.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';

void main() {
  const ids = (backup: 'b', restore: 'r');
  late http.Request asked;
  CloudSyncServer server(Object? answer, {int status = 200}) => CloudSyncServer(
    url: 'https://cloud.example',
    key: 'public',
    token: () async => 'login',
    person: () => 'a',
    isOn: () => true,
    client: MockClient((request) async {
      asked = request;
      return http.Response.bytes(
        utf8.encode(answer is String ? answer : jsonEncode(answer)),
        status,
      );
    }),
  );

  test('sends the login and both ids', () async {
    final s = server({
      'state': 'ok',
      'results': [
        {'change': 'c', 'result': 'saved', 'mark': 'm'},
      ],
    });
    final answers = await s.push(ids, [
      {'change': 'c', 'name': '水場'},
    ]);
    expect(answers.single['mark'], 'm');
    expect(
      asked.url.toString(),
      'https://cloud.example/rest/v1/rpc/mobile_backup_push',
    );
    expect(asked.headers['Authorization'], 'Bearer login');
    expect(asked.headers['apikey'], 'public');
    expect(jsonDecode(utf8.decode(asked.bodyBytes)), {
      'p_backup': 'b',
      'p_restore': 'r',
      'p_changes': [
        {'change': 'c', 'name': '水場'},
      ],
    });
  });

  test('a deleted and a restored backup', () async {
    await expectLater(
      server({'state': 'gone'}).pull(ids, 0),
      throwsA(isA<BackupGone>()),
    );
    await expectLater(
      server({'state': 'restored', 'restore': 'new'}).pull(ids, 0),
      throwsA(isA<BackupRestored>().having((e) => e.restore, 'restore', 'new')),
    );
  });

  test('a problem never repeats what the server wrote', () async {
    Future<BackupProblem> problem(SyncServer s) async {
      try {
        await s.pull(ids, 0);
      } on BackupProblem catch (e) {
        return e;
      }
      fail('No problem');
    }

    final known = await problem(
      server({'message': 'account_not_found'}, status: 403),
    );
    expect((known.status, known.code), (403, 'account_not_found'));
    final other = await problem(
      server({'message': 'Row (35.1, Trap) is wrong'}, status: 400),
    );
    expect('$other', 'BackupProblem(400, null)');
    final wifi = await problem(server('<html>Welcome</html>'));
    expect(wifi.code, isNull);
    // Too few answers.
    await expectLater(
      server({'state': 'ok', 'results': <Object>[]}).push(ids, [{}]),
      throwsA(isA<BackupProblem>()),
    );
  });

  test('deletes the backup, and says it only if Cloud did it', () async {
    await server({'state': 'ok'}).delete();
    expect(asked.url.path, '/rest/v1/rpc/mobile_backup_delete');
    expect(jsonDecode(asked.body), isEmpty);
    await expectLater(
      server('<html>Welcome</html>').delete(),
      throwsA(isA<BackupProblem>()),
    );
  });

  test('a login that cannot be renewed counts as no internet', () async {
    final s = CloudSyncServer(
      url: 'https://cloud.example',
      key: 'public',
      token: () async => throw Exception('a@example.com'),
      person: () => 'a',
      isOn: () => true,
      client: MockClient((_) => fail('Sent')),
    );
    await expectLater(
      s.start(),
      throwsA(isA<BackupProblem>().having((e) => '$e', 'text', contains('0'))),
    );
  });

  test('without a login nothing is sent', () async {
    final s = CloudSyncServer(
      url: 'https://cloud.example',
      key: 'public',
      token: () async => null,
      person: () => null,
      isOn: () => true,
      client: MockClient((_) => fail('Sent')),
    );
    await expectLater(s.start(), throwsA(isA<BackupProblem>()));
  });

  test(
    'looks again after the login was renewed, right before sending',
    () async {
      var login = Completer<String?>();
      String? person = 'a';
      var on = true;
      final sent = <String>[];
      final s = CloudSyncServer(
        url: 'https://cloud.example',
        key: 'public',
        token: () => login.future,
        person: () => person,
        isOn: () => on,
        client: MockClient((r) async {
          sent.add(r.url.pathSegments.last);
          return http.Response('{"state":"ok"}', 200);
        }),
      );
      final stopped = throwsA(isA<BackupStopped>());

      // Switched off meanwhile.
      final off = expectLater(s.push(ids, [{}]), stopped);
      on = false;
      login.complete('login');
      await off;

      // Deleting works while it is off.
      await s.delete();
      expect(sent, ['mobile_backup_delete']);

      // Somebody else meanwhile: neither sending nor deleting.
      on = true;
      for (final ask in [s.start, s.delete]) {
        person = 'a';
        login = Completer();
        final other = expectLater(ask(), stopped);
        person = 'b';
        login.complete('login of b');
        await other;
      }
      expect(sent, hasLength(1));
    },
  );
}
