import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/account/account_controller.dart';
import 'app/account/account_scope.dart';
import 'app/account/cloud_settings.dart';
import 'app/app_controller.dart';
import 'app/home_screen.dart';
import 'app/map/map_input.dart';
import 'app/map/phone_areas.dart';
import 'app/map/phone_map.dart';
import 'app/map/saved_areas.dart';
import 'app/phone.dart';
import 'app/start/opening.dart';
import 'app/track_test/track_log.dart';
import 'app/track_test/track_recorder.dart';
import 'l10n/app_localizations.dart';
import 'notify/local_notifier.dart';
import 'report/error_report.dart';
import 'report/error_reports.dart';
import 'theme/mesh_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'M PLUS Rounded 1c',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final folder = await getApplicationSupportDirectory();
  // Only Karida's own builds have an address, see docs/releasing.md.
  final address = ReportAddress.from(
    const String.fromEnvironment('KARIDA_MESH_REPORTS'),
  );
  final reports = ErrorReports(folder, post: address?.post, phone: Phone.info)
    ..listen();
  unawaited(reports.send());
  final c = AppController(folder, reports: reports, notifier: LocalNotifier());
  if (Platform.isAndroid) {
    // Before the connection: positions must not wait for it.
    final tracks = TrackRecorder(TrackLog('${folder.path}/track-test.db'));
    TrackRecorder.instance = tracks;
    unawaited(tracks.begin());
  }
  await c.begin();
  final cloud = CloudSettings.fromBuild();
  final account = cloud == null
      ? null
      : AccountController(cloud, folder: folder, log: c.log);
  runApp(
    AccountScope(
      account,
      child: KaridaMesh(c, areas: PhoneAreas(), opening: true),
    ),
  );
  await account?.begin(); // The app never waits for it.
}

class KaridaMesh extends StatelessWidget {
  const KaridaMesh(
    this.controller, {
    required this.areas,
    this.locale,
    this.opening = false,
    this.map = PhoneMap.new,
    super.key,
  });
  final AppController controller;
  final AreaStore areas;

  /// Show the moving logo first. Not in the tests of the screens.
  final bool opening;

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
    builder: opening
        ? (_, app) => Opening(skip: controller.openTalk, child: app!)
        : null,
    home: HomeScreen(controller, map: map, areas: areas),
  );
}
