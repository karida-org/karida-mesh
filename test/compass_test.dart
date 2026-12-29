import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/compass.dart';
import 'package:maplibre/maplibre.dart' show UserHeading;
import 'package:material_ui/material_ui.dart';

void main() {
  const channel = EventChannel('mesh/compass');
  late MockStreamHandlerEventSink phone;
  var listening = 0;

  void state(AppLifecycleState s) =>
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(s);

  // An event takes a few turns to arrive.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.pump();
    }
  }

  // Inside of the test, because it has a clock of its own.
  void mock() {
    listening = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          channel,
          MockStreamHandler.inline(
            onListen: (_, sink) {
              listening++;
              phone = sink;
            },
            onCancel: (_) => listening--,
          ),
        );
  }

  test('the shorter way round', () {
    expect(turn(359, 1), 2);
    expect(turn(1, 359), -2);
    expect(turn(90, 45), -45);
    expect(turn(0, 180).abs(), 180);
  });

  testWidgets('only while somebody looks at the map', (t) async {
    mock();
    final c = Compass();
    await settle(t);
    expect(listening, 0);
    c.wanted = true;
    await settle(t);
    expect((listening, c.value), (1, CompassState.waiting));
    phone.success([90.0, 10.0]);
    await settle(t);
    expect(c.value, CompassState.good);

    state(AppLifecycleState.inactive);
    state(AppLifecycleState.hidden);
    await settle(t);
    expect((listening, c.value), (0, CompassState.waiting));
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.resumed);
    await settle(t);
    expect(listening, 1);

    c.wanted = false;
    await settle(t);
    expect(listening, 0);
    c.dispose();
    await settle(t);
  });

  testWidgets('small turns are left out, also around north', (t) async {
    mock();
    final c = Compass()..wanted = true;
    await settle(t);
    final all = <double>[];
    final sub = c.headings.listen((UserHeading h) => all.add(h.heading));
    for (final d in [359.0, 0.5, 358.0, 1.5, 3.0, 4.0]) {
      phone.success([d, 10.0]);
      await settle(t);
    }
    expect(all, [359.0, 1.5, 4.0]);

    // Who comes later gets the last one at once.
    final late = <double>[];
    final other = c.headings.listen((h) => late.add(h.heading));
    await settle(t);
    expect(late, [4.0]);
    unawaited(sub.cancel());
    unawaited(other.cancel());
    c.dispose();
    await settle(t);
  });

  testWidgets('bad only after a while, and good again', (t) async {
    mock();
    final c = Compass()..wanted = true;
    await settle(t);
    phone.success([90.0, 10.0]);
    await settle(t);
    phone.success([90.0, 180.0]);
    await settle(t);
    expect(c.value, CompassState.good);
    // It was only for a moment.
    phone.success([90.0, 10.0]);
    await settle(t);
    await t.pump(const Duration(seconds: 3));
    expect(c.value, CompassState.good);

    phone.success([90.0, 180.0]);
    await settle(t);
    await t.pump(const Duration(seconds: 3));
    expect(c.value, CompassState.bad);
    // Not good enough yet to come back.
    phone.success([90.0, 40.0]);
    await settle(t);
    expect(c.value, CompassState.bad);
    phone.success([90.0, 20.0]);
    await settle(t);
    expect(c.value, CompassState.good);
    c.dispose();
    await settle(t);
  });

  testWidgets('a compass that says nothing is a bad one', (t) async {
    mock();
    final c = Compass()..wanted = true;
    await settle(t);
    await t.pump(const Duration(seconds: 11));
    expect(c.value, CompassState.bad);
    phone.success([90.0, 10.0]);
    await settle(t);
    expect(c.value, CompassState.good);
    c.dispose();
    await settle(t);
  });

  testWidgets('a phone without a compass', (t) async {
    mock();
    final c = Compass()..wanted = true;
    await settle(t);
    phone.success('missing');
    await settle(t);
    expect(c.value, CompassState.missing);
    c.dispose();
    await settle(t);
  });

  testWidgets('two maps share one compass', (t) async {
    mock();
    final a = Compass()..wanted = true;
    await settle(t);
    phone.success([90.0, 10.0]);
    await settle(t);
    final b = Compass()..wanted = true;
    await settle(t);
    // The phone lies still, so nothing new comes.
    expect((listening, b.value), (1, CompassState.good));
    a.dispose();
    await settle(t);
    expect(listening, 1);
    b.dispose();
    await settle(t);
    expect(listening, 0);
  });
}
