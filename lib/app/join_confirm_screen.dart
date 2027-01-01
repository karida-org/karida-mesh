import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../proto/meshtastic/config.pbenum.dart';
import '../radio/device_settings.dart';
import '../radio/radio_session.dart';
import '../radio/settings_writer.dart';
import '../team/join_plan.dart';
import '../team/team_link.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'device_line.dart';
import 'find_screen.dart';
import 'invite_screen.dart';
import 'my_device.dart';
import 'page_width.dart';
import 'team_text.dart';
import 'widgets.dart';

/// Says what joining or removing a team changes on the device, does it after a yes, and tells
/// what came out.
class JoinConfirmScreen extends StatefulWidget {
  const JoinConfirmScreen(
    this.c,
    this.link, {
    this.alreadyThere = false,
    this.created = false,
    this.remove = false,
    this.before,
    super.key,
  });
  final AppController c;
  final TeamLink link;

  /// The team is on the device and only becomes the one in use.
  final bool alreadyThere;

  /// The team is new and nobody else has the key yet. Opens the invitation
  /// when it is on the device.
  final bool created;

  /// Takes the team off the device instead. It is not the one in use.
  final bool remove;

  /// What undo goes back to, if an earlier try has already changed something.
  final DeviceSettings? before;

  static final _results = Expando<bool>();

  /// [page] shows how a change went. Only the user closes it.
  static bool hasResult(Route<Object?> page) => _results[page] ?? false;

  @override
  State<JoinConfirmScreen> createState() => _JoinConfirmScreenState();
}

class _JoinConfirmScreenState extends State<JoinConfirmScreen> {
  /// Which device this page is about: the first one that is connected while it
  /// is open. Another one is never written to.
  String? _device;

  /// Before the first change. In memory only, because of the keys.
  DeviceSettings? _before;

  /// What we are writing or have written.
  DeviceSettings? _target;

  /// The last target that was not the undo.
  DeviceSettings? _wanted;

  /// What was on the device when we started writing.
  DeviceSettings? _from;

  /// What the device told right after we wrote.
  DeviceSettings? _read;
  WriteResult? _result;
  bool _busy = false;

  /// The device did not restart for the last change.
  bool _wentOn = false;

  AppController get c => widget.c;
  JoinPlan _plan(DeviceSettings device) => widget.remove
      ? JoinPlan.remove(device, widget.link.channels.first)
      : JoinPlan(device, widget.link);
  bool get _isUndo => identical(_target, _before);

  /// Somebody switched to it with another app meanwhile.
  bool get _isInUse {
    final main = c.data!.settings.main;
    return main != null &&
        DeviceSettings.idOf(main.settings) ==
            DeviceSettings.idOf(widget.link.channels.first);
  }

  /// Another app has changed something since our last try. Trying again or
  /// undo would take that back without a word.
  bool get _changedElsewhere {
    if (!_canWrite || _target == null) return false;
    final now = c.data!.settings;
    // Or it restarted and is back at the start.
    if ([?_read, ?_before, ?_wanted].any(now.sameAs)) return false;
    return !_isBetween(now, _from!, _target!);
  }

  /// [now] is [a], or [b], or what is there when the way from [a] to [b] was
  /// cut off.
  static bool _isBetween(
    DeviceSettings now,
    DeviceSettings a,
    DeviceSettings b,
  ) {
    if (now.sameAs(a) || now.sameAs(b)) return true;
    bool same(ChannelSettings x, ChannelSettings y) =>
        DeviceSettings.sameChannel(
          Channel(settings: x, role: _any),
          Channel(settings: y, role: _any),
        );
    final main = now.main?.settings;
    return main != null &&
        [a, b].any((d) => d.main != null && same(d.main!.settings, main)) &&
        [a, b].any(now.sameRadio) &&
        now.inUse.every((s) => [...a.inUse, ...b.inUse].any((o) => same(o, s)));
  }

  static const _any = Channel_Role.SECONDARY;

  /// What undo goes back to. The one of the page before only counts if nothing
  /// else has changed since then.
  DeviceSettings _firstBefore() {
    final now = c.data!.settings;
    final old = widget.before;
    return old != null && _isBetween(now, old, JoinPlan(old, widget.link).after)
        ? old
        : now;
  }

  bool get _canWrite => c.isReady && c.current?.id == _device;

  Future<void> _write(DeviceSettings target) async {
    if (!_canWrite || _busy || _changedElsewhere) return;
    if (widget.remove && !identical(target, _before) && _isInUse) return;
    _before ??= _firstBefore();
    final remove = widget.remove && !identical(target, _before);
    setState(() {
      _wentOn = remove && !c.removingRestarts(target);
      _busy = true;
      _from = c.data!.settings;
      _target = target;
      if (!_isUndo) _wanted = target;
    });
    WriteResult result;
    try {
      result = await c.change(target, remove: remove);
    } catch (_) {
      result = WriteResult.noAnswer;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
      _read = _canWrite ? c.data!.settings : null;
    });
    final page = ModalRoute.of(context);
    if (page != null) JoinConfirmScreen._results[page] = true;
    final front = page?.isCurrent ?? false;
    if (_isNewTeam && front) _invite();
  }

  bool get _isNewTeam =>
      widget.created && _result == WriteResult.done && !_isUndo;

  /// The pages before this one are done with.
  void _invite() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => InviteScreen(c, created: true)),
    (r) => r.isFirst,
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.remove
              ? L10n.of(context).removeTeam
              : widget.created
              ? L10n.of(context).createTeam
              : L10n.of(context).joinTeam,
        ),
        automaticallyImplyLeading: !_busy,
      ),
      body: PageArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: _content(context),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content(BuildContext context) {
    if (c.isReady) _device ??= c.current?.id;
    return [
      DemoNote(c, L10n.of(context).demoChange),
      ..._busy
          ? _working(context)
          : _result != null
          ? _finished(context, _result!)
          : _canWrite
          ? _question(context, _plan(c.data!.settings))
          : _waiting(context),
    ];
  }

  bool get _isJoin => !widget.created && !widget.alreadyThere && !widget.remove;

  /// A tapped invitation also opens without a device.
  List<Widget> _waiting(BuildContext context) {
    final t = L10n.of(context);
    final isOff = c.state == RadioState.off || c.state == RadioState.failed;
    return [
      if (_isJoin) ...[
        _title(t.inviteTo(teamName(t, widget.link.channels.first))),
        const SizedBox(height: 16),
      ],
      Text(t.deviceNeeded),
      if (_isJoin && _device == null) ...[
        const SizedBox(height: 12),
        Text(t.invitationWaits),
        const SizedBox(height: 24),
        DeviceLine(c, inset: 0),
        if (isOff) ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _connect,
            // The line above may be about another one that did not answer.
            child: Text(switch (c.current) {
              null => t.findDevice,
              final d => t.connectNamed(d.name),
            }),
          ),
        ],
      ],
      ..._close(context),
    ];
  }

  Future<void> _connect() async {
    final d =
        c.current ??
        await Navigator.of(
          context,
        ).push<MyDevice>(MaterialPageRoute(builder: (_) => const FindScreen()));
    if (d != null) await c.connect(d);
  }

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

  String _position(L10n t, JoinPlan p) {
    final s = p.positionTo;
    if (s == null) return t.positionNone;
    final name = teamNameIn(t, p, s);
    return switch (accuracy(DeviceSettings.precisionOf(s))) {
      null => t.positionExact(name),
      final distance => t.positionRough(name, distance),
    };
  }

  List<Widget> _question(BuildContext context, JoinPlan p) {
    final t = L10n.of(context);
    final team = teamName(t, widget.link.channels.first);
    final why = switch (p.problem) {
      JoinProblem.noRadio => t.noRadioYet,
      JoinProblem.noPlace => t.noPlace,
      JoinProblem.unknownRadio => t.unknownRadio,
      null when widget.remove =>
        _isInUse
            ? t.teamInUse(team)
            : (p.removed.isEmpty ? t.teamGone(team) : null),
      null => p.changesNothing && !c.unsaved ? t.alreadyIn(team) : null,
    };
    if (why != null) {
      return [
        Text(why),
        if (widget.created && p.problem == null) ...[
          const SizedBox(height: 24),
          FilledButton(onPressed: _invite, child: Text(t.invite)),
        ],
        ..._close(context),
      ];
    }
    String names(Iterable<ChannelSettings> list) =>
        list.map((s) => teamNameIn(t, p, s)).join(', ');
    final joining = [if (!widget.remove) p.team, ...p.added];
    final public = joining.where(DeviceSettings.isPublic);
    final online = joining.where((s) => s.uplinkEnabled);
    final radio = radioText(t, p.after);
    final noRadioBefore =
        p.before.lora.region == Config_LoRaConfig_RegionCode.UNSET;
    return [
      _title(
        widget.remove
            ? t.removeQuestion(team)
            : widget.created
            ? t.createQuestion(team)
            : widget.alreadyThere
            ? t.useQuestion(team)
            : t.joinQuestion(team),
      ),
      if (widget.created) _point(Icons.key_rounded, t.newKeyNote),
      if (public.isNotEmpty)
        _point(Icons.public_rounded, t.publicToo(names(public)), warn: true),
      if (p.removed.isNotEmpty)
        _point(
          Icons.delete_outline_rounded,
          t.goesAway(names(p.removed)),
          warn: true,
        ),
      if (widget.remove && !c.isDemo)
        _point(Icons.chat_outlined, t.messagesStay),
      if (p.changesRadio)
        _point(
          Icons.settings_input_antenna_rounded,
          noRadioBefore ? t.radioFirst(radio!) : t.radioChanges(radio!),
          warn: !noRadioBefore,
        )
      else if (widget.created && radio != null)
        _point(Icons.settings_input_antenna_rounded, t.radioStays(radio)),
      if (p.startsSending)
        _point(Icons.cell_tower_rounded, t.startsSending, warn: true),
      if (widget.link.lora == null && !widget.alreadyThere && radio != null)
        _point(Icons.settings_input_antenna_rounded, t.noRadioInLink(radio)),
      if (p.added.isNotEmpty)
        _point(Icons.add_rounded, t.addedToo(names(p.added))),
      if (p.kept.isNotEmpty)
        _point(Icons.layers_outlined, t.staysOn(names(p.kept))),
      if (widget.created && p.kept.isNotEmpty)
        _point(Icons.swap_horiz_rounded, t.switchBack),
      _point(Icons.place_outlined, _position(t, p)),
      if (online.isNotEmpty)
        _point(Icons.cloud_outlined, t.toInternet(names(online))),
      if (!widget.remove || c.removingRestarts(p.after))
        _point(Icons.restart_alt_rounded, t.restartNote),
      const SizedBox(height: 24),
      if (!c.mayChange) ...[Text(t.onlyT1000), const SizedBox(height: 12)],
      FilledButton(
        onPressed: c.mayChange ? () => _write(p.after) : null,
        child: Text(
          widget.remove
              ? t.remove
              : widget.created
              ? t.create
              : widget.alreadyThere
              ? t.useTeam
              : t.join,
        ),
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
              : widget.remove
              ? t.removed(teamName(t, widget.link.channels.first))
              : t.joined(teamName(t, widget.link.channels.first)),
        ),
        const SizedBox(height: 12),
        Text(
          _isUndo
              ? t.undoneNote
              : _wentOn
              ? t.removedNote
              : t.joinedNote,
        ),
        const SizedBox(height: 24),
        if (_isNewTeam)
          FilledButton(onPressed: _invite, child: Text(t.invite))
        else
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.done),
          ),
        if (!_isUndo)
          if (_changedElsewhere) ...[
            const SizedBox(height: 16),
            Text(t.changedElsewhere),
          ] else
            ..._undo(t),
      ];
    }
    final hasOld = r == WriteResult.unchanged && _from!.sameAs(_before!);
    return [
      Semantics(
        liveRegion: true,
        child: Text(switch (r) {
          WriteResult.unchanged when hasOld => t.writeUnchanged,
          WriteResult.unchanged
              when _wanted != null && _from!.sameAs(_wanted!) =>
            t.undoFailed,
          // Half changed by an earlier try, and still like that.
          WriteResult.unchanged => t.writePartly,
          WriteResult.different => t.writePartly,
          _ => t.writeUnsure,
        }),
      ),
      const SizedBox(height: 12),
      Semantics(liveRegion: true, child: Text(_now(t))),
      const SizedBox(height: 24),
      if (_changedElsewhere)
        Text(t.changedElsewhere)
      else
        FilledButton(
          onPressed: _canWrite ? () => _write(_target!) : null,
          child: Text(t.tryAgain),
        ),
      if (!hasOld && !_isUndo && !_changedElsewhere) ..._undo(t),
      ..._close(context),
    ];
  }

  /// What the device says about itself at this moment.
  String _now(L10n t) {
    final main = _canWrite ? c.data!.settings.main : null;
    if (main == null) return t.nowUnknown;
    final plan = _plan(_before!);
    final name = teamNameIn(t, plan, main.settings);
    return c.unsaved ? t.nowUnsaved(name) : t.nowInUse(name);
  }

  List<Widget> _undo(L10n t) => [
    const SizedBox(height: 8),
    OutlinedButton(
      onPressed: _canWrite ? () => _write(_before!) : null,
      child: Text(t.undo),
    ),
    const SizedBox(height: 8),
    Text(
      // Removing did not restart the device, so say that this does.
      widget.remove ? '${t.undoNote}\n${t.undoRestarts}' : t.undoNote,
      textAlign: TextAlign.center,
      style: TextStyle(color: MeshColors.of(context).muted),
    ),
  ];
}
