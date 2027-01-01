import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../data/team_waypoint.dart';
import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../app_controller.dart';
import '../../page_width.dart';
import '../../safety/chat_rules.dart';
import '../../team_text.dart';
import '../geo.dart';
import '../map_input.dart';
import '../map_settings.dart';
import 'place_screen.dart';
import 'send_waypoint.dart';
import 'waypoint_kinds.dart';
import 'waypoints.dart';

/// Name, icon and note of a waypoint. Closes with it when it is stored.
class WaypointForm extends StatefulWidget {
  const WaypointForm(
    this.c,
    this.waypoints, {
    required this.map,
    required this.settings,
    required this.at,
    this.old,
    this.name = '',
    super.key,
  });
  final AppController c;
  final Waypoints waypoints;
  final MapBuilder map;
  final MapSettings settings;
  final Spot at;

  /// The one to change. Null: a new one.
  final Waypoint? old;

  /// What a new one is called at first.
  final String name;

  @override
  State<WaypointForm> createState() => _WaypointFormState();
}

class _WaypointFormState extends State<WaypointForm> {
  static const _zoom = 15.0;
  static const _longest = 40;

  final _mover = MapMover();
  late final _firstName =
      widget.old?.name ?? widget.name.characters.take(_longest).string;
  late final _name = TextEditingController(text: _firstName);
  late final _note = TextEditingController(text: widget.old?.note);
  late WaypointKind _kind = widget.old?.kind ?? WaypointKind.place;
  late Spot _at = widget.at;
  bool _failed = false;

  /// The team has the waypoint that is being changed.
  TeamWaypoint? _sent;
  late bool _team;
  late ShowUntil _until;

  /// The team when the page was opened. Never send to another one.
  late final String? _talk;

  bool get _maySend =>
      widget.c.waypointProblem == null &&
      widget.c.teamTalk == _talk &&
      (_sent == null || widget.c.mayEnd(_sent!));

  @override
  void dispose() {
    widget.c.removeListener(_redraw);
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.old case final old?) _sent = widget.c.sentToTeam(old);
    _team = _sent != null;
    _until = ShowUntil.of(_sent);
    _talk = widget.c.teamTalk;
    _name.addListener(_redraw);
    _note.addListener(_redraw);
    // The connection may come and go.
    widget.c.addListener(_redraw);
  }

  void _redraw() => setState(() {});

  /// There is something the user would lose.
  bool get _changed =>
      _name.text != _firstName ||
      _note.text != (widget.old?.note ?? '') ||
      _kind != (widget.old?.kind ?? WaypointKind.place) ||
      // Choosing the same place again is not a change.
      distance(_at, widget.at) > 0.5;

  Future<void> _askToLeave() async {
    final t = L10n.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        title: Text(t.leaveUnsaved),
        actions: [
          TextButton(onPressed: () => Navigator.pop(x), child: Text(t.goOn)),
          TextButton(
            onPressed: () => Navigator.pop(x, true),
            child: Text(t.leaveIt),
          ),
        ],
      ),
    );
    if ((yes ?? false) && mounted) Navigator.pop(context);
  }

  Future<void> _changePlace() async {
    FocusScope.of(context).unfocus();
    final at = await Navigator.of(context).push(
      MaterialPageRoute<Spot>(
        builder: (_) => PlaceScreen(
          map: widget.map,
          settings: widget.settings,
          from: MapCamera(_at, _zoom),
          kind: _kind,
          pins: [
            for (final w in widget.waypoints.all)
              if (w.id != widget.old?.id) Pin.of(w),
          ],
        ),
      ),
    );
    if (at == null || !mounted) return;
    setState(() => _at = at);
    _mover.go(MapCamera(at, _zoom));
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final send = _team && _maySend;
    if (send && !await askForRules(context, widget.c)) {
      _saving = false;
      return;
    }
    if (!mounted) return;
    _saving = false;
    final t = L10n.of(context);
    final saved = widget.waypoints.save(
      Waypoint(
        id: widget.old?.id ?? 0,
        lat: _at.lat,
        lon: _at.lon,
        name: _name.text.trim(),
        kind: _kind,
        note: _note.text.trim(),
        made: widget.old?.made ?? DateTime.now(),
        arrived: widget.old?.arrived ?? 0,
      ),
    );
    if (saved != null) {
      if (send) {
        // The team may have changed while the rules were open.
        final now = _maySend ? saved : null;
        unawaited(sendNow(context, widget.c, now, _until));
      }
      return Navigator.pop(context, saved);
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.waypointFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    const label = TextStyle(fontWeight: FontWeight.w500);
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.old == null ? t.newWaypoint : t.editWaypoint),
        ),
        body: PageArea(
          child: LayoutBuilder(
            builder: (context, box) {
              // The keyboard on a phone on its side leaves very little.
              final low = box.maxHeight < 300;
              final save = FilledButton(
                onPressed: _save,
                child: Text(_team && _maySend ? t.saveAndSend : t.saveWaypoint),
              );
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          _preview(t),
                          OutlinedButton(
                            onPressed: _changePlace,
                            child: Text(t.changePlace),
                          ),
                          TextField(
                            controller: _name,
                            maxLength: _longest,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: t.waypointName,
                              hintText: _kind.word(t),
                              // What it is called without a name.
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              counterText: '',
                            ),
                          ),
                          Text(t.waypointKind, style: label),
                          KindChoice(
                            _kind,
                            onChosen: (k) => setState(() => _kind = k),
                          ),
                          TextField(
                            controller: _note,
                            maxLength: 200,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration(
                              labelText: t.waypointNote,
                              counterText: '',
                            ),
                          ),
                          ..._who(t, label),
                          if (low) save,
                        ],
                      ),
                    ),
                  ),
                  if (!low)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      child: SizedBox(width: double.infinity, child: save),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Only for me at first. Without a connection there is nothing to choose.
  List<Widget> _who(L10n t, TextStyle label) => [
    if (_maySend) ...[
      Text(t.whoSees, style: label),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: false, label: Text(t.onlyMe)),
          ButtonSegment(value: true, label: Text(t.tabTeam)),
        ],
        selected: {_team},
        onSelectionChanged: (s) => setState(() => _team = s.first),
      ),
    ],
    if (_team && _maySend)
      SendOptions(
        team: teamOf(t, widget.c.current!),
        name: _name.text,
        note: _note.text,
        until: _until,
        onUntil: (u) => setState(() => _until = u),
      )
    else
      Text(
        widget.old == null || widget.c.sentTo(widget.old!).isEmpty
            ? t.onlyThisPhone
            : t.changeStays,
        style: TextStyle(color: MeshColors.of(context).muted),
      ),
  ];

  /// Only to look at. The page scrolls when somebody pulls here.
  Widget _preview(L10n t) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 140,
        child: IgnorePointer(
          child: widget.map(
            MapInput(
              kind: widget.settings.kind,
              names: widget.settings.names,
              threeD: false,
              language: t.localeName == 'ja' ? 'ja' : 'en',
              empty: _failed,
              start: MapCamera(widget.at, _zoom),
              marks: const [],
              pins: [Pin(0, _at, name: null, kind: _kind)],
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
  );
}
