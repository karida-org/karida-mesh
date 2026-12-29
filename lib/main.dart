import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app_controller.dart';
import 'app/home_screen.dart';
import 'app/map/map_input.dart';
import 'app/map/phone_areas.dart';
import 'app/map/phone_map.dart';
import 'app/map/saved_areas.dart';
import 'l10n/app_localizations.dart';
import 'notify/local_notifier.dart';
import 'theme/mesh_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final c = AppController(
    await getApplicationSupportDirectory(),
    notifier: LocalNotifier(),
  );
  await c.begin();
  runApp(KaridaMesh(c, areas: PhoneAreas()));
}

class KaridaMesh extends StatelessWidget {
  const KaridaMesh(
    this.controller, {
    required this.areas,
    this.locale,
    this.map = PhoneMap.new,
    super.key,
  });
  final AppController controller;
  final AreaStore areas;

  /// Only for tests. Otherwise the language of the phone.
  final Locale? locale;

  /// Tests use a simple one: the real map is made by the phone.
  final MapBuilder map;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Karida Mesh',
    theme: MeshTheme.light,
    darkTheme: MeshTheme.dark,
    locale: locale,
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    home: HomeScreen(controller, map: map, areas: areas),
  );
}
