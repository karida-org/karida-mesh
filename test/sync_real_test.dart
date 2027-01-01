import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:karida_mesh/data/sync/cloud_sync_server.dart';

import 'sync_phone.dart';

/// The same against the real functions in a database of Karida Cloud on this
/// computer. Only with --dart-define=SYNC_URL=... and SYNC_TOKENS=..., one
/// login for each run, separated by commas.
void main() {
  const url = String.fromEnvironment('SYNC_URL');
  const tokens = String.fromEnvironment('SYNC_TOKENS');
  final skip = url.isEmpty ? 'Needs a database' : null;
  setUpAll(() => HttpOverrides.global = null);

  for (final (i, token) in tokens.split(',').indexed) {
    test(
      'three phones and a real database ($i)',
      () async {
        final client = _Direct();
        addTearDown(client.close);
        final server = CloudSyncServer(
          url: url,
          key: '',
          token: () async => token,
          person: () => 'a',
          isOn: () => true,
          client: client,
        );
        await randomDay(server, Random(i), steps: 80, together: i.isOdd);
      },
      skip: skip,
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }
}

/// Without the gateway of Supabase in front, which adds the first part of the
/// path.
class _Direct extends http.BaseClient {
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final old = request as http.Request;
    return _inner.send(
      http.Request(
          old.method,
          old.url.replace(path: old.url.path.replaceFirst('/rest/v1', '')),
        )
        ..headers.addAll(old.headers)
        ..bodyBytes = old.bodyBytes,
    );
  }

  @override
  void close() => _inner.close();
}
