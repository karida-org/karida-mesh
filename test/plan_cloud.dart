import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:karida_mesh/app/plans/plans_controller.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/plan_server.dart';
import 'package:karida_mesh/log/app_log.dart';

/// Stands in for the table of plans in Karida Cloud.
class PlanCloud {
  final rows = <String, Map<String, Object?>>{};
  final requests = <http.BaseRequest>[];
  bool offline = false;

  /// Answers instead of the server.
  http.Response? Function()? instead;

  /// Happens after the list was read.
  void Function()? between;

  void draw(
    String id,
    String name, {
    String? day,
    String note = '',
    List<Map<String, Object?>> entries = const [],
  }) => rows[id] = {
    'id': id,
    'name': name,
    'note': note,
    'planned_on': day,
    'revision': (rows[id]?['revision'] as int? ?? 0) + 1,
    'content': {'type': 'FeatureCollection', 'features': entries},
  };

  static Map<String, Object?> point(
    String id,
    double lat,
    double lon, {
    String name = '',
    String note = '',
    String symbol = 'pin',
  }) => {
    'type': 'Feature',
    'id': id,
    'geometry': {
      'type': 'Point',
      'coordinates': [lon, lat],
    },
    'properties': {'name': name, 'description': note, 'symbol': symbol},
  };

  static Map<String, Object?> line(String id, List<(double, double)> way) => {
    'type': 'Feature',
    'id': id,
    'geometry': {
      'type': 'LineString',
      'coordinates': [
        for (final (lat, lon) in way) [lon, lat],
      ],
    },
    'properties': {'name': '', 'description': '', 'color': 'blue'},
  };

  Future<http.Response> call(http.Request r) async {
    requests.add(r);
    if (offline) throw http.ClientException('No route to host', r.url);
    if (instead?.call() case final answer?) return answer;
    final q = r.url.queryParameters;
    final fields = q['select']!.split(',');
    final ids = q['id'];
    final answer = [
      for (final row in rows.values)
        if (ids == null || ids.contains(row['id']! as String))
          {for (final f in fields) f: row[f]},
    ];
    if (ids == null) between?.call();
    return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
  }
}

/// The login of the phone.
class Login extends ChangeNotifier {
  String? person = 'a', user = 'a';
  bool signedOut = false;

  /// Without [ready] the account is not complete.
  void become(String? who, {bool out = false, bool ready = true}) {
    user = who;
    person = ready ? who : null;
    signedOut = out;
    notifyListeners();
  }
}

PlansController plansOf(
  MeshStore store,
  PlanCloud cloud,
  Login login, {
  AppLog? log,
  DateTime Function() clock = DateTime.now,
}) => PlansController(
  store.plans,
  PlanServer(
    url: 'https://cloud.test',
    key: 'k',
    token: () async => login.person == null ? null : 'token',
    person: () => login.person,
    client: MockClient(cloud.call),
  ),
  log ?? AppLog(null),
  account: login,
  person: () => login.person,
  hasLeft: (whose) =>
      login.signedOut || (login.user != null && login.user != whose),
  clock: clock,
);
