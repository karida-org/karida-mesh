import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../data/track.dart';
import '../../../l10n/app_localizations.dart';
import 'track_pace.dart';
import 'track_recorder.dart';

/// The texts in the language of the phone. For notifications, when there may
/// be no screen.
L10n get phoneTexts => lookupL10n(
  basicLocaleListResolution(
    WidgetsBinding.instance.platformDispatcher.locales,
    L10n.supportedLocales,
  ),
);

/// "4.5 km". Short ways in metres, never more exact than it can be.
String trackLength(double metres) {
  final m = (metres / 10).round() * 10;
  return m < 1000 ? '$m m' : '${(metres / 1000).toStringAsFixed(1)} km';
}

/// "2 h 14 min"
String trackTime(L10n t, Duration d) => d.inHours == 0
    ? t.trackMinutes(d.inMinutes)
    : t.trackHours(d.inHours, d.inMinutes % 60);

/// "15 s", "2 min"
String paceTime(L10n t, Duration d) => switch (d.inSeconds) {
  final s when s > 0 && s % 3600 == 0 => t.paceHours(d.inHours),
  final s when s % 60 == 0 || s > 3600 => trackTime(t, d),
  final s => t.trackSeconds(s),
};

/// "Every 15 s, points at least 20 m apart"
String paceValues(L10n t, TrackPace p) =>
    t.paceValues(paceTime(t, p.every), p.metres.round());

/// "2:14", where there is little room.
String trackClock(Duration d) =>
    '${d.inHours}:${'${d.inMinutes % 60}'.padLeft(2, '0')}';

/// "4.5 km, 2 h 14 min"
String trackLine(L10n t, Duration time, double metres) =>
    t.trackLine(trackLength(metres), trackTime(t, time));

/// In a few words why nothing, or not everything, is recorded. Null if all is
/// well.
String? trackTrouble(L10n t, TrackRecorder r) => switch (r) {
  TrackRecorder(full: true) => t.trackFull,
  _ when r.state != TrackState.recording => null,
  TrackRecorder(signal: TrackSignal.off) => t.trackOffShort,
  TrackRecorder(signal: TrackSignal.searching) => t.trackSearching,
  _ => null,
};

/// What the notification says.
String trackNote(L10n t, TrackRecorder r) {
  final line = trackLine(t, r.time, r.metres);
  return trackTrouble(t, r) ??
      switch (r.signal) {
        TrackSignal.resting => t.trackRestingLine(line),
        TrackSignal.unseen => t.trackUnseenLine(line),
        _ => line,
      };
}

/// A time of today, or with its day.
String trackMoment(L10n t, DateTime time, DateTime now) {
  final today = DateUtils.isSameDay(time, now);
  final clock = DateFormat.Hm(t.localeName).format(time);
  return today ? clock : '${DateFormat.MMMd(t.localeName).format(time)} $clock';
}

extension TrackWords on Track {
  /// What it is called without a name.
  String dayName(L10n t) =>
      t.trackOf(DateFormat.MMMMd(t.localeName).format(started));

  String title(L10n t) => name.isEmpty ? dayName(t) : name;
}

/// "Saturday, December 26, 2026, 8:40 to 12:32"
String trackSpan(L10n t, Track track) => t.trackFromTo(
  DateFormat.yMMMMEEEEd(t.localeName).format(track.started),
  DateFormat.Hm(t.localeName).format(track.started),
  trackMoment(t, track.ended!, track.started),
);
