import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/account/account_controller.dart';
import 'app/account/account_scope.dart';
import 'app/account/cloud_settings.dart';
import 'app/app_controller.dart';
import 'app/backup/backup_controller.dart';
import 'app/backup/backup_scope.dart';
import 'app/close_keyboard.dart';
import 'app/home_screen.dart';
import 'app/licences.dart';
import 'app/map/map_input.dart';
import 'app/map/phone_areas.dart';
import 'app/map/phone_map.dart';
import 'app/map/saved_areas.dart';
import 'app/map/search/found_place.dart';
import 'app/phone.dart';
import 'app/plans/plans_controller.dart';
import 'app/plans/plans_scope.dart';
import 'app/start/opening.dart';
import 'data/plan_server.dart';
import 'data/sync/cloud_sync_server.dart';
import 'l10n/app_localizations.dart';
import 'notify/local_notifier.dart';
import 'report/error_report.dart';
import 'report/error_reports.dart';
import 'theme/mesh_theme.dart';

Future<void> main() async {
  startWithLicences();
  final folder = await getApplicationSupportDirectory();
  // Only Karida's own builds have an address, see docs/releasing.md.
  final address = ReportAddress.from(
    const String.fromEnvironment('KARIDA_MESH_REPORTS'),
  );
  final reports = ErrorReports(folder, post: address?.post, phone: Phone.info)
    ..listen();
  unawaited(reports.send());
  final c = AppController(folder, reports: reports, notifier: LocalNotifier());
  await c.begin();
  final cloud = CloudSettings.fromBuild();
  final account = cloud == null
      ? null
      : AccountController(cloud, folder: folder, log: c.log);
  late final BackupController? backup;
  backup = cloud == null || account == null || !cloud.backup
      ? null
      : BackupController(
          c.kept,
          CloudSyncServer(
            url: cloud.url,
            key: cloud.key,
            token: account.token,
            person: () => account.person,
            isOn: () => backup?.isOn ?? false,
            client: http.Client(),
          ),
          c.log,
          account: account,
          person: () => account.person,
          onArrived: c.onArrived,
        );
  if (account != null && backup == null) {
    // For a later version that saves: whose waypoints and tracks these may be.
    account.addListener(() {
      if (account.person case final who?) c.kept.sync.choice.meet(who);
    });
  }
  final plans = cloud == null || account == null
      ? null
      : PlansController(
          c.kept.plans,
          PlanServer(
            url: cloud.url,
            key: cloud.key,
            token: account.token,
            person: () => account.person,
            client: http.Client(),
          ),
          c.log,
          account: account,
          person: () => account.person,
          hasLeft: (whose) =>
              account.isSignedOut ||
              (account.userId != null && account.userId != whose),
        );
  runApp(
    AccountScope(
      account,
      child: BackupScope(
        backup,
        child: PlansScope(
          plans,
          child: KaridaMesh(c, areas: PhoneAreas(), opening: true),
        ),
      ),
    ),
  );
  await account?.begin(); // The app never waits for it.
  backup?.begin();
  plans?.begin();
}

class KaridaMesh extends StatelessWidget {
  const KaridaMesh(
    this.controller, {
    required this.areas,
    this.locale,
    this.opening = false,
    this.map = PhoneMap.new,
    this.search = searchPlaces,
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

  /// Tests must not ask the internet.
  final PlaceSearch search;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Karida Mesh',
    theme: MeshTheme.light,
    darkTheme: MeshTheme.dark,
    locale: locale,
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    builder: (_, app) {
      final screens = CloseKeyboard(child: app!);
      return opening
          ? Opening(
              skip: [controller.openTalk, controller.openLink],
              child: screens,
            )
          : screens;
    },
    home: HomeScreen(controller, map: map, areas: areas, search: search),
  );
}
