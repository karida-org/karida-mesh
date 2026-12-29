import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/start/mark_painter.dart';
import 'package:karida_mesh/app/start/mark_paths.dart';
import 'package:karida_mesh/app/start/opening.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the whole mark is read', () {
    final all = [MarkPaths.bean, ...MarkPaths.waves, ...MarkPaths.seeds]
        .map(MarkPainter.readPath)
        .expand((p) => p.computeMetrics())
        .expand(
          (m) => [
            for (var i = 0; i <= 200; i++)
              m.getTangentForOffset(m.length * i / 200)!.position,
          ],
        )
        .map((o) => o & Size.zero)
        .reduce((a, b) => a.expandToInclude(b));
    expect(all.left, closeTo(107, 2));
    expect(all.top, closeTo(54, 2));
    expect(all.right, closeTo(532, 2));
    expect(all.bottom, closeTo(586, 2));
  });

  group('opening', () {
    var taps = 0;
    Future<ValueNotifier<String?>> open(WidgetTester t, {String? talk}) async {
      taps = 0;
      final skip = ValueNotifier<String?>(talk);
      await t.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: MeshTheme.light,
          builder: (_, app) => Opening(skip: skip, child: app!),
          home: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => taps++,
                child: const Text('x'),
              ),
            ),
          ),
        ),
      );
      return skip;
    }

    final name = find.text('Karida Mesh');

    testWidgets('shows the name and goes away by itself', (t) async {
      await open(t);
      await t.pump(const Duration(milliseconds: 2300));
      expect(name, findsOneWidget);
      await t.pumpAndSettle();
      expect(name, findsNothing);
      await t.tap(find.text('x'));
      expect(taps, 1);
    });

    testWidgets('a tap ends it soon', (t) async {
      await open(t);
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(find.text('x'), warnIfMissed: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      await t.pump();
      expect(name, findsNothing);
      expect(taps, 0);
    });

    testWidgets('never in the way of a message', (t) async {
      await open(t, talk: 'team');
      expect(name, findsNothing);
      final skip = await open(t);
      await t.pump(const Duration(milliseconds: 100));
      skip.value = 'team';
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      await t.pump();
      expect(name, findsNothing);
    });

    testWidgets('no motion when the phone asks for that', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await open(t);
      final painter = t
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<MarkPainter>()
          .single;
      expect((painter.bean, painter.signal), (1, 1));
      expect(painter.seeds, [1, 1, 1]);
      await t.pumpAndSettle();
      expect(name, findsNothing);
    });
  });
}
