import 'dart:convert';

import 'geo.dart';

/// The maps to choose from. Karida Maps has made the first two for the app,
/// in Japanese and English. Their addresses never change.
enum MapKind { karida, photo, gsi }

String styleOf(MapKind kind, String language) => switch (kind) {
  MapKind.karida => '$_server/styles/app-outdoor-$language.json',
  MapKind.photo => '$_server/styles/app-photo-$language.json',
  MapKind.gsi => _gsi,
};

const _server = String.fromEnvironment(
  'MAPS',
  defaultValue: 'https://maps.karida.jp',
);

final _gsi = jsonEncode({
  'version': 8,
  'sources': {
    'std': {
      'type': 'raster',
      'tiles': ['https://cyberjapandata.gsi.go.jp/xyz/std/{z}/{x}/{y}.png'],
      'tileSize': 256,
      'minzoom': 5,
      'maxzoom': 18,
    },
  },
  'layers': [
    _ground,
    {'id': 'std', 'type': 'raster', 'source': 'std'},
  ],
});

/// Only a ground, so that people can be shown when no map can be loaded.
final emptyStyle = jsonEncode({
  'version': 8,
  'sources': <String, Object>{},
  'layers': [_ground],
});

const _ground = {
  'id': 'ground',
  'type': 'background',
  'paint': {'background-color': '#eef1f8'},
};

/// Where the map comes from, with the page that explains it.
List<(String, String)> sourcesOf(MapKind kind, String language) => [
  if (kind != MapKind.gsi) ...[
    ('Karida Maps', _site(language)),
    ('© OpenStreetMap contributors', 'https://www.openstreetmap.org/copyright'),
    ('© OpenMapTiles', 'https://openmaptiles.org/'),
    (
      '国土地理院最適化ベクトルタイル (加工して作成)',
      'https://github.com/gsi-cyberjapan/optimal_bvmap',
    ),
    ('現存植生図2024（環境省生物多様性センター） (加工して作成)', 'https://www.biodic.go.jp'),
    ('© Mapterhorn', 'https://mapterhorn.com/attribution'),
  ],
  if (kind != MapKind.karida)
    ('地理院タイル', 'https://maps.gsi.go.jp/development/ichiran.html'),
];

String _site(String language) =>
    language == 'ja' ? 'https://maps.karida.jp/' : 'https://maps.karida.info/';

/// The same place in 3D, in the browser. What follows # stays in the browser,
/// so the place is not sent to anybody.
Uri threeD(MapCamera c, String language) => Uri.parse(
  '${_site(language)}?map=summer&3d=1#at='
  '${c.zoom.clamp(9, 16).toStringAsFixed(1)}/'
  '${c.at.lat.toStringAsFixed(4)}/${c.at.lon.toStringAsFixed(4)}/0/60',
);
