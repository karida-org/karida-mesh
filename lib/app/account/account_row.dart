import 'dart:convert';

import 'package:gotrue/gotrue.dart' show Session;
import 'package:http/http.dart' as http;

import 'cloud_settings.dart';

/// The server answered, but not as needed.
class AccountRowProblem implements Exception {
  AccountRowProblem(this.status, [this.code]);
  final int status;

  /// Of the database, for example 23505: this row exists already.
  final String? code;
}

/// Everybody who signs in needs a row in the table of accounts. Signing in
/// does not make it, and without one the server deletes a new person after 24
/// hours. The website does the same after its own sign-in.
class AccountRow {
  AccountRow(this._settings, this._client);
  final CloudSettings _settings;
  final http.Client _client;

  /// False if the person has to accept the terms first.
  Future<bool> ensure(
    Session session, {
    required String language,
    DateTime? acceptedAt,
  }) async {
    final user = session.user;
    final found = await _send(session, 'GET', 'accounts', {
      'select': 'id',
      'user_id': 'eq.${user.id}',
    });
    if (_firstId(found) != null) return true;

    // Accepted here, or when the account was created.
    final before = user.userMetadata?['terms_accepted_at'];
    final accepted =
        acceptedAt ?? (before is String ? DateTime.tryParse(before) : null);
    if (accepted == null) return false;
    final time = accepted.toUtc().toIso8601String();

    final http.Response made;
    try {
      made = await _send(
        session,
        'POST',
        'accounts',
        {'select': 'id'},
        {
          'user_id': user.id,
          'terms_accepted_at': time,
          'metadata': {'locale': language, 'theme': 'auto'},
        },
      );
    } on AccountRowProblem catch (e) {
      if (e.code == '23505') return true; // The website was faster.
      rethrow;
    }
    if (_firstId(made) case final id?) {
      await _notice(session, id, time, language);
    }
    return true;
  }

  /// The same entry the website makes. The account works without it.
  Future<void> _notice(
    Session session,
    Object id,
    String time,
    String language,
  ) async {
    final ja = language == 'ja';
    try {
      await _send(session, 'POST', 'notifications', const {}, {
        'account_id': id,
        'type': 'terms_accepted',
        'title': ja ? '利用規約に同意しました' : 'Terms accepted',
        'body': ja
            ? '利用規約への同意が記録されました。'
            : 'You confirmed the Terms of Service.',
        'data': {'accepted_at': time},
        'is_read': true,
        'read_at': time,
      });
    } catch (_) {
      return;
    }
  }

  static Object? _firstId(http.Response answer) {
    final rows = jsonDecode(utf8.decode(answer.bodyBytes));
    if (rows is! List) throw AccountRowProblem(answer.statusCode);
    return rows.isEmpty ? null : (rows.first as Map)['id'];
  }

  static String? _codeOf(http.Response answer) {
    try {
      final body = jsonDecode(utf8.decode(answer.bodyBytes));
      return body is Map && body['code'] is String
          ? body['code'] as String
          : null;
    } on FormatException {
      return null;
    }
  }

  Future<http.Response> _send(
    Session session,
    String method,
    String table,
    Map<String, String> query, [
    Map<String, Object?>? body,
  ]) async {
    final request = http.Request(
      method,
      Uri.parse('${_settings.url}/rest/v1/$table')
          .replace(queryParameters: query.isEmpty ? null : query),
    );
    request.headers.addAll({
      'apikey': _settings.key,
      'Authorization': 'Bearer ${session.accessToken}',
      if (query.containsKey('select') && body != null)
        'Prefer': 'return=representation',
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final answer = await http.Response.fromStream(await _client.send(request));
    if (answer.statusCode ~/ 100 != 2) {
      throw AccountRowProblem(answer.statusCode, _codeOf(answer));
    }
    return answer;
  }
}
