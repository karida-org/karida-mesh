import 'dart:async';
import 'dart:math';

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
  static int megabytes(double km) => (base + 0.147 * km * km).round();
  static const base = 9.3;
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

  /// Ends when nothing more comes. Whether everything is there says
  /// [StoredPart.complete], and only that. An error of the kind [PartProblem]
  /// does not end it. Stops when nobody listens any more, and what it has made
  /// until then is in [list] as soon as the cancel is done.
  Stream<StoredPart> save(AreaPlan plan, String language);
  Stream<StoredPart> resume(StoredPart part);

  /// Everything that belongs to the area with this [AreaPlan.key].
  Future<void> delete(String key);

  /// Null as long as that is not known.
  bool? get online;
}

enum AreaState {
  waiting,
  saving,
  noInternet,
  trouble,

  /// The server does not give some parts.
  missing,

  /// Nothing moves any more. Most likely the phone is full.
  stuck,
  stopped,
  deleting,
  ready,
}

class SavedArea {
  SavedArea(this.plan);
  final AreaPlan plan;
  final Map<String, StoredPart> _parts = {};
  AreaState _state = AreaState.stopped;
  AreaState get state => _state;

  /// Goes up with everything the user does, so that something older cannot
  /// change the state afterwards.
  int _turn = 0;

  /// Without a guess: only true when everything is on the phone.
  bool get ready => _state == AreaState.ready;
  bool get running => switch (_state) {
    AreaState.waiting ||
    AreaState.saving ||
    AreaState.noInternet ||
    AreaState.trouble => true,
    _ => false,
  };

  /// What the phone has. If it has a language twice, the complete one counts.
  void _take(Iterable<StoredPart> its) {
    _parts.clear();
    for (final p in its) {
      if (!(_parts[p.language]?.complete ?? false)) _parts[p.language] = p;
    }
  }

  bool get _complete =>
      SavedAreas._languages.every((l) => _parts[l]?.complete ?? false);

  /// The languages share their data, so it is not counted twice.
  int get bytes => _parts.values.fold(0, (a, p) => max(a, p.bytes));
  int get megabytes => (bytes / 1e6).ceil();

  /// The second language is ready almost at once.
  double? get share => _parts.values.firstOrNull?.share;
}

/// The maps for places without a signal. One is saved after the other, so
/// that the map server is not asked for too much at once.
class SavedAreas extends ChangeNotifier {
  SavedAreas(this._store, {this.patience = const Duration(seconds: 45)});
  final AreaStore _store;

  /// A full phone reports nothing, it only stops. After this time without any
  /// news the app says so.
  final Duration patience;

  static const _languages = ['ja', 'en'];

  final List<SavedArea> _all = [];
  final List<SavedArea> _queue = [];
  final Set<String> _deleted = {};
  StreamSubscription<StoredPart>? _saving;
  Future<void>? _stopping;
  SavedArea? _now;
  Completer<void>? _done;
  bool _working = false, _reading = false, _again = false, _gone = false;

  /// The newest first.
  List<SavedArea> get all => List.unmodifiable(_all);
  Iterable<SavedArea> get ready => _all.where((a) => a.ready);
  bool get online => _store.online ?? true;

  /// About. All areas share the far view of Japan, letters and symbols.
  int get megabytes {
    if (_all.isEmpty) return 0;
    final base = AreaPlan.base.round();
    final largest = _all.map((a) => a.megabytes).reduce(max);
    return min(base, largest) +
        _all.fold(0, (sum, a) => sum + max(0, a.megabytes - base));
  }

  /// The phone was asked at least once.
  bool get loaded => _loaded;
  bool _loaded = false;

  /// The phone could not say what it has.
  bool get unknown => _unknown;
  bool _unknown = false;

  /// Looks at what is really there. An area can also become incomplete, for
  /// example when the map on the server has changed.
  Future<void> refresh() async {
    if (_gone) return;
    if (_reading) {
      _again = true;
      return;
    }
    _reading = true;
    final before = {for (final a in _all) a: a._turn};
    try {
      final parts = await _store.list();
      if (_gone) return;
      _unknown = false;
      final found = <String, List<StoredPart>>{};
      for (final p in parts) {
        (found[p.plan.key] ??= []).add(p);
      }
      for (final MapEntry(:key, value: its) in found.entries) {
        if (_deleted.contains(key)) {
          // Made by the phone after the app had stopped waiting for it.
          _store.delete(key).ignore();
          continue;
        }
        var a = _all.where((a) => a.plan.key == key).firstOrNull;
        if (a == null) {
          _all.add(a = SavedArea(its.first.plan));
        } else if (a.running ||
            a.state == AreaState.deleting ||
            before[a] != a._turn) {
          continue;
        }
        a._take(its);
        if (a._complete) {
          a._state = AreaState.ready;
        } else if (a.ready) {
          a._state = AreaState.stopped;
        }
      }
      _all
        ..removeWhere(
          (a) =>
              !found.containsKey(a.plan.key) &&
              a._turn == before[a] &&
              (a.ready || a.state == AreaState.stopped),
        )
        ..sort((a, b) => b.plan.made.compareTo(a.plan.made));
    } catch (_) {
      _unknown = true;
    } finally {
      _loaded = true;
      _reading = false;
      _tell();
    }
    if (_again) {
      _again = false;
      await refresh();
    }
  }

  /// [language]: the one to begin with.
  void save(AreaPlan plan, {required String language}) {
    final a = SavedArea(plan);
    _all.insert(0, a);
    resume(a, language: language);
  }

  void resume(SavedArea a, {required String language}) {
    if (a.running ||
        a.ready ||
        a.state == AreaState.deleting ||
        !_all.contains(a)) {
      return;
    }
    a
      .._turn += 1
      .._state = AreaState.waiting;
    _queue.add(a);
    _tell();
    if (!_working) unawaited(_work(language));
  }

  /// What is there stays there.
  Future<void> pause(SavedArea a) async {
    if (!a.running) return;
    a._state = AreaState.stopped;
    await _end(a);
  }

  /// False if the phone did not do it. The area is still in the list then.
  Future<bool> delete(SavedArea a) async {
    if (a.state == AreaState.deleting || !_all.contains(a)) return true;
    a._state = AreaState.deleting;
    await _end(a);
    try {
      await _store.delete(a.plan.key);
      _deleted.add(a.plan.key);
      _all.remove(a);
      _tell();
      return true;
    } catch (_) {
      // Something may be gone already. Never call that ready.
      a
        .._turn += 1
        .._parts.clear()
        .._state = AreaState.stopped;
      _tell();
      await refresh();
      return false;
    }
  }

  Future<void> _end(SavedArea a) async {
    a._turn += 1;
    _queue.remove(a);
    _tell();
    if (_now == a) await _stop();
  }

  Future<void> _work(String first) async {
    _working = true;
    while (_queue.isNotEmpty && !_gone) {
      final a = _now = _queue.removeAt(0);
      final turn = a._turn;
      a._state = AreaState.saving;
      _tell();
      var end = AreaState.missing;
      try {
        for (final l in [first, ..._languages.where((l) => l != first)]) {
          if (a._turn != turn || _gone) break;
          if (a._parts[l]?.complete ?? false) continue;
          await _one(a, turn, l);
          if (!(a._parts[l]?.complete ?? false)) break;
        }
        if (a._complete) end = await _check(a, turn);
      } catch (_) {
        end = AreaState.stuck;
      }
      if (a._turn == turn) {
        a
          .._state = end
          .._turn += 1; // A refresh from before this knows less.
      }
      _now = null;
      _tell();
    }
    _working = false;
  }

  /// Asks the phone once more: one language can become incomplete while the
  /// other one is loading.
  Future<AreaState> _check(SavedArea a, int turn) async {
    try {
      final there = [
        for (final p in await _store.list())
          if (p.plan.key == a.plan.key) p,
      ];
      // Somebody did something meanwhile, and that counts.
      if (a._turn != turn) return AreaState.stopped;
      a._take(there);
      return a._complete ? AreaState.ready : AreaState.stopped;
    } catch (_) {
      return AreaState.stopped;
    }
  }

  /// Until everything of this language is there, somebody stops it, or nothing
  /// more comes.
  Future<void> _one(SavedArea a, int turn, String language) async {
    final done = _done = Completer<void>();
    _stopping = null;
    final part = a._parts[language];
    var quiet = Duration.zero;
    final step = patience ~/ 30;
    var cut = a.state == AreaState.noInternet;
    final watch = Timer.periodic(step, (_) {
      // Then the map package does not even try, and reports nothing.
      if (a._turn == turn && online == cut) {
        cut = !online;
        a._state = cut ? AreaState.noInternet : AreaState.saving;
        _tell();
      }
      // Without internet, waiting is all right.
      if (a.state != AreaState.saving || !online) {
        quiet = Duration.zero;
      } else if ((quiet += step) >= patience && !done.isCompleted) {
        done.completeError(TimeoutException('quiet'));
      }
    });
    _saving =
        (part == null ? _store.save(a.plan, language) : _store.resume(part))
            .listen(
              (p) {
                quiet = Duration.zero;
                a._parts[language] = _further(a._parts[language], p);
                if (a._turn != turn) return;
                a._state = cut ? AreaState.noInternet : AreaState.saving;
                _tell();
              },
              onError: (Object e, StackTrace s) {
                quiet = Duration.zero;
                if (e is! PartProblem) {
                  if (!done.isCompleted) done.completeError(e, s);
                } else if (a._turn == turn) {
                  a._state = e.noInternet || cut
                      ? AreaState.noInternet
                      : AreaState.trouble;
                  _tell();
                }
              },
              onDone: () {
                if (!done.isCompleted) done.complete();
              },
            );
    try {
      await done.future;
    } finally {
      watch.cancel();
      await _stop();
    }
  }

  /// After "continue" the phone counts again from the beginning. The user
  /// should not see that as a loss.
  static StoredPart _further(StoredPart? old, StoredPart p) =>
      old == null || p.complete || p.bytes >= old.bytes
      ? p
      : StoredPart(
          p.id,
          p.plan,
          p.language,
          bytes: old.bytes,
          share: old.share,
        );

  /// Everybody who asks waits until it has really stopped.
  Future<void> _stop() => _stopping ??= () async {
    try {
      await _saving?.cancel();
    } catch (_) {
      // Nobody listens any more, and nothing else can be done here.
    }
    _saving = null;
    if (_done case final d? when !d.isCompleted) d.complete();
  }();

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
