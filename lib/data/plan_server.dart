import 'dart:convert';

import 'package:http/http.dart' as http;

import 'plan.dart';

/// Never holds the text of the answer, because that could get into the log.
class PlanProblem implements Exception {
  const PlanProblem(this.status);

  /// Of the answer, or 0 without one.
  final int status;
}

/// Somebody signed out, or somebody else is here now.
class PlansStopped implements Exception {
  const PlansStopped();
}

/// Reads the plans in Karida Cloud. The server gives only those of the person
/// who is signed in. It would give those of somebody they help only with a
/// header that this app never sends.
class PlanServer {
  PlanServer({
    required this.url,
    required this.key,
    required this.token,
    required this.person,
    required this.client,
  });

  /// Of the server, without a slash at the end, and its publishable key.
  final String url, key;

  /// Of the login. Null if nobody is signed in.
  final Future<String?> Function() token;
  final String? Function() person;
  final http.Client client;

  /// The number and the revision of each.
  Future<Map<String, int>> list() async {
    final all = <String, int>{};
    for (final row in await _get({'select': 'id,revision'})) {
      if (row case {'id': final String id, 'revision': final int revision}) {
        all[id] = revision;
      } else {
        throw const PlanProblem(200);
      }
    }
    return all;
  }

  /// One that was deleted meanwhile is missing.
  Future<List<Plan>> load(List<String> ids) async {
    final rows = await _get({
      'select': 'id,name,note,planned_on,revision,content',
      'id': 'in.(${ids.join(',')})',
    });
    try {
      return [for (final row in rows) Plan.of(row)];
    } on FormatException {
      throw const PlanProblem(200);
    }
  }

  Future<List<Map<String, dynamic>>> _get(Map<String, String> query) async {
    final who = person();
    final String? login;
    try {
      login = await token();
    } catch (_) {
      throw const PlanProblem(0); // It had to be renewed, without internet.
    }
    if (who == null || login == null || person() != who) {
      throw const PlansStopped();
    }
    final http.Response answer;
    try {
      answer = await client
          .get(
            Uri.parse('$url/rest/v1/trip_plans')
                .replace(queryParameters: query),
            headers: {'apikey': key, 'Authorization': 'Bearer $login'},
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw const PlanProblem(0);
    }
    if (person() != who) throw const PlansStopped();
    if (answer.statusCode != 200) throw PlanProblem(answer.statusCode);
    try {
      final body = jsonDecode(utf8.decode(answer.bodyBytes));
      if (body is List) {
        return [for (final row in body) row as Map<String, dynamic>];
      }
    } catch (_) {
      // For example the page of a public Wi-Fi.
    }
    throw const PlanProblem(200);
  }
}
