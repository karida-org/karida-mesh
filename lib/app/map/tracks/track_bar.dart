import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import 'track_recorder.dart';
import 'track_text.dart';

/// On every tab while there is a recording.
class TrackBar extends StatelessWidget {
  const TrackBar(this.recorder, {required this.onTap, super.key});
  final TrackRecorder recorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // It takes room from every page.
    maxScaleFactor: 1.3,
    child: ListenableBuilder(listenable: recorder, builder: _bar),
  );

  Widget _bar(BuildContext context, Widget? _) {
    if (recorder.state == TrackState.idle) return const SizedBox.shrink();
    final t = L10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final runs = recorder.state == TrackState.recording;
    // Green only as long as positions really arrive.
    final trouble = trackTrouble(t, recorder);
    final well = runs && trouble == null;
    // Neither good nor a reason to worry.
    final unseen = well && recorder.signal == TrackSignal.unseen;
    final color = unseen
        ? MeshColors.of(context).muted
        : well
        ? scheme.primary
        : MeshColors.of(context).warning;
    return Material(
      color: well && !unseen
          ? scheme.secondaryContainer
          : color.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            spacing: 8,
            children: [
              Icon(
                runs ? Icons.circle : Icons.pause_rounded,
                size: runs ? 12 : 18,
                color: color,
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    switch (recorder.state) {
                      TrackState.recording =>
                        trouble ??
                            switch (recorder.signal) {
                              TrackSignal.resting => t.trackResting,
                              TrackSignal.unseen => t.trackSearching,
                              _ => t.trackRunning,
                            },
                      TrackState.paused => t.trackPaused,
                      _ => t.trackStopped,
                    },
                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              Text(
                trackClock(recorder.time),
                semanticsLabel: trackTime(t, recorder.time),
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
