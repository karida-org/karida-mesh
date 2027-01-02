import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/message.dart';
import '../l10n/app_localizations.dart';
import '../team/team_link.dart';
import '../theme/mesh_theme.dart';
import 'account/account_scope.dart';
import 'account/account_screen.dart';
import 'app_controller.dart';
import 'backup/backup_scope.dart';
import 'device_line.dart';
import 'devices_page.dart';
import 'join_confirm_screen.dart';
import 'map/map_input.dart';
import 'map/map_page.dart';
import 'map/saved_areas.dart';
import 'map/search/found_place.dart';
import 'map/tracks/track_actions.dart';
import 'map/tracks/track_bar.dart';
import 'map/tracks/track_recorder.dart';
import 'map/waypoints/waypoint_kinds.dart';
import 'messages_page.dart';
import 'page_width.dart';
import 'person_list.dart';
import 'side_tabs.dart';
import 'sideways.dart';
import 'team_page.dart';
import 'team_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen(
    this.c, {
    required this.map,
    required this.areas,
    required this.search,
    super.key,
  });
  final AppController c;
  final MapBuilder map;
  final AreaStore areas;
  final PlaceSearch search;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _map = 0, _messages = 1, _devices = 3;

  // Without a device there is nothing else to do than to add one.
  late int _page = widget.c.current == null ? _devices : _map;

  /// Messages: the whole team, or one person.
  bool _team = true;

  @override
  void initState() {
    super.initState();
    widget.c.openTalk.addListener(_openTalk);
    widget.c.openLink.addListener(_openLink);
    widget.c.openWaypoint.addListener(_openWaypoint);
    widget.c.unheardEnd.addListener(_tellUnheard);
    widget.c.addListener(_openLink);
    widget.c.reports.addListener(_askReports);
    widget.c.addListener(_askReports);
    widget.c.addListener(_askBackup);
    widget.c.recorder.addListener(_askTrack);
    // The tap may have started the app.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openTalk();
      _openLink();
      _tellUnheard();
      unawaited(_askTrack());
      unawaited(_askReports());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also when the user comes back to this screen.
    unawaited(_askTrack());
    unawaited(_askReports());
    unawaited(_askBackup());
  }

  @override
  void dispose() {
    widget.c.openTalk.removeListener(_openTalk);
    widget.c.openLink.removeListener(_openLink);
    widget.c.openWaypoint.removeListener(_openWaypoint);
    widget.c.unheardEnd.removeListener(_tellUnheard);
    widget.c.removeListener(_openLink);
    widget.c.reports.removeListener(_askReports);
    widget.c.removeListener(_askReports);
    widget.c.removeListener(_askBackup);
    widget.c.recorder.removeListener(_askTrack);
    super.dispose();
  }

  void _openTalk() {
    final c = widget.c;
    final talk = c.openTalk.value;
    if (talk == null || !mounted) return;
    c.openTalk.value = null;
    // Do not take the page away that shows whether the change worked.
    if (c.changing) return;
    _closeAbove((r) => r.isFirst);
    final peer = Talk.peerOf(talk);
    final person = peer != null && talk == c.personTalk(peer);
    // A message to another own device: the user has to choose that one first.
    final here = person || talk == c.teamTalk;
    setState(() {
      _page = here ? _messages : _devices;
      if (here) _team = !person;
    });
    if (person) openPerson(context, c, peer);
  }

  /// A deletion may have reached nobody. The user can try once more.
  Future<void> _tellUnheard() async {
    final c = widget.c;
    final w = c.unheardEnd.value;
    if (w == null || !mounted) return;
    c.unheardEnd.value = null;
    final t = L10n.of(context);
    final note = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // Later ones wait for it. It comes back with the next connection.
        persist: false,
        duration: const Duration(seconds: 20),
        content: Text(t.endUnheard(w.kind.title(t, w.name))),
        action: SnackBarAction(
          label: t.sendAgain,
          onPressed: () async {
            if (await c.endWaypoint(w) || !mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.deleteTeamFailed)));
          },
        ),
      ),
    );
    final reason = await note.closed;
    if (reason == SnackBarClosedReason.swipe && mounted) c.giveUpEnd(w);
  }

  /// The map takes it from there.
  void _openWaypoint() {
    if (widget.c.openWaypoint.value == null || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _page = _map);
  }

  /// Asked by itself only once. Later the bar brings it back.
  bool _trackAsked = false;
  bool _trackAsking = false;

  /// Closes what lies over this screen, for something that was tapped outside
  /// of the app. A question about a recording comes back after that.
  void _closeAbove(RoutePredicate until) {
    if (_trackAsking) _trackAsked = false;
    Navigator.of(context).popUntil(until);
  }

  bool _backupAsking = false;

  /// Somebody who is signed in already has not been asked yet about saving in
  /// Karida Cloud. Opened by itself only once.
  Future<void> _askBackup() async {
    if (!mounted) return;
    final backup = BackupScope.of(context);
    final account = AccountScope.of(context);
    if (backup == null || account == null || !backup.isNew || _backupAsking) {
      return;
    }
    _backupAsking = true;
    await WidgetsBinding.instance.endOfFrame;
    _backupAsking = false;
    if (!mounted ||
        widget.c.changing || // Asks again when that ends.
        !backup.isNew ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    unawaited(
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => AccountScreen(account))),
    );
  }

  /// A recording was interrupted. Not over another screen or question.
  Future<void> _askTrack({bool again = false}) async {
    final recorder = widget.c.recorder;
    if (recorder.state != TrackState.interrupted || (_trackAsked && !again)) {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        widget.c.changing ||
        recorder.state != TrackState.interrupted ||
        (_trackAsked && !again) ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    _trackAsked = _trackAsking = true;
    await askInterrupted(context, recorder);
    _trackAsking = false;
    if (!mounted) return;
    if (recorder.state == TrackState.interrupted) {
      if (!_trackAsked) unawaited(_askTrack());
    } else {
      // There the user sees how it goes on.
      setState(() => _page = _map);
    }
  }

  void _openTrack() {
    FocusScope.of(context).unfocus();
    if (widget.c.recorder.state == TrackState.interrupted) {
      unawaited(_askTrack(again: true));
    } else {
      setState(() => _page = _map);
    }
  }

  /// The device was being changed when the invitation came.
  bool _linkWaited = false;

  /// Only shows the invitation. Nothing changes without a yes on that page.
  void _openLink() {
    final c = widget.c;
    final text = c.openLink.value;
    if (text == null || !mounted) return;
    if (c.changing) {
      _linkWaited = true; // The controller tells when it is over.
      return;
    }
    c.openLink.value = null;
    // Leave the page below that shows whether a change worked, with its undo.
    if (!_linkWaited) {
      _closeAbove((r) => r.isFirst || JoinConfirmScreen.hasResult(r));
    }
    _linkWaited = false;
    try {
      final link = TeamLink.parse(text);
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => JoinConfirmScreen(c, link)),
        ),
      );
    } on LinkRefused catch (e) {
      final t = L10n.of(context);
      unawaited(
        showDialog<void>(
          context: context,
          builder: (x) => AlertDialog(
            scrollable: true,
            content: Text(linkProblem(t, e.problem)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(x),
                child: Text(MaterialLocalizations.of(x).okButtonLabel),
              ),
            ],
          ),
        ),
      );
    }
  }

  bool _asking = false;

  bool get _mayAsk =>
      mounted &&
      widget.c.reports.asking &&
      !widget.c.changing &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  /// After the first error. Not over another screen or question, and not while
  /// a device is being changed: then as soon as that is over.
  Future<void> _askReports() async {
    if (_asking || !_mayAsk) return;
    _asking = true;
    // The error may have come while a screen was being drawn.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_mayAsk) {
      _asking = false;
      return;
    }
    final reports = widget.c.reports;
    final t = L10n.of(context);
    final send = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (x) => PopScope(
        canPop: false,
        child: AlertDialog(
          scrollable: true,
          title: Text(t.errorAskTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Text(t.errorAsk),
              Text(
                t.errorReportsNote,
                style: TextStyle(color: MeshColors.of(x).muted, fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(x, false),
              child: Text(t.errorAskNo),
            ),
            TextButton(
              onPressed: () => Navigator.pop(x, true),
              child: Text(t.errorAskYes),
            ),
          ],
        ),
      ),
    );
    _asking = false;
    // Without an answer a tapped notification has closed it.
    send == null ? unawaited(_askReports()) : await reports.answer(send: send);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = widget.c;
    final front = ModalRoute.of(context)?.isCurrent ?? true;
    final side = isSideways(context);
    final tabs = homeTabs(t, c);
    void select(int i) {
      FocusScope.of(context).unfocus();
      closePanels(context);
      setState(() => _page = i);
    }

    // The same order of widgets in both cases, so that every page stays as it
    // is when the phone is turned.
    final page = Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        left: !side,
        right: !side,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (side) SideTabs(tabs, selected: _page, onSelected: select),
            Expanded(
              key: const ValueKey('pages'),
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeRight: !side,
                child: ListenableBuilder(
                  listenable: c,
                  builder: (context, _) => _pages(side: side, front: front),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: side
          ? null
          : NavigationBar(
              selectedIndex: _page,
              onDestinationSelected: select,
              destinations: [
                for (final (name, icon) in tabs)
                  NavigationDestination(icon: icon, label: name),
              ],
            ),
    );
    // A note must not cover the tabs.
    final theme = Theme.of(context);
    return Theme(
      data: !side
          ? theme
          : theme.copyWith(
              snackBarTheme: theme.snackBarTheme.copyWith(
                behavior: SnackBarBehavior.floating,
                insetPadding: EdgeInsets.fromLTRB(
                  MediaQuery.paddingOf(context).left + SideTabs.width + 24,
                  0,
                  MediaQuery.paddingOf(context).right + 16,
                  12,
                ),
              ),
            ),
      child: page,
    );
  }

  Widget _pages({required bool side, required bool front}) {
    final c = widget.c;
    return IndexedStack(
      index: _page == _map ? 0 : 1,
      children: [
        MapPage(
          c,
          visible: _page == _map && front,
          map: widget.map,
          areas: widget.areas,
          search: widget.search,
          // A panel beside the map reaches up to the top, next to this.
          header: _header(onMap: side),
          covered: side && _deviceOpen && _page == _map,
        ),
        Column(
          children: [
            _header(onMap: false),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: SafeArea(
                  child: IndexedStack(
                    index: max(0, _page - 1),
                    children: [
                      MessagesPage(
                        c,
                        visible: _page == _messages && front,
                        team: _team,
                        onTeam: (v) => setState(() => _team = v),
                      ),
                      PageWidth(child: TeamPage(c)),
                      PageWidth(child: DevicesPage(c)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool _deviceOpen = false;

  /// [onMap]: the line of the recording is on the map, so it is not needed
  /// here too. Only an interrupted one has none there.
  Widget _header({required bool onMap}) {
    final recorder = widget.c.recorder;
    // The keyboard of a phone held sideways leaves room for one field.
    final typing =
        isSideways(context) && MediaQuery.viewInsetsOf(context).bottom > 0;
    return MediaQuery.withClampedTextScaling(
      // Held sideways there is little height, and little width next to a panel.
      maxScaleFactor: isSideways(context) ? 1.3 : double.infinity,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: typing
              ? const []
              : [
                  DeviceLine(
                    widget.c,
                    onDevices: () => setState(() => _page = _devices),
                    onSheet: (open) {
                      if (mounted) setState(() => _deviceOpen = open);
                    },
                  ),
                  ListenableBuilder(
                    listenable: recorder,
                    builder: (_, _) =>
                        onMap && recorder.state != TrackState.interrupted
                        ? const SizedBox.shrink()
                        : TrackBar(recorder, onTap: _openTrack),
                  ),
                ],
        ),
      ),
    );
  }
}
