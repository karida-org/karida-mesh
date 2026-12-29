import 'dart:convert';

import 'package:http/http.dart' as http;

/// Protects the login from answers that do not come from the account server,
/// or say nothing about the login. The sign-in library ends the login after
/// every answer it does not expect, for example the page of a public Wi-Fi.
class CloudClient extends http.BaseClient {
  CloudClient([http.Client? inner, this.patience = const Duration(seconds: 20)])
    : _inner = inner ?? http.Client();

  final http.Client _inner;
  final Duration patience;

  /// Only these mean that the login has really ended.
  static const _ended = {
    'refresh_token_not_found',
    'refresh_token_already_used',
    'session_not_found',
    'session_expired',
    'user_not_found',
    'user_banned',
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final answer = await _inner
        .send(request)
        .then(http.Response.fromStream)
        .timeout(patience);
    final renews =
        request.url.path.endsWith('/token') &&
        request.url.queryParameters['grant_type'] == 'refresh_token';
    if (renews && answer.statusCode < 500 && !_isAboutLogin(answer)) {
      // The library tries again later after this one.
      throw http.ClientException('No useful answer (${answer.statusCode})');
    }
    return http.StreamedResponse(
      Stream.value(answer.bodyBytes),
      answer.statusCode,
      contentLength: answer.bodyBytes.length,
      request: request,
      headers: answer.headers,
      reasonPhrase: answer.reasonPhrase,
    );
  }

  static bool _isAboutLogin(http.Response answer) {
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(answer.bodyBytes));
    } on FormatException {
      return false;
    }
    if (body is! Map) return false;
    if (answer.statusCode == 200) {
      return body['access_token'] is String && body['refresh_token'] is String;
    }
    return _ended.contains(body['code']) || _ended.contains(body['error_code']);
  }

  @override
  void close() => _inner.close();
}
