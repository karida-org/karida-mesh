import 'package:material_ui/material_ui.dart';

import '../../data/plan.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../account/account_controller.dart';
import '../account/account_parts.dart';
import '../account/account_scope.dart';
import '../account/account_screen.dart';
import '../map/map_input.dart';
import '../map/map_settings.dart';
import '../map/saved_areas.dart';
import '../page_width.dart';
import 'plan_screen.dart';
import 'plan_text.dart';
import 'plans_controller.dart';
import 'plans_scope.dart';

/// All plans. Closes with the number of the one the user wants on the map.
class PlansScreen extends StatefulWidget {
  const PlansScreen({
    required this.map,
    required this.settings,
    required this.areas,
    super.key,
  });
  final MapBuilder map;
  final MapSettings settings;
  final SavedAreas areas;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    PlansScope.of(context)?.refresh();
  }

  Future<void> _open(Plan plan) async {
    final show = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => PlanScreen(
          plan,
          map: widget.map,
          settings: widget.settings,
          areas: widget.areas,
        ),
      ),
    );
    if ((show ?? false) && mounted) Navigator.pop(context, plan.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final plans = PlansScope.of(context);
    final account = AccountScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.plans)),
      body: PageArea(
        child: plans == null || account == null
            ? const SizedBox()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Parts(
                    plans.isKept || plans.person() != null
                        ? _list(t, plans, account)
                        : account.state == AccountState.loading
                        ? const [LinearProgressIndicator()]
                        : _intro(t, account),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _accountButton(AccountController account, String text) => FilledButton(
    onPressed: () => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => AccountScreen(account))),
    child: Text(text),
  );

  List<Widget> _intro(L10n t, AccountController account) => [
    Icon(
      Icons.map_outlined,
      size: 64,
      color: Theme.of(context).colorScheme.primary,
    ),
    Heading(t.plansIntro),
    Text(t.plansIntroMore, style: const TextStyle(fontSize: 16)),
    if (account.state == AccountState.signedIn)
      _accountButton(account, t.setupShort)
    else
      _accountButton(account, t.signIn),
    Muted(t.plansWithout),
  ];

  List<Widget> _list(L10n t, PlansController plans, AccountController account) {
    final coming = plans.coming, others = plans.others;
    final empty = coming.isEmpty && others.isEmpty;
    return [
      if (account.state == AccountState.signedOut) ...[
        Text(t.accountAgain),
        _accountButton(account, t.signIn),
      ],
      if (empty && plans.checked != null)
        Text(t.plansNone, style: const TextStyle(fontSize: 18)),
      if (coming.isNotEmpty) ...[
        Heading(t.plansComing),
        for (final p in coming) _card(t, p, next: p == coming.first),
      ],
      if (others.isNotEmpty) ...[
        Heading(t.plansOther),
        for (final p in others) _card(t, p),
      ],
      if (plans.checked case final at?)
        if (!empty) Muted(t.plansHere(checkedText(t, at))),
      if (plans.checked == null)
        if (plans.failed) ...[
          ProblemText(t.plansNotLoaded),
          OutlinedButton(onPressed: plans.refresh, child: Text(t.tryAgain)),
        ] else if (plans.person() != null)
          Text(t.plansLoading),
      Muted(t.plansWhere),
    ];
  }

  Widget _card(L10n t, Plan p, {bool next = false}) {
    final m = MeshColors.of(context);
    final s = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: next ? s.primary : m.line, width: next ? 2 : 1),
      ),
      child: ListTile(
        onTap: () => _open(p),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          p.name,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.dayText(t)),
            Text(p.drawnText(t), style: TextStyle(color: m.muted)),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
