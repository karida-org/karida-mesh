import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../data/track.dart';
import '../../../l10n/app_localizations.dart';
import '../../page_width.dart';
import '../geo.dart';
import '../gpx/gpx.dart';
import '../gpx/share_gpx.dart';
import '../map_buttons.dart';
import '../map_input.dart';
import '../map_settings.dart';
import 'track_dialogs.dart';
import 'track_figures.dart';
import 'track_shape.dart';
import 'track_text.dart';
import 'tracks.dart';

/// One finished track. Closes with true when the user wants it on the large
/// map.
class TrackScreen extends StatefulWidget {
  const TrackScreen(
    this.tracks,
    this.id, {
    required this.map,
    required this.settings,
    super.key,
  });
  final Tracks tracks;
  final int id;
  final MapBuilder map;
  final MapSettings settings;

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  final _mover = MapMover();
  bool _failed = false;

  /// Stays while the page of a deleted track goes away.
  late Track _track = widget.tracks.find(widget.id)!;
  late TrackShape _shape;
  bool _deleting = false;

  Future<void> _delete() async {
    _deleting = true;
    final gone = await deleteTrack(context, widget.tracks, _track);
    if (!mounted) return;
    if (gone) return Navigator.pop(context);
    // It may have been deleted on another phone meanwhile.
    setState(() => _deleting = false);
  }

  Future<void> _share(BuildContext button) async {
    final t = L10n.of(context);
    await shareGpx(
      button,
      title: t.shareTrackAsk,
      note: [if (_track.loading) t.trackPart, t.shareTrackNote].join('\n\n'),
      name: _track.title(t),
      content: () =>
          gpxOfTrack(_track.title(t), widget.tracks.points(_track.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(
      listenable: widget.tracks,
      builder: (context, _) {
        final now = widget.tracks.find(widget.id);
        // Deleted on another phone.
        if (now == null && !_deleting) {
          return Scaffold(
            appBar: AppBar(title: Text(_track.title(t))),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(t.trackGone),
            ),
          );
        }
        if (now != null) {
          _track = now;
          // More points may have come.
          _shape = widget.tracks.shape(widget.id);
        }
        // From another phone, and its points are still on their way.
        final empty = _shape.all.isEmpty;
        return Scaffold(
          appBar: AppBar(
            title: Text(_track.title(t)),
            actions: [
              IconButton(
                onPressed: () => askTrackName(context, widget.tracks, _track),
                tooltip: t.renameTrack,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: _delete,
                tooltip: t.deleteArea,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => ListView(
                children: [
                  SizedBox(
                    height: max(160, box.maxHeight * 0.45),
                    child: LayoutBuilder(
                      builder: (_, box) => empty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  t.trackNotHere,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : _map(t, box.biggest),
                    ),
                  ),
                  PageWidth(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          Text(trackSpan(t, _track)),
                          TrackFigures(_track.time, _track.metres),
                          if (_track.loading && !empty) Text(t.trackPart),
                          OutlinedButton.icon(
                            onPressed: empty
                                ? null
                                : () => Navigator.pop(context, true),
                            icon: const Icon(Icons.map_outlined),
                            label: Text(t.showOnMap),
                          ),
                          Builder(
                            builder: (button) => OutlinedButton.icon(
                              onPressed: empty ? null : () => _share(button),
                              icon: const Icon(Icons.share_outlined),
                              label: Text(t.shareGpx),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Only to look at. The page scrolls when somebody pulls here.
  Widget _map(L10n t, Size size) {
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: widget.map(
                MapInput(
                  kind: widget.settings.kind,
                  names: widget.settings.names,
                  threeD: false,
                  language: language,
                  empty: _failed,
                  start: around(
                    _shape.all,
                    max(80, size.width - 60),
                    max(80, size.height - 60),
                  ),
                  marks: const [],
                  tracks: [_shape],
                  selected: null,
                  area: null,
                  shown: true,
                  showOwn: false,
                  mover: _mover,
                  onMark: (_) {},
                  onGround: () {},
                  onOwn: (_) {},
                  onMoved: (_) {},
                  onFailed: () => setState(() => _failed = true),
                  onAgain: () => setState(() => _failed = false),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: MapCredit(widget.settings.kind, language, threeD: false),
        ),
      ],
    );
  }
}
