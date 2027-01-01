import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import '../app_controller.dart';
import '../map/geo.dart';
import '../map/map_buttons.dart';
import '../map/map_input.dart';
import '../map/map_settings.dart';
import '../map/map_text.dart';
import '../page_width.dart';
import '../phone.dart';
import 'own_text.dart';
import 'own_trackers.dart';
import 'tracker_form.dart';
import 'where_sheet.dart';

/// One device of the user: where it is, and the question for its position.
class TrackerScreen extends StatefulWidget {
  const TrackerScreen(this.c, this.num, {required this.map, super.key});
  final AppController c;
  final int num;
  final MapBuilder map;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  AppController get c => widget.c;
  final _mover = MapMover();
  late final _settings = MapSettings(c.folder);
  final _own = ValueNotifier<Spot?>(null);
  late final Timer _clock;
  bool _failed = false;
  bool _mayOwn = false;

  /// The sheet is open. The map behind it stays, and keeps the own place.
  bool _sheet = false;

  /// Stays while the page of a removed device goes away.
  late Tracker _d = c.trackers.of(widget.num)!;
  Spot? _centre;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
    unawaited(_checkOwn());
  }

  /// Only if the user wanted that on the map before. Nothing here asks.
  Future<void> _checkOwn() async {
    if (!_settings.own) return;
    final may = await Phone.location(ask: false) != 'denied';
    if (mounted) setState(() => _mayOwn = may);
  }

  @override
  void dispose() {
    _clock.cancel();
    _own.dispose();
    _settings.dispose();
    super.dispose();
  }

  Future<void> _showWhere() async {
    _sheet = true;
    await showWhere(context, c, _d, own: _own);
    _sheet = false;
    if (mounted) setState(() {});
  }

  void _ask() {
    c.requests.ask(_d.num);
    unawaited(_showWhere());
  }

  void _edit() => unawaited(
    Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => TrackerForm(c, _d))),
  );

  Future<void> _remove() async {
    final t = L10n.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        scrollable: true,
        title: Text(t.ownRemoveQuestion(_d.name)),
        content: Text(t.ownRemoveNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(x, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(x, true),
            child: Text(t.ownRemoveYes),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      c.removeTracker(_d.num);
    } on FileSystemException {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.ownSaveFailed)));
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final shown = _sheet || (ModalRoute.of(context)?.isCurrent ?? true);
    return ListenableBuilder(
      listenable: Listenable.merge([c, c.requests, _own]),
      builder: (context, _) {
        _d = c.trackers.of(widget.num) ?? _d;
        final p = peerOf(c, _d);
        return Scaffold(
          appBar: AppBar(
            title: Text(_d.name),
            actions: [
              PopupMenuButton<VoidCallback>(
                onSelected: (work) => work(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: _edit, child: Text(t.ownEdit)),
                  PopupMenuItem(value: _remove, child: Text(t.ownRemove)),
                ],
              ),
            ],
          ),
          body: PageArea(
            child: LayoutBuilder(
              builder: (context, box) => ListView(
                children: [
                  if (p.place != null)
                    SizedBox(
                      height: max(160, box.maxHeight * 0.4),
                      child: _map(t, p, shown),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: _facts(t, p),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _facts(L10n t, Peer p) {
    final m = MeshColors.of(context);
    final place = p.place;
    final own = _own.value;
    final away = place == null || own == null ? null : awayText(t, own, place);
    final ask = c.requests.of(_d.num);
    final runs = ask != null && !ask.over;
    const big = TextStyle(fontSize: 19, fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            if (away != null) Text(away, style: big),
            Text(
              place == null ? t.ownNoPlace : sentText(t, place),
              style: away == null ? big : null,
            ),
            Text(
              heardAndBattery(t, p),
              style: TextStyle(
                color: isSilent(p) || isLow(p) ? m.warning : m.muted,
              ),
            ),
            if (place?.radius != null) Text(t.roughPlace(_d.name)),
          ],
        ),
        if (runs) ...[
          const LinearProgressIndicator(),
          FilledButton(
            onPressed: () => unawaited(_showWhere()),
            child: Text(t.whereRunning),
          ),
        ] else
          FilledButton.icon(
            onPressed: c.canSend ? _ask : null,
            icon: const Icon(Icons.my_location_rounded),
            label: Text(t.where),
          ),
        if (!c.canSend && !runs)
          Text(t.whereConnect, style: TextStyle(color: m.muted)),
        if (place != null)
          OutlinedButton.icon(
            onPressed: () => c.showOnMap.value = [_d.num],
            icon: const Icon(Icons.map_outlined),
            label: Text(t.showOnMap),
          ),
      ],
    );
  }

  /// Only to look at. The page scrolls when somebody pulls here.
  Widget _map(L10n t, Peer p, bool shown) {
    final place = p.place!;
    final radius = place.radius;
    final at = Spot(place.lat, place.lon);
    final language = t.localeName == 'ja' ? 'ja' : 'en';
    final camera = MapCamera(at, radius == null ? 14 : 11.5);
    if (_centre case final before? when distance(before, at) > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _mover.go(camera));
    }
    _centre = at;
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: widget.map(
                MapInput(
                  kind: _settings.kind,
                  names: _settings.names,
                  threeD: false,
                  language: language,
                  empty: _failed,
                  start: camera,
                  marks: [
                    Mark(
                      p.num,
                      at,
                      letter: _d.name.characters.first.toUpperCase(),
                      name: _d.name,
                      age: switch (place.time) {
                        null => null,
                        final time => shortAge(t, time),
                      },
                      old: false,
                    ),
                  ],
                  selected: null,
                  area: radius == null ? null : circle(at, radius),
                  shown: shown,
                  showOwn: _mayOwn && shown,
                  mover: _mover,
                  onMark: (_) {},
                  onGround: () {},
                  onOwn: (spot) => _own.value = spot,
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
          child: MapCredit(_settings.kind, language, threeD: false),
        ),
      ],
    );
  }
}
