import 'dart:async';

import 'package:flutter/foundation.dart';

import 'geo.dart';

/// What the user wants to have on the phone.
class AreaPlan {
  const AreaPlan({
    required this.key,
    required this.name,
    required this.centre,
    required this.km,
    required this.made,
  });
  final String key, name;
  final Spot centre;

  /// How long each side is.
  final double km;
  final DateTime made;

  /// About, measured in the mountains of Tanzawa. The first part is there even
  /// for a tiny area: all of Japan from far away, letters and symbols.
  static int megabytes(double km) => (9.3 + 0.147 * km * km).round();
}

/// The part of an area in one language. Both share nearly all of the data.
class StoredPart {
  const StoredPart(
    this.id,
    this.plan,
    this.language, {
    this.complete = false,
    this.bytes = 0,
    this.share,
  });
  final int id;
  final AreaPlan plan;
  final String language;
  final bool complete;
  final int bytes;

  /// From 0 to 1, as soon as that is known.
  final double? share;
}

/// Something could not be loaded. The phone tries again by itself.
class PartProblem implements Exception {
  const PartProblem({required this.noInternet});
  final bool noInternet;
}

/// Keeps the maps. The real one belongs to the phone, tests have their own.
abstract interface class AreaStore {
  Future<List<StoredPart>> list();

  /// Ends when everything is there. An error of the kind [PartProblem] does
  /// not end it. Stops when nobody listens any more.
  Stream<StoredPart> save(AreaPlan plan, String language);
  Stream<StoredPart> resume(StoredPart part);
  Future<void> delete(int id);

  /// Null as long as that is not known.
  bool? get online;
}

enum AreaState { waiting, saving, noInternet, trouble, failed, stopped, ready }

class SavedArea {
  SavedArea(this.plan);
  final AreaPlan plan;
  final Map<String, StoredPart> _parts = {};
  AreaState _state = AreaState.stopped;
  AreaState get state => _state;

  /// Without a guess: only true when everything is on the phone.
  bool get ready => _state == AreaState.ready;
  bool get running => switch (_state) {
    AreaState.waiting ||
    AreaState.saving ||
    AreaState.noInternet ||
    AreaState.trouble => true,
    _ => false,
  };

  /// The languages share their data, so it is not counted twice.
  int get bytes => _parts.values.fold(0, (a, p) => p.bytes > a ? p.bytes : a);
  int get megabytes => (bytes / 1e6).ceil();

  /// The second language is ready almost at once.
  double? get share => _parts.values.firstOrNull?.share;
}

/// The maps for places without a signal. One is saved after the other, so
/// that the map server is not asked for too much at once.
class SavedAreas extends ChangeNotifier {
  SavedAreas(this._store);
  final AreaStore _store;

  static const _languages = ['ja', 'en'];

  final List<SavedArea> _all = [];
  final List<SavedArea> _queue = [];
  StreamSubscription<StoredPart>? _saving;
  SavedArea? _now;
  Completer<bool>? _done;
  bool _gone = false;

  /// The newest first.
  List<SavedArea> get all => List.unmodifiable(_all);
  Iterable<SavedArea> get ready => _all.where((a) => a.ready);
  int get megabytes => _all.fold(0, (a, b) => a + b.megabytes);
  bool get online => _store.online ?? true;

  /// Something was read, or there was nothing to read.
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final parts = await _store.list();
    if (_gone || _loaded) return;
    _loaded = true;
    final areas = {for (final a in _all) a.plan.key: a};
    for (final p in parts) {
      final a = areas.putIfAbsent(p.plan.key, () {
        final a = SavedArea(p.plan);
        _all.add(a);
        return a;
      });
      a._parts.putIfAbsent(p.language, () => p);
    }
    for (final a in _all) {
      if (!a.running && _complete(a)) a._state = AreaState.ready;
    }
    _all.sort((a, b) => b.plan.made.compareTo(a.plan.made));
    notifyListeners();
  }

  static bool _complete(SavedArea a) =>
      _languages.every((l) => a._parts[l]?.complete ?? false);

  /// [language]: the one to begin with.
  void save(AreaPlan plan, {required String language}) {
    final a = SavedArea(plan);
    _all.insert(0, a);
    resume(a, language: language);
  }

  void resume(SavedArea a, {required String language}) {
    if (a.running || a.ready || !_all.contains(a)) return;
    a._state = AreaState.waiting;
    _queue.add(a);
    _tell();
    if (_now == null) unawaited(_work(language));
  }

  /// What is there stays there.
  Future<void> pause(SavedArea a) async {
    _queue.remove(a);
    if (a.running) a._state = AreaState.stopped;
    if (_now == a) await _stop();
    _tell();
  }

  Future<void> delete(SavedArea a) async {
    await pause(a);
    _all.remove(a);
    _tell();
    for (final p in a._parts.values) {
      await _store.delete(p.id);
    }
  }

  Future<void> _work(String first) async {
    while (_queue.isNotEmpty && !_gone) {
      final a = _now = _queue.removeAt(0);
      a._state = AreaState.saving;
      _tell();
      try {
        for (final l in [first, ..._languages.where((l) => l != first)]) {
          if (a._parts[l]?.complete ?? false) continue;
          if (!await _one(a, l)) break;
        }
        if (a.running && _complete(a)) a._state = AreaState.ready;
        // It ended, but not everything is there.
        if (a.running) a._state = AreaState.failed;
      } catch (_) {
        if (a.running) a._state = AreaState.failed;
      }
      _now = null;
      _tell();
    }
  }

  /// True when this language is complete, false when somebody stopped it.
  Future<bool> _one(SavedArea a, String language) async {
    final done = _done = Completer<bool>();
    final part = a._parts[language];
    final stream = part == null
        ? _store.save(a.plan, language)
        : _store.resume(part);
    _saving = stream.listen(
      (p) {
        a._parts[language] = p;
        if (a.running) a._state = AreaState.saving;
        _tell();
        if (p.complete && !done.isCompleted) done.complete(true);
      },
      onError: (Object e, StackTrace s) {
        if (e is PartProblem) {
          if (!a.running) return;
          a._state = e.noInternet ? AreaState.noInternet : AreaState.trouble;
          _tell();
        } else if (!done.isCompleted) {
          done.completeError(e, s);
        }
      },
      onDone: () {
        if (!done.isCompleted) {
          done.complete(a._parts[language]?.complete ?? false);
        }
      },
    );
    try {
      return await done.future;
    } finally {
      unawaited(_saving?.cancel());
      _saving = null;
    }
  }

  Future<void> _stop() async {
    final saving = _saving;
    _saving = null;
    await saving?.cancel();
    if (_done case final d? when !d.isCompleted) d.complete(false);
  }

  void _tell() {
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _queue.clear();
    unawaited(_stop());
    super.dispose();
  }
}
