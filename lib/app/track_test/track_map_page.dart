import 'package:material_ui/material_ui.dart';

import '../map/geo.dart';
import '../map/map_input.dart';
import '../map/map_kind.dart';
import '../map/phone_map.dart';
import 'sample_line.dart';
import 'track_line.dart';
import 'track_recorder.dart';

/// TEST: a line on the real map, flat and in 3D.
class TrackMapPage extends StatefulWidget {
  const TrackMapPage(this.title, this.line, {this.live, super.key});
  final String title;
  final TrackLine line;

  /// Follow this recording.
  final TrackRecorder? live;

  @override
  State<TrackMapPage> createState() => _TrackMapPageState();
}

class _TrackMapPageState extends State<TrackMapPage> {
  final _mover = MapMover();
  bool _threeD = false;
  bool _empty = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        if (widget.live == null)
          IconButton(
            tooltip: 'One more point',
            onPressed: () => setState(() => addStep(widget.line)),
            icon: const Icon(Icons.add_rounded),
          ),
        TextButton(
          onPressed: () => setState(() => _threeD = !_threeD),
          child: Text(_threeD ? '2D' : '3D'),
        ),
      ],
    ),
    body: LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: widget.live ?? ValueNotifier(0),
        builder: (context, _) {
          final parts = widget.line.parts;
          return PhoneMap(
            MapInput(
              kind: MapKind.karida,
              names: true,
              threeD: _threeD,
              language: 'en',
              empty: _empty,
              start: parts.isEmpty
                  ? MapCamera.japan
                  : around(
                      parts.expand((p) => p).toList(),
                      box.maxWidth - 60,
                      box.maxHeight - 60,
                    ),
              marks: const [],
              selected: null,
              area: null,
              lines: parts,
              gaps: widget.line.gaps,
              shown: true,
              showOwn: false,
              mover: _mover,
              onMark: (_) {},
              onGround: () {},
              onOwn: (_) {},
              onMoved: (_) {},
              onFailed: () => setState(() => _empty = true),
              onAgain: () => setState(() => _empty = false),
            ),
          );
        },
      ),
    ),
  );
}
