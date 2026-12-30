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
          builder: (_, app) => Opening(skip: [skip], child: app!),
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
      expect(name, findsNothing);
      await t.tap(find.text('x'));
      expect(taps, 1);
    });

    for (final (what, asked) in const [
      ('no animations', FakeAccessibilityFeatures(disableAnimations: true)),
      ('less motion', FakeAccessibilityFeatures(reduceMotion: true)),
      ('screen reader', FakeAccessibilityFeatures(accessibleNavigation: true)),
    ]) {
      testWidgets('left out with $what', (t) async {
        final phone = t.platformDispatcher;
        addTearDown(phone.clearAllTestValues);
        phone.accessibilityFeaturesTestValue = asked;
        await open(t);
        expect(name, findsNothing);

        // Android can tell it a little later.
        phone.clearAccessibilityFeaturesTestValue();
        await open(t);
        await t.pump(const Duration(milliseconds: 20));
        expect(name, findsOneWidget);
        phone.accessibilityFeaturesTestValue = asked;
        await t.pump();
        await t.pump();
        expect(name, findsNothing);
        expect(t.hasRunningAnimations, isFalse);
        await t.tap(find.text('x'));
        expect(taps, 1);
      });
    }

    testWidgets('the app behind it is hidden from helpers', (t) async {
      final semantics = t.ensureSemantics();
      await open(t);
      expect(find.semantics.byLabel('x'), findsNothing);
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('x'), findsOne);
      semantics.dispose();
    });
  });
}
