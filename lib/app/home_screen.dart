import 'package:material_ui/material_ui.dart';

import '../data/message.dart';
import '../l10n/app_localizations.dart';
import 'app_controller.dart';
import 'devices_page.dart';
import 'map/map_input.dart';
import 'map/map_page.dart';
import 'map/saved_areas.dart';
import 'messages_page.dart';
import 'person_list.dart';
import 'team_page.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen(this.c, {required this.map, required this.areas, super.key});
  final AppController c;
  final MapBuilder map;
  final AreaStore areas;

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
    // The tap may have started the app.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTalk());
  }

  @override
  void dispose() {
    widget.c.openTalk.removeListener(_openTalk);
    super.dispose();
  }

  void _openTalk() {
    final c = widget.c;
    final talk = c.openTalk.value;
    if (talk == null || !mounted) return;
    c.openTalk.value = null;
    // Do not take the page away that shows whether the change worked.
    if (c.changing) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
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

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = widget.c;
    final front = ModalRoute.of(context)?.isCurrent ?? true;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => Column(
            children: [
              LinkLine(c),
              Expanded(
                child: IndexedStack(
                  index: _page,
                  children: [
                    MapPage(
                      c,
                      visible: _page == _map && front,
                      map: widget.map,
                      areas: widget.areas,
                    ),
                    MessagesPage(
                      c,
                      visible: _page == _messages && front,
                      team: _team,
                      onTeam: (v) => setState(() => _team = v),
                    ),
                    TeamPage(c),
                    DevicesPage(c),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) {
          FocusScope.of(context).unfocus();
          setState(() => _page = i);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            label: t.tabMap,
          ),
          NavigationDestination(
            icon: ListenableBuilder(
              listenable: c,
              builder: (_, _) => Badge(
                isLabelVisible: c.unseenTotal > 0,
                label: Text('${c.unseenTotal}'),
                child: const Icon(Icons.chat_bubble_outline_rounded),
              ),
            ),
            label: t.tabMessages,
          ),
          NavigationDestination(
            icon: const Icon(Icons.group_outlined),
            label: t.tabTeam,
          ),
          NavigationDestination(
            icon: const Icon(Icons.smartphone_rounded),
            label: t.tabDevices,
          ),
        ],
      ),
    );
  }
}
