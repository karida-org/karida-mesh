import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app_controller.dart';
import 'app/home_screen.dart';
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
  runApp(KaridaMesh(c));
}

class KaridaMesh extends StatelessWidget {
  const KaridaMesh(this.controller, {this.locale, super.key});
  final AppController controller;

  /// Only for tests. Otherwise the language of the phone.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Karida Mesh',
    theme: MeshTheme.light,
    darkTheme: MeshTheme.dark,
    locale: locale,
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    home: HomeScreen(controller),
  );
}
