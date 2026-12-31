import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../geo.dart';
import 'track_line.dart';

/// Why a recording did not start.
enum TrackProblem { exact, refused, storage }

/// What the phone does for a recording: positions with the screen off, and the
/// permanent notification. Android only so far.
class TrackPhone {
  static const _channel = MethodChannel('mesh/track');

  /// The iPhone needs its own part for this, which is not there yet.
  static bool get supported => defaultTargetPlatform == TargetPlatform.android;

  /// [onAction]: "pause", "continue" and "finish" from the notification,
  /// "off" and "on" when somebody switches location, "moved" at the end of a
  /// [rest], and "refused" when the phone does not let the recording go on.
  void listen({
    required void Function(Fix f) onFix,
    required void Function(String action) onAction,
  }) => _channel.setMethodCallHandler((call) async {
    switch ((call.method, call.arguments)) {
      case (
        'fix',
        [
          final int time,
          final double lat,
          final double lon,
          final double accuracy,
          final double? height,
          final double? seaHeight,
          final int steady,
        ],
      ):
        onFix(
          Fix(
            DateTime.fromMillisecondsSinceEpoch(time),
            Spot(lat, lon, accuracy: accuracy),
            height: height,
            seaHeight: seaHeight,
            steady: steady,
          ),
        );
      case ('action', final String action):
        onAction(action);
    }
  });

  void stopListening() => _channel.setMethodCallHandler(null);

  /// The notification first, while the app is on the screen. Without it the
  /// phone gives no positions with the screen off.
  Future<TrackProblem?> begin(String text) async =>
      switch (await _ask<String>('begin', text)) {
        null => null,
        'exact' => TrackProblem.exact,
        _ => TrackProblem.refused,
      };

  Future<TrackProblem?> positions(Duration every) async =>
      await _ask<String>('listen', every.inMilliseconds) == null
      ? null
      : TrackProblem.refused;

  /// Whether the phone can feel that somebody starts to move.
  Future<bool> canRest() async => await _ask<bool>('canRest') ?? false;

  /// Positions only this often, until the phone feels a movement. Then it goes
  /// on as before by itself, and says "moved". False if it cannot do that.
  Future<bool> rest(Duration check) async =>
      await _ask<bool>('rest', check.inMilliseconds) ?? false;

  /// The clock that nobody can set, in milliseconds. See [Fix.steady].
  Future<int?> clock() => _ask<int>('clock');

  Future<void> noPositions() => _ask<void>('silent');
  Future<void> end() => _ask<void>('end');

  Future<void> show(String text, {required bool paused}) =>
      _ask<void>('show', {'text': text, 'paused': paused});

  /// The notification that a recording has stopped.
  Future<void> remind({required bool on}) => _ask<void>('remind', on);

  Future<T?> _ask<T>(String what, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(what, arguments);
    } on MissingPluginException {
      return null;
    }
  }
}
