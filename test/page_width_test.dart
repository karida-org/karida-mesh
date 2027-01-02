import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/map_panel.dart';
import 'package:karida_mesh/app/page_width.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<Rect> shown(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PageArea(child: SizedBox.expand(key: Key('page'))),
        ),
      ),
    );
    return tester.getRect(find.byKey(const Key('page')));
  }

  testWidgets('a phone uses its whole width', (tester) async {
    expect(
      await shown(tester, const Size(390, 844)),
      const Rect.fromLTWH(0, 0, 390, 844),
    );
  });

  testWidgets('on a tablet the page is in the middle', (tester) async {
    expect(
      await shown(tester, const Size(1366, 1024)),
      const Rect.fromLTWH(323, 0, 720, 1024),
    );
  });

  testWidgets('a panel over the map: wide surface, content in the middle', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 1366);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: MapPanel(
              title: 'Boat',
              lines: const [],
              onClose: () {},
              children: const [SizedBox(key: Key('row'), height: 50)],
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MapPanel)).width, 1024);
    expect(tester.getSize(find.byType(MapPanel)).height, lessThan(200));
    final row = tester.getRect(find.byKey(const Key('row')));
    expect((row.left, row.width), (152, 720));
  });
}
