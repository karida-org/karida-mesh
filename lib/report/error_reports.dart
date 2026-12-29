import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'error_report.dart';

/// Sends errors of the app to Karida, only if the user agreed. The question
/// comes with the first error. Until then nothing is written or sent.
class ErrorReports extends ChangeNotifier {
  ErrorReports(
    Directory folder, {
    required this.post,
    this.phone = _nothing,
    DateTime Function()? clock,
  }) : _folder = Directory('${folder.path}/reports'),
       _choice = File('${folder.path}/reports.json'),
       _clock = clock ?? DateTime.now {
    try {
      _allowed =
          (jsonDecode(_choice.readAsStringSync()) as Map)['send'] as bool?;
    } catch (_) {
      // Never asked.
    }
  }

  /// For a build without an address: does nothing, and nobody is asked.
  ErrorReports.none() : this(Directory.systemTemp, post: null);

  /// Sends one report and returns the answer of the server.
  final Future<int> Function(String report, bool Function() allowed)? post;

  /// The phone model and the versions.
  final Future<Map<String, Object?>> Function() phone;
  static Future<Map<String, Object?>> _nothing() async => const {};

  final Directory _folder;
  final File _choice;
  final DateTime Function() _clock;

  static const _most = 10;
  static const _longest = Duration(days: 30);

  bool get available => post != null;

  /// Null: not asked yet.
  bool? get allowed => available ? _allowed : false;
  bool? _allowed;

  /// An error has happened, and the user has not decided yet.
  bool get asking => _waiting.isNotEmpty;
  final List<String> _waiting = [];

  /// Each error once until the next start, so that one that comes again and
  /// again does not use up battery and data.
  final Set<String> _known = {};
  bool _sending = false;

  /// The server had too much to do. Not before this time.
  DateTime? _notBefore;

  /// From now on every error that nobody has handled comes here. It is still
  /// printed as before.
  void listen() {
    if (!available) return;
    final show = FlutterError.onError;
    FlutterError.onError = (d) {
      show?.call(d);
      if (!d.silent) unawaited(add(d.exception, d.stack));
    };
    final before = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (e, s) {
      unawaited(add(e, s));
      return before?.call(e, s) ?? false;
    };
  }

  Future<void> add(Object error, StackTrace? stack) async {
    try {
      if (allowed == false || _known.length >= _most) return;
      final place = '$stack'.split('\n').take(12).join('\n');
      if (!_known.add('${error.runtimeType} $place')) return;
      final report = jsonEncode(
        errorReport(
          error,
          stack,
          time: _clock(),
          released: kReleaseMode,
          phone: await _phone(),
        ),
      );
      switch (allowed) {
        case true:
          _keep(report);
          await send();
        case null:
          _waiting.add(report);
          notifyListeners();
        case false:
          return;
      }
    } catch (_) {
      // An error in here must not make another one.
    }
  }

  Future<Map<String, Object?>> _phone() async {
    try {
      return await phone();
    } catch (_) {
      return const {};
    }
  }

  /// "No" also deletes what waits on the phone.
  Future<void> answer({required bool send}) async {
    if (!available) return;
    _allowed = send;
    final waiting = [..._waiting];
    _waiting.clear();
    // Each on its own: a full phone must not keep the others from working.
    if (!send && _folder.existsSync()) {
      _quietly(() => _folder.deleteSync(recursive: true));
    }
    if (!_quietly(
      () => _choice.writeAsStringSync(jsonEncode({'send': send}), flush: true),
    )) {
      // Better ask again than remember an old answer.
      _quietly(_choice.deleteSync);
    }
    if (send) _quietly(() => waiting.forEach(_keep));
    notifyListeners();
    if (send) await this.send();
  }

  static bool _quietly(void Function() work) {
    try {
      work();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  void _keep(String report) {
    _folder.createSync(recursive: true);
    final all = _files();
    for (final f in all.take(max(0, all.length - _most + 1))) {
      f.deleteSync();
    }
    final name =
        '${_folder.path}/${_clock().microsecondsSinceEpoch}-'
        '${newReportId().substring(0, 6)}';
    // On a full phone it may stay half written, and then it does not count.
    File('$name.part')
      ..writeAsStringSync(report, flush: true)
      ..renameSync('$name.json');
  }

  /// Deletes what is damaged, so that it does not hold up the others.
  static bool _whole(File f) {
    try {
      if (f.path.endsWith('.json') && jsonDecode(f.readAsStringSync()) is Map) {
        return true;
      }
    } catch (_) {
      // Not whole.
    }
    _quietly(f.deleteSync);
    return false;
  }

  /// The oldest first.
  List<File> _files() => _folder.existsSync()
      ? (_folder.listSync().whereType<File>().where(_whole).toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : [];

  /// Sends what waits. Without internet it stays for the next time.
  Future<void> send() async {
    if (allowed != true || _sending) return;
    if (_notBefore case final t? when _clock().isBefore(t)) return;
    _sending = true;
    try {
      // Another error may come in while this one is on its way.
      while (true) {
        final f = _files().firstOrNull;
        if (f == null) return;
        if (allowed != true) return;
        final made =
            int.tryParse(f.uri.pathSegments.last.split('-').first) ?? 0;
        final age = _clock().difference(
          DateTime.fromMicrosecondsSinceEpoch(made),
        );
        if (age < _longest) {
          final answer = await post!(
            f.readAsStringSync(),
            () => allowed == true,
          );
          if (allowed != true) return;
          if (answer == 429 || answer >= 500) {
            _notBefore = _clock().add(const Duration(hours: 1));
            return;
          }
          // Everything else is final, also a refusal.
        }
        f.deleteSync();
      }
    } catch (_) {
      // No internet.
    } finally {
      _sending = false;
    }
  }
}
