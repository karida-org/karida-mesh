import 'package:material_ui/material_ui.dart';

import '../../../data/track.dart';
import '../map_input.dart';
import '../map_settings.dart';
import 'track_recorder.dart';
import 'track_shape.dart';
import 'tracks.dart';
import 'tracks_screen.dart';

/// What the map has to know about tracks: the one being recorded, and the one
/// the user looks at.
class TrackFlow extends ChangeNotifier {
  TrackFlow(
    this.recorder,
    this.tracks, {
    required this.map,
    required this.settings,
    required this.onShown,
    required this.onNothing,
  }) {
    recorder
      ..addListener(_onRecorder)
      ..ended.addListener(_onEnded);
    tracks.addListener(notifyListeners);
    _onEnded();
  }
  final TrackRecorder recorder;
  final Tracks tracks;
  final MapBuilder map;
  final MapSettings settings;

  /// The map has to move to [chosen].
  final VoidCallback onShown;

  /// A recording ended without any position.
  final VoidCallback onNothing;

  int? _chosen;

  /// The finished track with the open panel.
  Track? get chosen => tracks.find(_chosen);

  /// It was recorded just now.
  bool fresh = false;

  bool get records => recorder.state != TrackState.idle;

  List<TrackShape> get shapes => [
    if (chosen case final t?) tracks.shape(t.id),
    ?recorder.shape,
  ];

  (TrackState, TrackShape?)? _drawn;

  /// A new position does not always change the map.
  void _onRecorder() {
    final now = (recorder.state, recorder.shape);
    if (now == _drawn) return;
    _drawn = now;
    notifyListeners();
  }

  void _onEnded() {
    final end = recorder.ended.value;
    if (end == null) return;
    recorder.ended.value = null;
    if (end.track case final id?) {
      tracks.refresh();
      show(id, fresh: true);
    } else {
      onNothing();
    }
  }

  void show(int id, {bool fresh = false}) {
    _chosen = id;
    this.fresh = fresh;
    onShown();
    notifyListeners();
  }

  void close() {
    if (_chosen == null) return;
    _chosen = null;
    notifyListeners();
  }

  /// The list. Null if the user only looked at it.
  Future<TracksAnswer?> openList(BuildContext context) =>
      Navigator.of(context).push(
        MaterialPageRoute<TracksAnswer>(
          builder: (_) => TracksScreen(
            tracks,
            map: map,
            settings: settings,
            mayRecord: !records,
          ),
        ),
      );

  @override
  void dispose() {
    recorder
      ..removeListener(_onRecorder)
      ..ended.removeListener(_onEnded);
    tracks.dispose();
    super.dispose();
  }
}
