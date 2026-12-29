import 'dart:async';
import 'dart:ui';

import 'package:maplibre/maplibre.dart';

import '../phone.dart';
import 'geo.dart';
import 'map_kind.dart';
import 'saved_areas.dart';

/// Saved maps in the storage of the map package. The normal map finds them
/// there by itself.
class PhoneAreas implements AreaStore {
  Future<OfflineManager>? _made;
  Future<OfflineManager> get _manager => _made ??= _make();

  Future<OfflineManager> _make() async {
    try {
      final m = await OfflineManager.createInstance();
      // Maps can be loaded again, so they do not belong in the backup.
      await Phone.keepMapsOutOfBackup();
      return m;
    } catch (_) {
      _made = null; // The next one may try again.
      rethrow;
    }
  }

  @override
  bool? get online => MapLibreNetwork.deviceOnline;

  @override
  Future<List<StoredPart>> list() async {
    final m = await _manager;
    return [
      for (final r in await m.listOfflineRegions())
        if (_read(r) case (final plan, final language)?)
          _part(r.id, plan, language, await m.getRegionStatus(regionId: r.id)),
    ];
  }

  @override
  Stream<StoredPart> save(AreaPlan plan, String language) {
    final box = square(plan.centre, plan.km * 1000);
    return _follow(plan, language, (m) async {
      // A cancel may have come before the app knew about this one.
      for (final r in await m.listOfflineRegions()) {
        if (_read(r) case (final p, final l)?
            when p.key == plan.key && l == language) {
          return m.resumeDownload(regionId: r.id);
        }
      }
      return m.downloadRegion(
        definition: OfflineTilePyramidRegionDefinition(
          bounds: GeoBox(
            west: box.first.lon,
            south: box.first.lat,
            east: box[2].lon,
            north: box[2].lat,
          ),
          styleUrl: styleOf(MapKind.karida, language),
          minZoom: 4,
          // The map has nothing finer. It is only drawn larger from there on.
          maxZoom: 16,
          pixelRatio: PlatformDispatcher.instance.views.first.devicePixelRatio,
        ),
        metadata: {
          'area': plan.key,
          'name': plan.name,
          'lat': plan.centre.lat,
          'lon': plan.centre.lon,
          'km': plan.km,
          'made': plan.made.millisecondsSinceEpoch,
          'language': language,
        },
      );
    });
  }

  @override
  Stream<StoredPart> resume(StoredPart part) => _follow(
    part.plan,
    part.language,
    (m) async => m.resumeDownload(regionId: part.id),
  );

  @override
  Future<void> delete(String key) async {
    _deleted.add(key);
    final m = await _manager;
    for (final r in await m.listOfflineRegions()) {
      if (_read(r) case (final plan, _)? when plan.key == key) {
        await m.deleteRegion(regionId: r.id);
      }
    }
  }

  /// Two things of the package need care:
  /// - Its last message says "complete" also when the server has refused files.
  ///   Only the status in the storage is true.
  /// - A cancel while the region is still being made does not stop it. So a
  ///   cancel waits here until the first message.
  static const _makingTime = Duration(seconds: 10);

  /// What the phone makes of these later has to go too.
  final Set<String> _deleted = {};

  Stream<StoredPart> _follow(
    AreaPlan plan,
    String language,
    Future<Stream<DownloadProgress>> Function(OfflineManager m) start,
  ) {
    late final StreamController<StoredPart> out;
    StreamSubscription<void>? from;
    final begun = Completer<void>();
    void begin() {
      if (!begun.isCompleted) begun.complete();
    }

    var cancelled = false;
    out = StreamController(
      onListen: () async {
        try {
          final m = await _manager;
          final its = await start(m);
          if (cancelled) return begin();
          from = its
              .asyncMap((p) async {
                begin();
                final id = p.region.id;
                final status = p.status.complete
                    ? await m.getRegionStatus(regionId: id)
                    : p.status;
                if (!out.isClosed) out.add(_part(id, plan, language, status));
              })
              .listen(
                (_) {},
                onError: (Object e, StackTrace s) {
                  begin();
                  if (out.isClosed) return;
                  out.addError(
                    e is OfflineResourceException
                        ? PartProblem(
                            noInternet:
                                e.reason ==
                                OfflineResourceErrorReason.connection,
                          )
                        : e,
                    s,
                  );
                },
                onDone: () {
                  begin();
                  unawaited(out.close());
                },
              );
        } catch (e, s) {
          begin();
          if (out.isClosed) return;
          out.addError(e, s);
          await out.close();
        }
      },
      onCancel: () async {
        cancelled = true;
        final stopped = begun.future.then((_) => from?.cancel());
        // The phone may be busy for longer. It is stopped then a little later.
        await stopped.timeout(
          _makingTime,
          onTimeout: () {
            stopped.then((_) async {
              if (_deleted.contains(plan.key)) await delete(plan.key);
            }).ignore();
            return null;
          },
        );
      },
    );
    return out.stream;
  }

  static StoredPart _part(
    int id,
    AreaPlan plan,
    String language,
    OfflineRegionStatus s,
  ) => StoredPart(
    id,
    plan,
    language,
    complete: s.complete,
    bytes: s.completedResourceSize,
    share: s.progress,
  );

  static (AreaPlan, String)? _read(OfflineRegion r) => switch (r.metadata) {
    {
      'area': final String key,
      'name': final String name,
      'lat': final num lat,
      'lon': final num lon,
      'km': final num km,
      'made': final int made,
      'language': final String language,
    } =>
      (
        AreaPlan(
          key: key,
          name: name,
          centre: Spot(lat.toDouble(), lon.toDouble()),
          km: km.toDouble(),
          made: DateTime.fromMillisecondsSinceEpoch(made),
        ),
        language,
      ),
    _ => null,
  };
}
