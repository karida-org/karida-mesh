import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../phone.dart';
import 'sample_line.dart';
import 'track_log.dart';
import 'track_map_page.dart';
import 'track_recorder.dart';
import 'track_report.dart';

/// TEST: start, stop and look at the numbers. Not for the real app, and so
/// only in English.
class TrackPage extends StatelessWidget {
  const TrackPage(this.r, {super.key});
  final TrackRecorder r;

  Future<void> _start(BuildContext context, int every) async {
    final say = ScaffoldMessenger.of(context);
    final location = await Phone.location(ask: true);
    if (location != 'granted') {
      say.showSnackBar(SnackBar(content: Text('Location is $location')));
      return;
    }
    await r.start(every);
    if (r.problem case final p?) say.showSnackBar(SnackBar(content: Text(p)));
  }

  Future<void> _share() async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/track-test.db');
    if (file.existsSync()) file.deleteSync();
    r.log.copyTo(file.path);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  Future<void> _deleteAll(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all runs?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || r.state != TrackState.idle) return;
    r.log.deleteAll();
    r.changed();
  }

  void _map(BuildContext context, String title, Run? run) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => TrackMapPage(
        title,
        run == null
            ? sampleLine(5000)
            : run.id == r.run?.id
            ? r.line
            : r.log.line(run.id),
        live: run != null && run.id == r.run?.id ? r : null,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Track test')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: r,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ..._now(context),
            const Divider(height: 32),
            for (final run in r.log.runs()) _Run(r, run, onMap: _map),
            OutlinedButton(
              onPressed: () => _map(context, '5,000 points', null),
              child: const Text('Show a line of 5,000 points'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _share,
              child: const Text('Share the data (contains exact places)'),
            ),
            if (r.state == TrackState.idle)
              TextButton(
                onPressed: () => _deleteAll(context),
                child: const Text('Delete all runs'),
              ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _now(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;
    return switch (r.state) {
      TrackState.idle => [
        Text('Not recording', style: style),
        const Text(
          'For the battery: unplug the phone, start, and switch the screen off.',
        ),
        const SizedBox(height: 12),
        for (final (every, text) in const [
          (5, 'Record every 5 seconds'),
          (15, 'Record every 15 seconds'),
          (0, 'Only measure the battery'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton(
              onPressed: () => _start(context, every),
              child: Text(text),
            ),
          ),
      ],
      final s => [
        Text(switch (s) {
          TrackState.recording => 'Recording',
          TrackState.paused => 'Paused',
          _ => 'The recording was interrupted',
        }, style: style),
        if (r.problem case final p?) Text('Problem: $p'),
        if (r.last case final f?)
          Text(
            'Last position ${_clock(f.time)}, within '
            '${f.at.accuracy.round()} m, ${r.lastUse!.name}',
          ),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: s == TrackState.recording ? r.pause : r.resume,
                child: Text(s == TrackState.recording ? 'Pause' : 'Continue'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: r.finish,
                child: Text(
                  s == TrackState.interrupted ? 'Finish here' : 'Finish',
                ),
              ),
            ),
          ],
        ),
      ],
    };
  }
}

String _clock(DateTime t) =>
    [t.hour, t.minute, t.second].map((n) => '$n'.padLeft(2, '0')).join(':');

class _Run extends StatelessWidget {
  const _Run(this.r, this.run, {required this.onMap});
  final TrackRecorder r;
  final Run run;
  final void Function(BuildContext context, String title, Run? run) onMap;

  @override
  Widget build(BuildContext context) {
    final d = run.started;
    final title =
        '${d.day}.${d.month}. ${_clock(d)}, '
        '${run.every == 0 ? 'only battery' : 'every ${run.every} s'}';
    return ExpansionTile(
      key: ValueKey(run.id),
      initiallyExpanded: run.id == r.run?.id,
      tilePadding: EdgeInsets.zero,
      title: Text(title),
      children: [
        for (final (what, value) in TrackReport(
          r.log,
          run,
          DateTime.now(),
          running: run.id == r.run?.id && r.state != TrackState.interrupted,
        ).rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: Text(what)),
                Expanded(child: Text(value, textAlign: TextAlign.end)),
              ],
            ),
          ),
        if (run.every > 0)
          TextButton(
            onPressed: () => onMap(context, title, run),
            child: const Text('Show on the map'),
          ),
      ],
    );
  }
}
