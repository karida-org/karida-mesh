import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/device_settings.dart';
import '../team/new_team.dart';
import '../team/team_link.dart';
import 'app_controller.dart';
import 'join_confirm_screen.dart';
import 'page_width.dart';

/// Asks for the name of a new team. The next page says what changes.
class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen(this.c, {super.key});
  final AppController c;

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _field = TextEditingController();

  /// Kept while this page is open: after a failure, going back and on again
  /// must not make a second key. In memory only.
  TeamLink? _link;
  String? _device;

  /// The settings before the first try, for undo. In memory only.
  DeviceSettings? _before;

  AppController get c => widget.c;
  String get _name => _field.text.trim();

  /// Not "too long" while a Japanese keyboard still turns kana into kanji:
  /// the name is often shorter after that. Some keyboards treat every word
  /// like this, so only for text that is not plain Latin.
  NameProblem? get _nameProblem {
    final problem = NewTeam.checkName(_name);
    final v = _field.value;
    final kana =
        v.isComposingRangeValid &&
        v.composing.textInside(v.text).codeUnits.any((u) => u > 127);
    return kana && problem == NameProblem.tooLong ? null : problem;
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  String? _deviceProblem(L10n t) {
    if (!c.isReady) return t.deviceNeeded;
    return switch (NewTeam.checkDevice(c.data!.settings, again: _again)) {
      NewTeamProblem.noPlace => t.noPlace,
      NewTeamProblem.otherCountry => t.deviceOtherCountry,
      NewTeamProblem.unusualRadio => t.deviceUnusualRadio,
      null => null,
    };
  }

  /// The link of an earlier try with this name on this device.
  TeamLink? get _again =>
      _device == c.current?.id && _link?.channels.first.name == _name
      ? _link
      : null;

  bool _canGoOn(L10n t) =>
      _name.isNotEmpty &&
      NewTeam.checkName(_name) == null &&
      _deviceProblem(t) == null;

  void _next() {
    if (!_canGoOn(L10n.of(context))) return;
    final now = c.data!.settings;
    final link = _again ?? NewTeam.create(_name, now);
    // After a failure the device may be half changed. That is not "before".
    if (_before == null || _device != c.current?.id) _before = now;
    _link = link;
    _device = c.current?.id;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            JoinConfirmScreen(c, link, created: true, before: _before),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.createTeam)),
      body: PageArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([c, _field]),
          builder: (context, _) {
            final problem = _deviceProblem(t);
            final used = NewTeam.bytesOf(_name);
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(t.createHint),
                const SizedBox(height: 20),
                TextField(
                  controller: _field,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _next(),
                  // Keeps the keyboard if the name is not right yet.
                  onEditingComplete: () {},
                  decoration: InputDecoration(
                    labelText: t.teamNameLabel,
                    helperText: t.teamNameRoom,
                    helperMaxLines: 5,
                    errorText: switch (_nameProblem) {
                      NameProblem.tooLong => t.teamNameTooLong,
                      NameProblem.reserved => t.teamNameReserved,
                      null => null,
                    },
                    errorMaxLines: 5,
                    counterText: '$used / ${TeamLink.nameBytes}',
                    semanticCounterText: t.teamNameUsed(
                      used,
                      TeamLink.nameBytes,
                    ),
                  ),
                ),
                if (problem != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Semantics(liveRegion: true, child: Text(problem)),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _canGoOn(t) ? _next : null,
                  child: Text(t.next),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
