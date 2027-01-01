import 'dart:convert';

import 'package:http/http.dart' as http;

import 'sync_server.dart';

/// The functions in the database of Karida Cloud.
class CloudSyncServer implements SyncServer {
  CloudSyncServer({
    required this.url,
    required this.key,
    required this.token,
    required this.person,
    required this.isOn,
    required this.client,
  });

  /// Of the server, without a slash at the end, and its publishable key.
  final String url, key;

  /// Of the login. Null if nobody is signed in.
  final Future<String?> Function() token;

  /// Who is signed in now, and whether that person saves. Renewing the login
  /// can take a while, so both are looked at again right before sending.
  final String? Function() person;
  final bool Function() isOn;
  final http.Client client;

  /// Everything else is not passed on, see [BackupProblem].
  static const _known = {
    'not_signed_in',
    'mobile_backup_closed_for_delegates',
    'account_not_found',
    'mobile_backup_invalid',
  };

  @override
  Future<Backup> start() async {
    final a = await _call('mobile_backup_start', const {});
    if (a case {'backup': final String b, 'restore': final String r}) {
      return (backup: b, restore: r);
    }
    throw BackupProblem(200);
  }

  @override
  Future<void> delete() async {
    final a = await _call('mobile_backup_delete', const {}, off: true);
    if (a['state'] != 'ok') throw BackupProblem(200);
  }

  @override
  Future<List<Json>> push(Backup b, List<Json> changes) async {
    final a = await _ask('mobile_backup_push', b, {'p_changes': changes});
    final results = a['results'];
    if (results is! List || results.length != changes.length) {
      throw BackupProblem(200);
    }
    return results.cast<Json>().toList();
  }

  @override
  Future<Json> pushPoints(
    Backup b,
    String track,
    int piece,
    List<Object?> points,
  ) => _ask('mobile_backup_push_points', b, {
    'p_track': track,
    'p_piece': piece,
    'p_points': points,
  });

  @override
  Future<Json> pull(Backup b, int since) =>
      _ask('mobile_backup_pull', b, {'p_since': since});

  @override
  Future<List<Object?>?> points(Backup b, String track, int piece) async =>
      (await _ask('mobile_backup_points', b, {
            'p_track': track,
            'p_piece': piece,
          }))['points']
          as List?;

  Future<Json> _ask(String name, Backup b, Json values) async {
    final a = await _call(name, {
      'p_backup': b.backup,
      'p_restore': b.restore,
      ...values,
    });
    switch (a['state']) {
      case 'ok':
        return a;
      case 'gone':
        throw BackupGone();
      case 'restored' when a['restore'] is String:
        throw BackupRestored(a['restore']! as String);
      default:
        throw BackupProblem(200);
    }
  }

  /// [off]: also if saving is off.
  Future<Json> _call(String name, Json values, {bool off = false}) async {
    final who = person();
    final String? login;
    try {
      login = await token();
    } catch (_) {
      throw BackupProblem(0); // It had to be renewed, without internet.
    }
    if (person() != who || !(off || isOn())) throw BackupStopped();
    if (login == null) throw BackupProblem(0, 'not_signed_in');
    final http.Response answer;
    try {
      answer = await client
          .post(
            Uri.parse('$url/rest/v1/rpc/$name'),
            headers: {
              'apikey': key,
              'Authorization': 'Bearer $login',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(values),
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw BackupProblem(0);
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(answer.bodyBytes));
    } on FormatException {
      body = null; // For example the page of a public Wi-Fi.
    }
    if (answer.statusCode ~/ 100 == 2 && body is Json) return body;
    final code = body is Map ? body['message'] : null;
    throw BackupProblem(
      answer.statusCode,
      code is String && _known.contains(code) ? code : null,
    );
  }
}
