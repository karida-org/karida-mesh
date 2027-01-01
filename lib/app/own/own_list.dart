import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/place_requests.dart';
import '../../theme/mesh_theme.dart';
import '../app_controller.dart';
import '../map/map_input.dart';
import 'add_tracker_screen.dart';
import 'own_text.dart';
import 'own_trackers.dart';
import 'tracker_screen.dart';

/// The devices of the user that are reached by radio. The one that was silent
/// for the longest time comes first.
class OwnList extends StatefulWidget {
  const OwnList(this.c, {required this.map, super.key});
  final AppController c;
  final MapBuilder map;

  @override
  State<OwnList> createState() => _OwnListState();
}

class _OwnListState extends State<OwnList> {
  AppController get c => widget.c;
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // The ages grow also when nothing arrives.
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  List<Tracker> get _all {
    DateTime heard(Tracker d) =>
        peerOf(c, d).lastHeard ?? DateTime.fromMillisecondsSinceEpoch(0);
    // The one that is connected now has its own card.
    return c.trackers.all.where((d) => d.num != c.current?.num).toList()
      ..sort((a, b) => heard(a).compareTo(heard(b)));
  }

  void _open(Widget page) => unawaited(
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([c.trackers, c.requests]),
    builder: (context, _) {
      final t = L10n.of(context);
      final m = MeshColors.of(context);
      final all = _all;
      final placed = [
        for (final d in all)
          if (peerOf(c, d).place != null) d.num,
      ];
      return Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Semantics(
                  container: true,
                  header: true,
                  child: Text(
                    t.ownByRadio,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Text(t.ownByRadioNote),
                ),
              for (final d in all) _row(t, m, d),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (placed.length > 1)
                      FilledButton.icon(
                        onPressed: () => c.showOnMap.value = placed,
                        icon: const Icon(Icons.map_outlined),
                        label: Text(t.ownAllOnMap),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => _open(AddTrackerScreen(c)),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(t.ownAdd),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _row(L10n t, MeshColors m, Tracker d) {
    final p = peerOf(c, d);
    final asks = switch (c.requests.of(d.num)) {
      PlaceAsk(over: false) => true,
      _ => false,
    };
    return MergeSemantics(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        leading: TrackerIcon(d.kind),
        title: Text(
          d.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        // Not at the end of the row: with large letters there is no room.
        subtitle: Text(
          asks ? t.whereRunning : heardAndBattery(t, p),
          style: TextStyle(
            color: (isSilent(p) || isLow(p)) && !asks ? m.warning : m.muted,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _open(TrackerScreen(c, d.num, map: widget.map)),
      ),
    );
  }
}
