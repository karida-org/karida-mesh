import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class LogEntry {
  LogEntry(this.time, this.event, [this.data = const {}]);

  factory LogEntry.fromLine(String line) {
    final m = jsonDecode(line) as Map<String, dynamic>;
    return LogEntry(
      DateTime.parse(m.remove('t') as String).toLocal(),
      m.remove('e') as String,
      m,
    );
  }

  final DateTime time;
  final String event;
  final Map<String, Object?> data;

  String toLine() =>
      jsonEncode({'t': time.toUtc().toIso8601String(), 'e': event, ...data});
}

/// One line for each event, written at once, so that nothing is lost when the
/// system closes the app. No keys, no message texts and no places.
class AppLog extends ChangeNotifier {
  AppLog(this.file, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (file?.existsSync() ?? false) {
      for (final line in file!.readAsLinesSync()) {
        try {
          entries.add(LogEntry.fromLine(line));
        } catch (_) {
          // The last line can be cut off if the phone switched off.
        }
      }
      if (entries.length > _keep) {
        entries.removeRange(0, entries.length - _keep ~/ 2);
        file!.writeAsStringSync(
          entries.map((e) => '${e.toLine()}\n').join(),
          flush: true,
        );
      }
      // Start on a new line after a cut-off one.
      final size = file!.lengthSync();
      if (size > 0) {
        final f = file!.openSync();
        f.setPositionSync(size - 1);
        final last = f.readByteSync();
        f.closeSync();
        if (last != 10) file!.writeAsStringSync('\n', mode: FileMode.append);
      }
    }
  }

  static const _keep = 10000;

  final File? file;
  final DateTime Function() _clock;
  final entries = <LogEntry>[];

  void add(String event, [Map<String, Object?> data = const {}]) {
    final e = LogEntry(_clock(), event, data);
    entries.add(e);
    try {
      file?.writeAsStringSync(
        '${e.toLine()}\n',
        mode: FileMode.append,
        flush: true,
      );
    } on FileSystemException catch (x) {
      debugPrint('Log not written: ${x.osError?.message}');
    }
    notifyListeners();
  }

  void clear() {
    entries.clear();
    if (file?.existsSync() ?? false) file!.writeAsStringSync('');
    notifyListeners();
  }
}
