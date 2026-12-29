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
  final List<int> deleted = [];

  @override
  bool? online = true;

  @override
  Future<List<StoredPart>> list() async => [...parts.values];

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
    c = StreamController(onCancel: () => running.remove(c));
    running.add(c);
    _last = p;
    return c.stream;
  }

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
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> fails(Object e) async {
    running.last.addError(e);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<void> delete(int id) async {
    parts.remove(id);
    deleted.add(id);
  }
}
