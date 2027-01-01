import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/track.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../page_width.dart';
import '../../widgets.dart';
import '../map_input.dart';
import '../map_settings.dart';
import 'track_phone.dart';
import 'track_picture.dart';
import 'track_screen.dart';
import 'track_text.dart';
import 'tracks.dart';

/// What the user wants after the list: see a track on the map, or record one.
class TracksAnswer {
  const TracksAnswer.show(int this.track);
  const TracksAnswer.record() : track = null;
  final int? track;
}

/// All finished tracks, the newest first.
class TracksScreen extends StatelessWidget {
  const TracksScreen(
    this.tracks, {
    required this.map,
    required this.settings,
    required this.mayRecord,
    super.key,
  });
  final Tracks tracks;
  final MapBuilder map;
  final MapSettings settings;

  /// Not while one is being recorded.
  final bool mayRecord;

  Future<void> _open(BuildContext context, Track track) async {
    final show = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) =>
            TrackScreen(tracks, track.id, map: map, settings: settings),
      ),
    );
    if ((show ?? false) && context.mounted) {
      Navigator.pop(context, TracksAnswer.show(track.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.tracks)),
      body: PageArea(
        child: Column(
          children: [
            Expanded(
              child: ListenableBuilder(
                listenable: tracks,
                builder: (context, _) => tracks.all.isEmpty
                    ? EmptyNote(t.tracksEmpty)
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: tracks.all.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 20, endIndent: 20),
                        itemBuilder: (_, i) => _row(context, t, tracks.all[i]),
                      ),
              ),
            ),
            if (mayRecord && TrackPhone.supported)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        Navigator.pop(context, const TracksAnswer.record()),
                    icon: const Icon(Icons.route_rounded),
                    label: Text(t.recordTrack),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, L10n t, Track track) => InkWell(
    onTap: () => _open(context, track),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        spacing: 16,
        children: [
          TrackPicture(tracks.shape(track.id)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title(t),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  DateFormat.yMMMd(t.localeName).format(track.started),
                  style: TextStyle(color: MeshColors.of(context).muted),
                ),
                Text(trackLine(t, track.time, track.metres)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
