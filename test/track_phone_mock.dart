import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/tracks/track_line.dart';

/// Stands for the phone during a recording.
class TrackPhoneMock {
  TrackPhoneMock(this.now) {
    _phone.setMockMethodCallHandler(_channel, (c) async {
      if (c.method == 'clock') return steady;
      calls.add(c);
      return switch (c.method) {
        'begin' => refuseBegin,
        'listen' => refuseListen,
        'canRest' || 'rest' => feels,
        _ => null,
      };
    });
  }
  static const _channel = MethodChannel('mesh/track');
  static final _phone =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  DateTime now;

  /// The clock that nobody can set.
  int steady = 5000;
  final calls = <MethodCall>[];
  String? refuseBegin, refuseListen;

  /// It has a sensor for movements.
  bool feels = true;

  List<String> get names => [for (final c in calls) c.method];

  void remove() => _phone.setMockMethodCallHandler(_channel, null);

  Future<void> tell(String what, Object? value) => _phone.handlePlatformMessage(
    'mesh/track',
    const StandardMethodCodec().encodeMethodCall(MethodCall(what, value)),
    (_) {},
  );

  /// So long in the same place, with a position each [seconds].
  Future<void> stand(double metres, Duration time, {int seconds = 5}) async {
    for (var s = 0; s < time.inSeconds; s += seconds) {
      await walk(metres, seconds: seconds);
    }
  }

  Future<void> tap(String action) => tell('action', action);

  /// The phone is so many metres north of the first place, [seconds] later.
  Future<void> walk(double metres, {int seconds = 10, double accuracy = 5}) {
    now = now.add(Duration(seconds: seconds));
    steady += seconds * 1000;
    final f = fixAt(now, metres, accuracy: accuracy);
    return tell('fix', [
      f.time.millisecondsSinceEpoch,
      f.at.lat,
      f.at.lon,
      f.at.accuracy,
      812.0,
      775.0,
      steady,
    ]);
  }
}

/// A made-up place in the sea south of Japan.
Fix fixAt(DateTime time, double metres, {double accuracy = 5}) =>
    Fix(time, Spot(30 + metres / 111195, 139, accuracy: accuracy));
