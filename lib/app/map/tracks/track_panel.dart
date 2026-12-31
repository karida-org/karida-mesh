import 'package:material_ui/material_ui.dart';

import '../../../data/track.dart';
import '../../../l10n/app_localizations.dart';
import '../map_panel.dart';
import 'track_dialogs.dart';
import 'track_figures.dart';
import 'track_text.dart';
import 'tracks.dart';

/// A finished track that the map shows.
class TrackPanel extends StatelessWidget {
  const TrackPanel(this.track, {required this.onClose, super.key});
  final Track track;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return MapPanel(
      title: track.title(t),
      lines: [Text(trackSpan(t, track))],
      onClose: onClose,
      children: [TrackFigures(track.time, track.metres)],
    );
  }
}

/// Right after a recording. The track is saved already, and so is every
/// letter of its name.
class SavedPanel extends StatefulWidget {
  const SavedPanel(this.track, this.tracks, {required this.onClose, super.key});
  final Track track;
  final Tracks tracks;
  final VoidCallback onClose;

  @override
  State<SavedPanel> createState() => _SavedPanelState();
}

class _SavedPanelState extends State<SavedPanel> {
  late final _name = TextEditingController(text: widget.track.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final track = widget.track;
    return MapPanel(
      title: t.trackSaved,
      lines: const [],
      onClose: widget.onClose,
      children: [
        TrackFigures(track.time, track.metres),
        TextField(
          controller: _name,
          maxLength: trackNameLength,
          onChanged: (_) =>
              renameTrack(context, widget.tracks, track, _name.text),
          decoration: InputDecoration(
            labelText: t.waypointName,
            hintText: track.dayName(t),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            counterText: '',
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => deleteTrack(context, widget.tracks, track),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(t.deleteArea),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: widget.onClose,
                child: Text(t.trackDone),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
