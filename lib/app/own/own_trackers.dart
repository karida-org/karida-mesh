import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum TrackerKind { person, animal, thing, relay }

/// A device of the user that is reached by radio only, for example on a dog.
class Tracker {
  const Tracker(this.num, this.name, this.kind);

  factory Tracker.fromJson(Map<String, dynamic> m) => Tracker(
    m['num'] as int,
    m['name'] as String,
    TrackerKind.values.asNameMap()[m['kind']] ?? TrackerKind.thing,
  );

  final int num;

  /// Chosen by the user. Only on this phone, nobody else sees it.
  final String name;
  final TrackerKind kind;

  Map<String, Object?> toJson() => {
    'num': num,
    'name': name,
    'kind': kind.name,
  };
}

/// Which of the devices we hear belong to the user. Only on this phone.
class OwnTrackers extends ChangeNotifier {
  OwnTrackers(Directory folder) : _file = File('${folder.path}/trackers.json') {
    try {
      final m = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
      for (final d in m['trackers'] as List) {
        final tracker = Tracker.fromJson(d as Map<String, dynamic>);
        _kept[tracker.num] = tracker;
      }
    } catch (_) {
      // First start.
    }
  }

  final File _file;
  final _kept = <int, Tracker>{};

  /// Those of the demo. Only in memory.
  Map<int, Tracker>? _demo;
  Map<int, Tracker> get _now => _demo ?? _kept;

  Iterable<Tracker> get all => _now.values;
  Tracker? of(int num) => _now[num];

  void startDemo(Tracker example) {
    _demo = {example.num: example};
    notifyListeners();
  }

  void endDemo() {
    _demo = null;
    notifyListeners();
  }

  /// Adds it, or changes its name and kind. Throws [FileSystemException] if
  /// it could not be saved. Then nothing has changed.
  void put(Tracker t) => _change((all) => all[t.num] = t);
  void remove(int num) => _change((all) => all.remove(num));

  void _change(void Function(Map<int, Tracker> all) work) {
    final next = {..._now};
    work(next);
    if (_demo == null) {
      // First a new file, then the exchange: never a half-written one.
      File('${_file.path}.new')
        ..writeAsStringSync(
          jsonEncode({
            'trackers': [...next.values],
          }),
          flush: true,
        )
        ..renameSync(_file.path);
    }
    _now
      ..clear()
      ..addAll(next);
    notifyListeners();
  }
}
