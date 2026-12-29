import 'dart:convert';

import 'package:http/http.dart' as http;

/// Stands in for the account server. Answers like Supabase Auth 2.200 and the
/// table of accounts, as far as the app uses them.
class FakeCloud {
  FakeCloud({DateTime Function()? clock}) : clock = clock ?? DateTime.now;
  final DateTime Function() clock;

  /// Email address to what the server knows about the person.
  final people = <String, Map<String, Object?>>{};
  final accounts = <Map<String, Object?>>[];
  final notifications = <Map<String, Object?>>[];

  /// Codes that work, by address, and when the last email was sent.
  final codes = <String, String>{};
  final sentAt = <String, DateTime>{};

  /// Refresh tokens that work, with the address.
  final logins = <String, String>{};

  final requests = <http.Request>[];

  /// No internet.
  bool offline = false;

  /// Answers instead of the server, for example the page of a public Wi-Fi.
  http.Response? Function(http.Request)? instead;

  /// Holds an answer back.
  Future<void> Function(http.Request)? before;

  int _n = 0;
  String get lastCode => codes.values.last;

  void addPerson(
    String email, {
    bool withAccount = true,
    Map<String, Object?> data = const {},
  }) {
    final id = 'user-${people.length + 1}';
    people[email] = {
      'id': id,
      'aud': 'authenticated',
      'role': 'authenticated',
      'email': email,
      'app_metadata': <String, Object?>{},
      'user_metadata': data,
      'created_at': '2026-12-01T00:00:00Z',
    };
    if (withAccount) accounts.add({'id': 'account-$id', 'user_id': id});
  }

  Future<http.Response> call(http.Request r) async {
    requests.add(r);
    await before?.call(r);
    if (offline) throw http.ClientException('No route to host', r.url);
    if (instead?.call(r) case final answer?) return answer;
    final body = r.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(r.body) as Map<String, dynamic>;
    return switch (r.url.path) {
      '/auth/v1/otp' => _otp(body),
      '/auth/v1/verify' => _verify(body),
      '/auth/v1/token' => _token(body),
      '/auth/v1/logout' => http.Response('', 204),
      '/rest/v1/accounts' when r.method == 'GET' => _json([
        for (final a in accounts)
          if ('eq.${a['user_id']}' == r.url.queryParameters['user_id'])
            {'id': a['id']},
      ]),
      '/rest/v1/accounts' => _insert(body),
      '/rest/v1/notifications' => () {
        notifications.add(body);
        return http.Response('', 201);
      }(),
      _ => http.Response('{}', 404),
    };
  }

  http.Response _otp(Map<String, dynamic> body) {
    final email = body['email'] as String;
    if (!people.containsKey(email)) {
      if (body['create_user'] != true) {
        return error(422, 'otp_disabled', 'Signups not allowed for otp');
      }
      addPerson(
        email,
        withAccount: false,
        data: (body['data'] as Map).cast<String, Object?>(),
      );
    }
    final before = sentAt[email];
    final wait = before == null ? 0 : 60 - clock().difference(before).inSeconds;
    if (wait > 0) {
      return error(
        429,
        'over_email_send_rate_limit',
        'For security purposes, you can only request this after $wait seconds.',
      );
    }
    sentAt[email] = clock();
    codes[email] = '${123456 + _n++}';
    return _json(const <String, Object?>{});
  }

  http.Response _verify(Map<String, dynamic> body) {
    final email = body['email'] as String;
    if (codes[email] != body['token']) {
      return error(403, 'otp_expired', 'Token has expired or is invalid');
    }
    codes.remove(email);
    return _login(email);
  }

  http.Response _token(Map<String, dynamic> body) {
    final email = logins.remove(body['refresh_token']);
    if (email == null) {
      return error(
        400,
        'refresh_token_not_found',
        'Invalid Refresh Token: Refresh Token Not Found',
      );
    }
    return _login(email);
  }

  http.Response _insert(Map<String, dynamic> body) {
    if (accounts.any((a) => a['user_id'] == body['user_id'])) {
      return _json({'code': '23505', 'message': 'duplicate key'}, 409);
    }
    final row = {'id': 'account-${body['user_id']}', ...body};
    accounts.add(row);
    return _json([
      {'id': row['id']},
    ], 201);
  }

  http.Response _login(String email) {
    final refresh = 'refresh-secret-${_n++}';
    logins[refresh] = email;
    final until = clock().add(const Duration(hours: 1));
    return _json({
      'access_token': accessToken(until),
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': until.millisecondsSinceEpoch ~/ 1000,
      'refresh_token': refresh,
      'user': people[email],
    });
  }

  static String accessToken(DateTime until) {
    String part(Object o) =>
        base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    return [
      part({'alg': 'HS256', 'typ': 'JWT'}),
      part({'exp': until.millisecondsSinceEpoch ~/ 1000}),
      'accesssecret',
    ].join('.');
  }

  static http.Response error(int status, String code, String message) =>
      _json({'code': code, 'message': message}, status);

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response.bytes(
        utf8.encode(jsonEncode(body)),
        status,
        headers: const {
          'content-type': 'application/json; charset=utf-8',
          'x-supabase-api-version': '2024-01-01',
        },
      );
}
