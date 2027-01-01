import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/mesh_store.dart';
import '../../data/sync/backup_choice.dart';
import '../../data/sync/sync_run.dart';
import '../../data/sync/sync_server.dart';
import '../../log/app_log.dart';

/// Decides when waypoints and tracks go to Karida Cloud and come from there:
/// when the app comes to the front, and a moment after a change. Nothing is
/// sent before the person agreed.
///
/// The log gets only counts and codes.
class BackupController extends ChangeNotifier with WidgetsBindingObserver {
  BackupController(
    this._store,
    this._server,
    this._log, {
    required this._account,
    required this.person,
    this.onArrived,
  });

  final MeshStore _store;
  final SyncServer _server;
  final AppLog _log;
  final Listenable _account;

  /// Who is signed in now, with a complete account.
  final String? Function() person;

  /// Something from another phone is here now.
  final void Function()? onArrived;

  /// Several changes, one after the other, go together.
  static const afterChange = Duration(seconds: 3);
  static const firstPause = Duration(seconds: 5);
  static const longestPause = Duration(minutes: 30);

  /// Without an answer from Karida Cloud, mostly because there is no internet.
  /// A try costs nothing then, and who looks at the app should not wait long
  /// after the internet is back.
  static const longestWithoutAnswer = Duration(minutes: 1);

  BackupChoice? _choice;
  Timer? _next;
  Duration _pause = firstPause;
  Future<void>? _running;
  bool _front = false;
  bool _wasOn = false;
  bool _disposed = false;

  /// There is something to do since the last run began.
  bool _changed = false;

  /// The last try did not work. The next one comes by itself.
  bool _failed = false;
  bool get failed => _failed;
  bool _noAnswer = false;

  /// How many Karida Cloud did not take, for example because of its limits.
  int _refused = 0;
  int get refused => _refused;

  bool _deleting = false;
  bool get deleting => _deleting;

  void begin() {
    WidgetsBinding.instance.addObserver(this);
    _account.addListener(_onAccount);
    _store.notes.onChange = _onChange;
    final screen = WidgetsBinding.instance.lifecycleState;
    // Without a screen the system started the app for the radio only.
    _front =
        screen == AppLifecycleState.resumed ||
        screen == AppLifecycleState.inactive;
    _onAccount();
  }

  // What the screens show.

  /// False if nobody is signed in, or the account is not complete.
  bool get isReady => _choice != null && _choice!.account == person();

  /// The question has not been answered yet.
  bool get asks => isReady && !_choice!.decided;

  /// The question was never on the screen.
  bool get isNew => asks && !_choice!.shown && _shownTo != _choice!.account;

  /// Also if the phone could not store it: otherwise it would come back again
  /// and again.
  String? _shownTo;

  /// Somebody else was signed in here before.
  bool get other => isReady && _choice!.other;
  bool get isOn => isReady && _choice!.decided && _choice!.isOn;

  /// Somebody deleted the backup in Karida Cloud or on another phone.
  bool get wasDeleted => isReady && _choice!.deleted;
  bool get isRunning => _running != null;

  int get waiting => _store.sync.waiting;
  ({int waypoints, int tracks}) get count => _store.sync.count;

  /// When all was saved the last time. Null: never, or to another account.
  DateTime? get savedAt => switch (_store.sync.state) {
    final state? when state.account == person() => state.saved,
    _ => null,
  };

  /// The points of some tracks from another phone are still missing.
  bool get isLoading => waiting == 0 && !_store.sync.isComplete;

  int get partial => _store.sync.partial;

  bool mayBeSaved(String kind, int id) => _store.sync.mayBeSaved(kind, id);

  /// Somebody else saved on this phone before.
  bool get deletesForOther =>
      _choice != null &&
      (_store.sync.state?.account ?? _choice!.account) != _choice!.account;

  /// What is deleted on this phone now goes in Karida Cloud too, but only when
  /// saving goes on: it is off, or nobody is signed in.
  bool get deletesLater =>
      !isOn &&
      _choice != null &&
      _store.sync.state?.account == _choice!.account;

  // What the person does.

  void shown() {
    if (!isNew) return;
    _shownTo = _choice!.account;
    try {
      _store.sync.choice.show();
    } catch (e) {
      _logProblem('backup_not_stored', e);
    }
    _read();
  }

  /// The answer to the question, or the switch later. Everything stays where
  /// it is: switched off, this phone only stops. False if the phone could not
  /// store it, for example because it is full.
  bool choose({required bool on}) {
    if (!isReady || _deleting) return false;
    try {
      _write(on: on);
    } catch (e) {
      _logProblem('backup_not_switched', e);
      _read();
      return false;
    }
    _log.add('backup_switched', {'on': on});
    _read();
    on ? unawaited(_run()) : _next?.cancel();
    return true;
  }

  void _write({required bool on}) {
    if (!on) _store.sync.switchOff();
    _store.sync.choice.choose(on: on);
    _failed = false;
    _refused = 0;
    _pause = firstPause;
  }

  /// Deletes what is saved in Karida Cloud, also from other phones. What is on
  /// this phone stays. False if that did not work. The switch is off then too:
  /// the person does not want it there.
  Future<bool> delete() async {
    final who = person();
    if (who == null || !isReady || _deleting) return false;
    _deleting = true;
    _next?.cancel();
    try {
      _write(on: false);
      _read();
      // It ends at its next step. Until then it could still send something.
      await _running;
      if (_disposed || person() != who) return false;
      await _server.delete();
      if (_disposed) return true;
      // Also if the person has signed out meanwhile.
      _store.sync.end(who, here: true);
      _log.add('backup_deleted');
      return true;
    } catch (e) {
      if (!_disposed) _logProblem('backup_not_deleted', e);
      return false;
    } finally {
      _deleting = false;
      _read();
    }
  }

  // When it runs.

  void _onAccount() {
    if (_disposed) return;
    if (person() case final who?) _store.sync.choice.meet(who);
    final before = _wasOn;
    _read();
    if (!isOn) {
      _next?.cancel();
    } else if (!before && _front) {
      unawaited(_run());
    }
  }

  /// Called in the middle of a change in the database.
  void _onChange() {
    _changed = true;
    scheduleMicrotask(() {
      if (_disposed) return;
      notifyListeners();
      _soon(afterChange);
    });
  }

  void _soon(Duration wait) {
    _next?.cancel();
    if (_front && isOn && !_deleting) _next = Timer(wait, _run);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _front = true;
        _pause = firstPause;
        unawaited(_run());
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _front = false;
        _next?.cancel();
        // People set a waypoint and put the phone away.
        if (_changed || _failed) unawaited(_run());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
    }
  }

  Future<void> _run() async {
    _next?.cancel();
    final who = person();
    if (_disposed || _running != null || _deleting || !isOn || who == null) {
      return;
    }
    _changed = false;
    final run = _running = _exchange(who);
    notifyListeners();
    await run;
    _running = null;
    if (_disposed) return;
    _read();
    if (_failed) {
      final most = _noAnswer ? longestWithoutAnswer : longestPause;
      _soon(_pause < most ? _pause : most);
      final longer = _pause * 2;
      _pause = longer < most ? longer : most;
      return;
    }
    _pause = firstPause;
    if (!_changed) return;
    // Left while it ran: no later moment comes.
    _front ? _soon(afterChange) : unawaited(_run());
  }

  Future<void> _exchange(String who) async {
    try {
      final state = _store.sync.state;
      if (state == null || state.account != who || !state.isOn) {
        final ids = await _server.start();
        if (_disposed) return;
        // Switched off, or somebody else is here now.
        if (person() != who || !isOn) {
          _changed = true;
          return;
        }
        if (state?.account == who && state!.ids.backup != ids.backup) {
          // Deleted from another phone while it was off here. The new one is
          // empty, and only the person may fill it.
          _store.sync.end(who);
          _log.add('backup_gone');
          return;
        }
        _store.sync.switchOn(who, ids);
      }
      final run = SyncRun(
        _store.sync,
        _store.tracks,
        _server,
        account: () => _disposed ? null : person(),
        onArrived: onArrived,
      );
      final end = await run.go();
      if (_disposed) return;
      _failed = false;
      _refused = run.refused;
      if (end == SyncEnd.gone) _log.add('backup_gone');
      // Off and on again, or signed out and in again.
      if (end == SyncEnd.changed || end == SyncEnd.off) _changed = true;
    } on BackupStopped {
      if (_disposed) return;
      _changed = true;
    } catch (e) {
      if (_disposed) return;
      // Also a full phone, or an answer nobody expected.
      _failed = true;
      _noAnswer = e is BackupProblem && e.status == 0;
      _logProblem('backup_waits', e);
    }
    onArrived?.call();
  }

  void _logProblem(String event, Object e) => _log.add(event, {
    'reason': '${e.runtimeType}',
    if (e is BackupProblem) 'status': e.status,
    if (e is BackupProblem) 'code': ?e.code,
  });

  void _read() {
    if (_disposed) return;
    _choice = _store.sync.choice.now;
    _wasOn = isOn;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _account.removeListener(_onAccount);
    _store.notes.onChange = null;
    _next?.cancel();
    super.dispose();
  }
}
