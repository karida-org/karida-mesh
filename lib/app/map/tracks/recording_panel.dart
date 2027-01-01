import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../page_width.dart';
import 'track_actions.dart';
import 'track_figures.dart';
import 'track_recorder.dart';
import 'track_text.dart';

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

  /// Why nothing, or not everything, is recorded.
  String? _note(L10n t) => switch (recorder) {
    TrackRecorder(full: true) => t.trackFull,
    _ when !_runs => null,
    TrackRecorder(signal: TrackSignal.off) => t.trackOff,
    TrackRecorder(signal: TrackSignal.searching) => t.ownSearching,
    _ => null,
  };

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
