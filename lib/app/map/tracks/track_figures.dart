import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import 'track_text.dart';

/// Time and distance in large letters, side by side if there is room.
class TrackFigures extends StatelessWidget {
  const TrackFigures(this.time, this.metres, {super.key});
  final Duration time;
  final double metres;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Wrap(
      spacing: 40,
      runSpacing: 8,
      children: [
        _figure(context, t.trackTimeWord, trackClock(time), trackTime(t, time)),
        _figure(context, t.trackDistance, trackLength(metres), null),
      ],
    );
  }

  Widget _figure(
    BuildContext context,
    String word,
    String value,
    String? spoken,
  ) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(word, style: TextStyle(color: MeshColors.of(context).muted)),
        Text(
          value,
          semanticsLabel: spoken,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}
