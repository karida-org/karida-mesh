import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/page_width.dart';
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
}
