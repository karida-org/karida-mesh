import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../page_width.dart';
import 'track_actions.dart';
import 'track_figures.dart';
import 'track_recorder.dart';
import 'track_text.dart';

/// Why nothing, or not everything, is recorded. In full, for a panel.
String? _problem(L10n t, TrackRecorder recorder) => switch (recorder) {
  TrackRecorder(full: true) => t.trackFull,
  _ when recorder.state != TrackState.recording => null,
  TrackRecorder(signal: TrackSignal.off) => t.trackOff,
  TrackRecorder(signal: TrackSignal.searching) => t.ownSearching,
  _ => null,
};

/// Below the map while there is a recording: how far, how long, and the
/// buttons. [low]: one line, when there is little height.
class RecordingPanel extends StatelessWidget {
  const RecordingPanel(this.recorder, {required this.low, super.key});
  final TrackRecorder recorder;
  final bool low;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).cardTheme.color,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    clipBehavior: Clip.antiAlias,
    child: ListenableBuilder(
      listenable: recorder,
      builder: (context, _) => low
          ? PageWidth(heightFactor: 1, child: _line(context))
          : _panel(context),
    ),
  );

  bool get _runs => recorder.state == TrackState.recording;

  String? _note(L10n t) => _problem(t, recorder);

  void _pauseOrGoOn(BuildContext context) =>
      _runs ? recorder.pause() : resumeTrack(context, recorder);

  Widget _line(BuildContext context) {
    final t = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 12, 2),
      child: Row(
        children: [
          Expanded(
            // Very large letters would leave nothing of the map.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Text(
                _note(t) ?? trackNote(t, recorder),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            onPressed: () => _pauseOrGoOn(context),
            tooltip: _runs ? t.trackPause : t.trackContinue,
            icon: Icon(_runs ? Icons.pause_rounded : Icons.play_arrow_rounded),
          ),
          IconButton(
            onPressed: () => finishTrack(context, recorder),
            tooltip: t.trackFinish,
            icon: const Icon(Icons.stop_rounded),
          ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final t = L10n.of(context);
    final note = _note(t);
    final calm = switch (recorder.signal) {
      _ when !_runs => null,
      TrackSignal.resting => t.trackRestingNote,
      TrackSignal.unseen => t.trackUnseenNote,
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: PageWidth(
        heightFactor: 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            TrackFigures(recorder.time, recorder.metres),
            if (note != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  note,
                  style: TextStyle(color: MeshColors.of(context).warning),
                ),
              ),
            // Calm: nothing is wrong.
            if (note == null && calm != null)
              Text(calm, style: TextStyle(color: MeshColors.of(context).muted)),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _runs
                      ? OutlinedButton.icon(
                          onPressed: () => _pauseOrGoOn(context),
                          icon: const Icon(Icons.pause_rounded),
                          label: Text(t.trackPause),
                        )
                      : FilledButton.icon(
                          onPressed: () => _pauseOrGoOn(context),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(t.trackContinue),
                        ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => finishTrack(context, recorder),
                    icon: const Icon(Icons.stop_rounded),
                    label: Text(t.trackFinish),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// On the map of a phone held sideways: distance, time and the buttons.
class RecordingLine extends StatelessWidget {
  const RecordingLine(this.recorder, {super.key});
  final TrackRecorder recorder;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Very large letters would leave nothing of the map.
    maxScaleFactor: 1.3,
    child: ListenableBuilder(
      listenable: recorder,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) => _line(
          context,
          words: box.maxWidth >= MediaQuery.textScalerOf(context).scale(340),
          // Next to a panel on a small phone.
          narrow: box.maxWidth < MediaQuery.textScalerOf(context).scale(240),
        ),
      ),
    ),
  );

  Widget _line(
    BuildContext context, {
    required bool words,
    required bool narrow,
  }) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final runs = recorder.state == TrackState.recording;
    final trouble = trackTrouble(t, recorder);
    final state =
        trouble ??
        switch (recorder.signal) {
          _ when !runs => t.trackPaused,
          TrackSignal.resting => t.trackResting,
          TrackSignal.unseen => t.trackSearching,
          _ => null,
        };
    final bad = trouble != null || !runs;
    void change() => runs ? recorder.pause() : resumeTrack(context, recorder);
    void finish() => finishTrack(context, recorder);
    final (word, icon) = runs
        ? (t.trackPause, Icons.pause_rounded)
        : (t.trackContinue, Icons.play_arrow_rounded);
    final small = OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          trackLine(t, recorder.time, recorder.metres),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w700, color: m.heading),
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            state ?? t.trackRunning,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.2,
              color: bad
                  ? m.warning
                  : state == null
                  ? scheme.primary
                  : m.muted,
            ),
          ),
        ),
      ],
    );
    final buttons = [
      if (words) ...[
        OutlinedButton.icon(
          onPressed: change,
          style: small,
          icon: Icon(icon),
          label: Text(word),
        ),
        FilledButton.icon(
          onPressed: finish,
          style: small,
          icon: const Icon(Icons.stop_rounded),
          label: Text(t.trackFinish),
        ),
      ] else ...[
        IconButton(onPressed: change, tooltip: word, icon: Icon(icon)),
        IconButton(
          onPressed: finish,
          tooltip: t.trackFinish,
          icon: const Icon(Icons.stop_rounded),
        ),
      ],
    ];
    return Material(
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: m.line),
      ),
      child: Padding(
        padding: narrow
            ? const EdgeInsets.fromLTRB(16, 8, 8, 0)
            : const EdgeInsets.fromLTRB(18, 4, 4, 4),
        child: narrow
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text,
                  Row(mainAxisSize: MainAxisSize.min, children: buttons),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Flexible(child: text),
                  ...buttons,
                ],
              ),
      ),
    );
  }
}
