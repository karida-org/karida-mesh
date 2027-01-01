import 'package:material_ui/material_ui.dart';

import '../../../data/sync/sync_notes.dart';
import '../../../data/track.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/backup_scope.dart';
import '../gpx/share_gpx.dart';
import 'track_text.dart';
import 'tracks.dart';

const trackNameLength = 40;

void renameTrack(BuildContext context, Tracks tracks, Track track, String to) {
  if (tracks.rename(track.id, to.trim())) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(L10n.of(context).renameFailed)));
}

/// Asks for another name.
Future<void> askTrackName(
  BuildContext context,
  Tracks tracks,
  Track track,
) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _NameDialog(track),
  );
  if (name != null && context.mounted) {
    renameTrack(context, tracks, track, name);
  }
}

/// Asks first. True if the track is gone.
Future<bool> deleteTrack(
  BuildContext context,
  Tracks tracks,
  Track track,
) async {
  final t = L10n.of(context);
  final note = BackupScope.deleteNote(context, SyncNotes.track, track.id);
  final yes = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.deleteAreaAsk(track.title(t))),
      content: Text([?note, t.deleteWaypointNote].join('\n\n')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.deleteArea),
        ),
      ],
    ),
  );
  if (!(yes ?? false)) return false;
  if (tracks.delete(track.id)) {
    clearSharedFiles();
    return true;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.deleteTrackFailed)));
  }
  return false;
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.track);
  final Track track;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.track.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(t.renameTrack),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: trackNameLength,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: t.waypointName,
          hintText: widget.track.dayName(t),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          counterText: '',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        TextButton(onPressed: _save, child: Text(t.saveWaypoint)),
      ],
    );
  }
}
