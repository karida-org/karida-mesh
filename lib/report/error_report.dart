import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:stack_trace/stack_trace.dart';

/// What a report about one error holds, in the form Sentry reads.
///
/// Everything in it is written out here, one by one. The text of an error is
/// left out on purpose: it can hold a name, a message or a place.
Map<String, Object?> errorReport(
  Object error,
  StackTrace? stack, {
  required DateTime time,
  required bool released,
  Map<String, Object?> phone = const {},
}) {
  final system = '${phone['system'] ?? ''}'.split(' ');
  // "0.2.0 (5)"
  final version = RegExp(r'^([\d.]+) \((\d+)\)$')
      .firstMatch('${phone['version']}');
  return {
    'event_id': newReportId(),
    'timestamp': time.toUtc().toIso8601String(),
    'platform': 'dart',
    'level': 'error',
    'environment': released ? 'production' : 'development',
    if (version != null)
      'release': 'jp.karida.mesh@${version[1]}+${version[2]}',
    'contexts': {
      if (phone['model'] case final String model) 'device': {'model': model},
      if (system.length == 2) 'os': {'name': system[0], 'version': system[1]},
    },
    'exception': {
      'values': [
        {
          'type': '${error.runtimeType}',
          'value': ?_code(error),
          'mechanism': {'type': 'dart', 'handled': false},
          if (stack != null) 'stacktrace': {'frames': _frames(stack)},
        },
      ],
    },
  };
}

/// Numbers and short codes of the system are harmless and help a lot.
String? _code(Object error) => switch (error) {
  PlatformException(:final code)
      when RegExp(r'^[A-Za-z0-9_.-]{1,40}$').hasMatch(code) =>
    code,
  SocketException(osError: OSError(:final errorCode)) => 'errno $errorCode',
  FileSystemException(osError: OSError(:final errorCode)) => 'errno $errorCode',
  _ => null,
};

/// The oldest call first. Only places in the code: a path on a computer or a
/// phone can hold a name.
List<Map<String, Object?>> _frames(StackTrace stack) => [
  for (final f in Trace.from(stack).frames.take(60).toList().reversed)
    {
      'function': f.member ?? '?',
      if (f.uri.isScheme('package') || f.uri.isScheme('dart')) ...{
        'abs_path': '${f.uri}',
        'filename': f.uri.pathSegments.lastOrNull ?? '?',
        'lineno': ?f.line,
        'colno': ?f.column,
      },
      'in_app': '${f.uri}'.startsWith('package:karida_mesh/'),
    },
];

String newReportId() {
  final r = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// Where the reports go. Only Karida's own builds have such an address, see
/// docs/releasing.md. It allows sending, not reading.
class ReportAddress {
  const ReportAddress._(this.url, this.key);

  /// From `https://key@host/project`. Null if there is none.
  static ReportAddress? from(String dsn) {
    final u = Uri.tryParse(dsn);
    if (u == null ||
        !u.isScheme('https') ||
        u.userInfo.isEmpty ||
        u.pathSegments.length != 1 ||
        u.pathSegments.single.isEmpty) {
      return null;
    }
    return ReportAddress._(
      Uri.https(
        u.authority.split('@').last,
        '/api/${u.pathSegments.single}/envelope/',
      ),
      u.userInfo,
    );
  }

  final Uri url;
  final String key;

  /// Returns the answer of the server.
  Future<int> post(String report) async {
    final client = HttpClient()
      ..userAgent = 'karida-mesh'
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final q = await client.postUrl(url);
      q.headers
        ..contentType = ContentType('application', 'x-sentry-envelope')
        ..set(
          'X-Sentry-Auth',
          'Sentry sentry_version=7, sentry_client=karida-mesh/1, sentry_key=$key',
        );
      q.add(utf8.encode(envelope(report)));
      final a = await q.close().timeout(const Duration(seconds: 30));
      await a.drain<void>();
      return a.statusCode;
    } finally {
      client.close(force: true);
    }
  }

  static String envelope(String report) => [
    jsonEncode({'event_id': (jsonDecode(report) as Map)['event_id']}),
    jsonEncode({'type': 'event', 'length': utf8.encode(report).length}),
    report,
  ].join('\n');
}
