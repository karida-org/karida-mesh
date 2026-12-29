import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/touch_hold.dart';

void main() {
  late bool moving;
  late int stops;
  late TouchHold hold;
  const pause = Duration(milliseconds: 500);

  setUp(() {
    moving = false;
    stops = 0;
    hold = TouchHold(
      isMoving: () => moving,
      onChange: () {},
      onStop: () => stops++,
    );
  });

  testWidgets('a tap only holds it for a moment', (t) async {
    hold.down();
    expect(hold.held, isTrue);
    hold.up();
    expect(hold.held, isTrue);
    await t.pump(pause);
    expect((hold.held, stops), (false, 0));
  });

  testWidgets('moved away: it stops when the map rests', (t) async {
    hold.down();
    moving = true;
    hold.up();
    // The map still glides.
    await t.pump(pause);
    expect((hold.held, stops), (true, 0));
    moving = false;
    hold.moveEnded(panned: true);
    expect((hold.held, stops), (false, 1));
  });

  testWidgets('two fingers zoom and move: it goes on', (t) async {
    hold
      ..down()
      ..down();
    hold.up();
    await t.pump(pause);
    expect(hold.held, isTrue);
    hold
      ..up()
      ..moveEnded(panned: true, zoomed: true);
    await t.pump(pause);
    expect((hold.held, stops), (false, 0));
  });

  testWidgets('moved away right after zooming: it stops', (t) async {
    hold
      ..down()
      ..down()
      ..up()
      ..up();
    moving = true;
    await t.pump(const Duration(milliseconds: 100));
    hold
      ..down()
      // The zoom ends only now.
      ..moveEnded(zoomed: true)
      ..up()
      ..moveEnded(panned: true);
    expect((hold.held, stops), (false, 1));
  });

  testWidgets('fingers seldom leave together', (t) async {
    hold
      ..down()
      ..down()
      ..up()
      ..moveEnded(zoomed: true)
      ..up()
      ..moveEnded(panned: true);
    await t.pump(pause);
    expect((hold.held, stops), (false, 0));
  });

  testWidgets('a double tap is not cut short', (t) async {
    hold
      ..down()
      ..up();
    await t.pump(const Duration(milliseconds: 200));
    hold
      ..down()
      ..up();
    moving = true;
    await t.pump(pause);
    expect(hold.held, isTrue);
    moving = false;
    hold.moveEnded(zoomed: true);
    expect((hold.held, stops), (false, 0));
  });

  testWidgets('the end of a move from before does not matter', (t) async {
    hold.down();
    hold.moveEnded();
    expect(hold.held, isTrue);
    hold.reset();
    await t.pump(pause);
    expect((hold.held, stops), (false, 0));
  });
}
