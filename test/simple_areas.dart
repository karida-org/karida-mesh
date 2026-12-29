import 'dart:async';

import 'package:karida_mesh/app/map/saved_areas.dart';

/// Stands for the maps on the phone. The test says what arrives.
class SimpleAreas implements AreaStore {
  SimpleAreas([Iterable<StoredPart> there = const []]) {
    for (final p in there) {
      parts[p.id] = p;
    }
  }
  final Map<int, StoredPart> parts = {};

  /// What is being saved now, the newest last.
  final List<StreamController<StoredPart>> running = [];
  final List<String> asked = [];
  final List<String> deleted = [];

  @override
  bool? online = true;

  @override
  Future<List<StoredPart>> list() async {
    if (broken) throw StateError('broken');
    final now = [...parts.values];
    await slow?.future;
    return now;
  }

  /// Lets [list] wait, with what it has read at the beginning.
  Completer<void>? slow;

  /// The phone deletes the first part only and then fails.
  bool half = false;

  /// Lets [delete] wait.
  Completer<void>? deleting;

  @override
  Stream<StoredPart> save(AreaPlan plan, String language) {
    final id = parts.length + 1;
    asked.add('save ${plan.name} $language');
    return _go(parts[id] = StoredPart(id, plan, language));
  }

  @override
  Stream<StoredPart> resume(StoredPart part) {
    asked.add('resume ${part.plan.name} ${part.language}');
    return _go(part);
  }

  Stream<StoredPart> _go(StoredPart p) {
    late final StreamController<StoredPart> c;
    c = StreamController(
      onCancel: () {
        running.remove(c);
        if (cancelFails) throw StateError('cancel');
      },
    );
    running.add(c);
    _last = p;
    return c.stream;
  }

  bool cancelFails = false;
  late StoredPart _last;

  Future<void> arrives(double share, {int bytes = 0}) async {
    final p = StoredPart(
      _last.id,
      _last.plan,
      _last.language,
      bytes: bytes,
      share: share,
      complete: share == 1,
    );
    parts[p.id] = p;
    running.last.add(p);
    if (p.complete) unawaited(running.last.close());
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> fails(Object e) async {
    running.last.addError(e);
    await Future<void>.delayed(Duration.zero);
  }

  /// The phone cannot delete or read right now.
  bool broken = false;

  @override
  Future<void> delete(String key) async {
    await deleting?.future;
    if (broken) throw StateError('broken');
    if (half) {
      parts.remove(parts.values.firstWhere((p) => p.plan.key == key).id);
      throw StateError('half');
    }
    parts.removeWhere((_, p) => p.plan.key == key);
    deleted.add(key);
  }

  /// Nothing more comes.
  Future<void> ends() async {
    unawaited(running.last.close());
    await Future<void>.delayed(Duration.zero);
  }
}
