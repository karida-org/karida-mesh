import 'dart:convert';

/// The maps to choose from. Karida Maps has made the first two for the app,
/// in Japanese and English. Their addresses never change.
enum MapKind { karida, photo, gsi }

String styleOf(MapKind kind, String language) => switch (kind) {
  MapKind.karida => '$mapServer/styles/app-outdoor-$language.json',
  MapKind.photo => '$mapServer/styles/app-photo-$language.json',
  MapKind.gsi => _gsi,
};

/// Styles, maps and the search for places.
const mapServer = String.fromEnvironment(
  'MAPS',
  defaultValue: 'https://maps.karida.jp',
);

/// The heights for 3D. Every map has a source with this name.
const relief = 'relief';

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
    relief: {
      'type': 'raster-dem',
      'tiles': ['$mapServer/tiles/relief/live/{z}/{x}/{y}.webp'],
      'encoding': 'terrarium',
      'tileSize': 512,
      'maxzoom': 14,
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
List<(String, String)> sourcesOf(
  MapKind kind,
  String language, {
  required bool threeD,
}) => [
  if (kind != MapKind.gsi) ...[
    ('Karida Maps', _site(language)),
    ('© OpenStreetMap contributors', 'https://www.openstreetmap.org/copyright'),
    ('© OpenMapTiles', 'https://openmaptiles.org/'),
    (
      '国土地理院最適化ベクトルタイル (加工して作成)',
      'https://github.com/gsi-cyberjapan/optimal_bvmap',
    ),
    ('現存植生図2024（環境省生物多様性センター） (加工して作成)', 'https://www.biodic.go.jp'),
  ],
  if (kind != MapKind.gsi || threeD)
    ('© Mapterhorn', 'https://mapterhorn.com/attribution'),
  if (kind != MapKind.karida)
    ('地理院タイル', 'https://maps.gsi.go.jp/development/ichiran.html'),
];

String _site(String language) =>
    language == 'ja' ? 'https://maps.karida.jp/' : 'https://maps.karida.info/';
