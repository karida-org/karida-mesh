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
  Future<OfflineManager> get _manager =>
      _made ??= OfflineManager.createInstance().then((m) async {
        // Maps can be loaded again, so they do not belong in the backup.
        await Phone.keepMapsOutOfBackup();
        return m;
      });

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
  Stream<StoredPart> save(AreaPlan plan, String language) async* {
    final m = await _manager;
    final box = square(plan.centre, plan.km * 1000);
    yield* _follow(
      plan,
      language,
      m.downloadRegion(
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
      ),
    );
  }

  @override
  Stream<StoredPart> resume(StoredPart part) async* {
    final m = await _manager;
    yield* _follow(
      part.plan,
      part.language,
      m.resumeDownload(regionId: part.id),
    );
  }

  @override
  Future<void> delete(int id) async =>
      (await _manager).deleteRegion(regionId: id);

  static Stream<StoredPart> _follow(
    AreaPlan plan,
    String language,
    Stream<DownloadProgress> from,
  ) => from
      .map((p) => _part(p.region.id, plan, language, p.status))
      .handleError(
        (Object e) => throw PartProblem(
          noInternet:
              (e as OfflineResourceException).reason ==
              OfflineResourceErrorReason.connection,
        ),
        test: (e) => e is OfflineResourceException,
      );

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
