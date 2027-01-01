import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/plan.dart';
import '../../data/plan_server.dart';
import '../../data/plan_store.dart';
import '../../data/waypoint.dart';
import '../../log/app_log.dart';

/// Keeps the plans of Karida Cloud on this phone: it looks for changes when
/// the app comes to the front and when somebody opens the list. They go when
/// the person signs out.
///
/// The log gets only counts and codes.
class PlansController extends ChangeNotifier with WidgetsBindingObserver {
  PlansController(
    this._store,
    this._server,
    this._log, {
    required this._account,
    required this.person,
    required this.hasLeft,
    this.clock = DateTime.now,
  }) {
    _read();
  }

  final PlanStore _store;
  final PlanServer _server;
  final AppLog _log;
  final Listenable _account;
  final DateTime Function() clock;

  /// Who is signed in now, with a complete account.
  final String? Function() person;

  /// This person has signed out, or somebody else has signed in. Not if the
  /// server ended the login, or the phone could not read it: somebody outdoors
  /// still needs the plans.
  final bool Function(String person) hasLeft;

  static const firstPause = Duration(seconds: 5);
  static const longestPause = Duration(minutes: 30);
  static const longestWithoutAnswer = Duration(minutes: 1);

  /// Each can have 256 KB.
  static const _atOnce = 5;

  Timer? _next;
  Duration _pause = firstPause;
  bool _front = false, _running = false, _again = false, _disposed = false;
  bool _failed = false, _noAnswer = false;

  bool get isRunning => _running;
  bool get failed => _failed;

  List<Plan> _plans = const [];
  Map<({String plan, String point}), int> _numbers = const {};
  String? _whose;
  DateTime? _checked;

  /// Somebody's plans are or were being kept here.
  bool get isKept => _whose != null;

  /// When all of them were as in Karida Cloud the last time.
  DateTime? get checked => _checked;

  Plan? find(String? id) => _plans.where((p) => p.id == id).firstOrNull;

  DateTime get _today {
    final now = clock();
    return DateTime(now.year, now.month, now.day);
  }

  /// Today and later, the next one first.
  List<Plan> get coming =>
      _plans.where((p) => !(p.date?.isBefore(_today) ?? true)).toList()
        ..sort((a, b) => _order(a.date!.compareTo(b.date!), a, b));

  /// Without a day, and then those that are over, the last one first.
  List<Plan> get others =>
      _plans.where((p) => p.date?.isBefore(_today) ?? true).toList()
        ..sort((a, b) {
          final x = a.date, y = b.date;
          if (x == null || y == null) {
            return _order((x == null ? 0 : 1) - (y == null ? 0 : 1), a, b);
          }
          return _order(y.compareTo(x), a, b);
        });

  static int _order(int first, Plan a, Plan b) =>
      first != 0 ? first : a.name.compareTo(b.name);

  // Points for the team.

  /// A point as a waypoint, the form in which it is sent. Its number is 0 as
  /// long as it was never sent.
  Waypoint waypoint(Plan plan, PlanPoint p) =>
      _waypoint(p, _numbers[(plan: plan.id, point: p.id)] ?? 0);

  /// The same with a number. Null if the phone could not store it.
  Waypoint? toSend(Plan plan, PlanPoint p) {
    try {
      final number = _store.number(plan.id, p.id);
      _numbers = _store.numbers;
      return _waypoint(p, number);
    } catch (e) {
      _logProblem('plan_point_not_stored', e);
      return null;
    }
  }

  Waypoint _waypoint(PlanPoint p, int number) => Waypoint(
    id: number,
    lat: p.lat,
    lon: p.lon,
    name: p.name,
    note: p.note,
    kind: p.kind,
    made: clock(),
  );

  /// Where a waypoint with this number comes from. The point is null if it is
  /// no longer in the plan, and all is null if the plan is not here.
  (Plan, PlanPoint?)? origin(int number) {
    final from = _numbers.entries.where((e) => e.value == number).firstOrNull;
    final plan = find(from?.key.plan);
    return plan == null ? null : (plan, plan.point(from!.key.point));
  }

  /// The number of a point that was sent before.
  int? numberOf(String plan, String point) =>
      _numbers[(plan: plan, point: point)];

  // When it runs.

  void begin() {
    WidgetsBinding.instance.addObserver(this);
    _account.addListener(_onAccount);
    final screen = WidgetsBinding.instance.lifecycleState;
    // Without a screen the system started the app for the radio only.
    _front =
        screen == AppLifecycleState.resumed ||
        screen == AppLifecycleState.inactive;
    _onAccount();
  }

  String? _who;
  void _onAccount() {
    if (_disposed) return;
    final before = _who;
    _who = person();
    if (_whose case final whose? when hasLeft(whose)) {
      try {
        _store.clear();
        _log.add('plans_removed');
      } catch (e) {
        _logProblem('plans_not_removed', e);
      }
      _read();
    }
    if (_who == null) {
      _next?.cancel();
      _failed = false;
    } else if (_who != before && _front) {
      refresh();
    }
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _front = true;
        refresh();
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _front = false;
        _next?.cancel();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
    }
  }

  /// Somebody wants to see what is new.
  void refresh() {
    _pause = firstPause;
    unawaited(_run());
  }

  Future<void> _run() async {
    _next?.cancel();
    final who = person();
    if (_disposed || who == null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _again = false;
    // Also called while a page is being built.
    scheduleMicrotask(_tell);
    try {
      await _load(who);
      _failed = false;
    } on PlansStopped {
      _again = true;
    } catch (e) {
      // Also a full phone.
      _failed = person() == who;
      _noAnswer = e is PlanProblem && e.status == 0;
      if (!_disposed) _logProblem('plans_wait', e);
    }
    _running = false;
    if (_disposed) return;
    _read();
    _tell();
    if (!_front) return;
    if (_failed) {
      final most = _noAnswer ? longestWithoutAnswer : longestPause;
      _next = Timer(_pause < most ? _pause : most, _run);
      final longer = _pause * 2;
      _pause = longer < most ? longer : most;
    } else if (_again) {
      unawaited(_run());
    }
  }

  Future<void> _load(String who) async {
    void check() {
      if (_disposed || person() != who) throw const PlansStopped();
    }

    _store.begin(who);
    // So that signing out during the first load removes what came already.
    _whose = who;
    final there = await _server.list();
    check();
    final here = _store.revisions;
    final wanted = [
      for (final MapEntry(key: id, value: revision) in there.entries)
        if (here[id] != revision) id,
    ];
    for (var i = 0; i < wanted.length; i += _atOnce) {
      final ids = wanted.skip(i).take(_atOnce).toList();
      final plans = await _server.load(ids);
      check();
      _store.put(plans);
      // Deleted since the list was made.
      final came = {for (final p in plans) p.id};
      there.removeWhere((id, _) => ids.contains(id) && !came.contains(id));
    }
    _store.finish(there.keys.toSet(), clock());
    if (wanted.isNotEmpty || there.length != here.length) {
      _log.add('plans_loaded', {'new': wanted.length, 'all': there.length});
    }
  }

  void _logProblem(String event, Object e) => _log.add(event, {
    'reason': '${e.runtimeType}',
    if (e is PlanProblem) 'status': e.status,
  });

  /// A plan that did not change stays the same object, because the map
  /// compares them.
  void _read() {
    final old = {for (final p in _plans) p.id: p};
    final now = _store.revisions;
    _plans = [
      for (final MapEntry(key: id, value: revision) in now.entries)
        if (old[id] case final p? when p.revision == revision)
          p
        else
          ?_store.read(id),
    ];
    _numbers = _store.numbers;
    _whose = _store.account;
    _checked = _store.checked;
  }

  void _tell() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _account.removeListener(_onAccount);
    _next?.cancel();
    super.dispose();
  }
}
