import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/device_settings.dart';
import '../radio/settings_writer.dart';
import '../team/join_plan.dart';
import '../team/team_link.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'team_text.dart';

/// Says what joining changes on the device, does it after a yes, and tells
/// what came out.
class JoinConfirmScreen extends StatefulWidget {
  const JoinConfirmScreen(
    this.c,
    this.link, {
    this.alreadyThere = false,
    super.key,
  });
  final AppController c;
  final TeamLink link;

  /// The team is on the device and only becomes the one in use.
  final bool alreadyThere;

  @override
  State<JoinConfirmScreen> createState() => _JoinConfirmScreenState();
}

class _JoinConfirmScreenState extends State<JoinConfirmScreen> {
  /// Which device this page is about. Another one is never written to.
  late final _device = c.current?.id;

  /// Before the first change. In memory only, because of the keys.
  DeviceSettings? _before;

  /// What we are writing or have written.
  DeviceSettings? _target;
  WriteResult? _result;
  bool _busy = false;

  AppController get c => widget.c;
  bool get _isUndo => identical(_target, _before);
  bool get _canWrite => c.isReady && c.current?.id == _device;

  Future<void> _write(DeviceSettings target) async {
    if (!_canWrite || _busy) return;
    _before ??= c.data!.settings;
    setState(() {
      _busy = true;
      _target = target;
    });
    WriteResult result;
    try {
      result = await c.change(target);
    } catch (_) {
      result = WriteResult.noAnswer;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(context).joinTeam),
        automaticallyImplyLeading: !_busy,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: _busy
                ? _working(context)
                : _result != null
                ? _finished(context, _result!)
                : _canWrite
                ? _question(context, JoinPlan(c.data!.settings, widget.link))
                : [Text(L10n.of(context).deviceNeeded), ..._close(context)],
          ),
        ),
      ),
    ),
  );

  List<Widget> _close(BuildContext context) => [
    const SizedBox(height: 24),
    OutlinedButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(L10n.of(context).cancel),
    ),
  ];

  Widget _title(String text) => Semantics(
    header: true,
    liveRegion: true,
    child: Text(
      text,
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: MeshColors.of(context).heading,
      ),
    ),
  );

  Widget _point(IconData icon, String text, {bool warn = false}) {
    final m = MeshColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(icon, color: warn ? m.warning : m.muted),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  List<Widget> _question(BuildContext context, JoinPlan p) {
    final t = L10n.of(context);
    final team = teamName(t, widget.link.channels.first);
    final why = switch (p.problem) {
      JoinProblem.noRadio => t.noRadioYet,
      JoinProblem.noPlace => t.noPlace,
      JoinProblem.unknownRadio => t.unknownRadio,
      null => p.changesNothing && !c.unsaved ? t.alreadyIn(team) : null,
    };
    if (why != null) return [Text(why), ..._close(context)];
    final position = p.positionTo;
    return [
      _title(widget.alreadyThere ? t.useQuestion(team) : t.joinQuestion(team)),
      if (DeviceSettings.isPublic(p.team))
        _point(Icons.public_rounded, t.publicTeam, warn: true),
      if (p.removed.isNotEmpty)
        _point(
          Icons.delete_outline_rounded,
          t.goesAway(teamNames(t, p.removed)),
          warn: true,
        ),
      if (p.changesRadio)
        _point(
          Icons.settings_input_antenna_rounded,
          t.radioChanges(radioText(t, p.after)!),
          warn: true,
        ),
      if (p.others.isNotEmpty)
        _point(Icons.layers_outlined, t.staysOn(teamNames(t, p.others))),
      _point(
        Icons.place_outlined,
        position == null
            ? t.positionNone
            : DeviceSettings.precisionOf(position) >= 32
            ? t.positionExact(teamName(t, position))
            : t.positionRough(teamName(t, position)),
      ),
      if (p.team.uplinkEnabled) _point(Icons.cloud_outlined, t.toInternet),
      _point(Icons.restart_alt_rounded, t.restartNote),
      const SizedBox(height: 24),
      if (!c.mayChange) ...[
        Text(t.notForRealDevices),
        const SizedBox(height: 12),
      ],
      FilledButton(
        onPressed: c.mayChange ? () => _write(p.after) : null,
        child: Text(widget.alreadyThere ? t.useTeam : t.join),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(t.cancel),
      ),
    ];
  }

  List<Widget> _working(BuildContext context) {
    final t = L10n.of(context);
    return [
      _title(t.changing),
      const SizedBox(height: 20),
      const LinearProgressIndicator(),
      const SizedBox(height: 20),
      Text(t.changingNote),
    ];
  }

  List<Widget> _finished(BuildContext context, WriteResult r) {
    final t = L10n.of(context);
    if (r == WriteResult.done) {
      return [
        _title(
          _isUndo
              ? t.undone
              : t.joined(teamName(t, widget.link.channels.first)),
        ),
        const SizedBox(height: 12),
        Text(_isUndo ? t.undoneNote : t.joinedNote),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.done),
        ),
        if (!_isUndo) ..._undo(t),
      ];
    }
    return [
      Text(r == WriteResult.unchanged ? t.writeUnchanged : t.writeUnsure),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _canWrite ? () => _write(_target!) : null,
        child: Text(t.tryAgain),
      ),
      if (r != WriteResult.unchanged && !_isUndo) ..._undo(t),
      ..._close(context),
    ];
  }

  List<Widget> _undo(L10n t) => [
    const SizedBox(height: 8),
    OutlinedButton(
      onPressed: _canWrite ? () => _write(_before!) : null,
      child: Text(t.undo),
    ),
    const SizedBox(height: 8),
    Text(
      t.undoNote,
      textAlign: TextAlign.center,
      style: TextStyle(color: MeshColors.of(context).muted),
    ),
  ];
}
