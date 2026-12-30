import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../app_controller.dart';

/// Before the first message: the rules, once. Returns whether the user agreed,
/// now or before.
Future<bool> askForRules(BuildContext context, AppController c) async {
  if (c.rules.accepted) return true;
  final t = L10n.of(context);
  final yes = await _show(context, [(t.cancel, false), (t.rulesAgree, true)]);
  if (yes ?? false) c.rules.accept();
  return yes ?? false;
}

/// To read them again.
Future<void> showRules(BuildContext context) =>
    _show(context, [(L10n.of(context).close, false)]);

Future<bool?> _show(BuildContext context, List<(String, bool)> buttons) {
  final t = L10n.of(context);
  return showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.rulesTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(t.rulesIntro),
          for (final rule in [
            t.ruleThreats,
            t.ruleSexual,
            t.ruleIllegal,
            t.rulePrivate,
          ])
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(child: Text('•  ')),
                Expanded(child: Text(rule)),
              ],
            ),
          Text(t.rulesHelp),
        ],
      ),
      actions: [
        for (final (text, answer) in buttons)
          TextButton(
            onPressed: () => Navigator.pop(x, answer),
            child: Text(text),
          ),
      ],
    ),
  );
}
