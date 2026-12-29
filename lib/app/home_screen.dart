import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'app_controller.dart';
import 'devices_page.dart';
import 'messages_page.dart';
import 'team_page.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen(this.c, {super.key});
  final AppController c;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Without a device there is nothing else to do than to add one.
  late int _page = widget.c.current == null ? 2 : 0;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = widget.c;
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
                  children: [MessagesPage(c), TeamPage(c), DevicesPage(c)],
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
            icon: const Icon(Icons.chat_bubble_outline_rounded),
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
