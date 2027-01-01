import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../team/team_link.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'page_width.dart';
import 'qr_view.dart';
import 'team_text.dart';
import 'widgets.dart';

/// The invitation to the team in use. The only place where a key leaves the
/// app, and only as this code and link.
class InviteScreen extends StatefulWidget {
  const InviteScreen(this.c, {this.created = false, super.key});
  final AppController c;

  /// The team was made just now.
  final bool created;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  bool _newDevice = false;

  /// For the official Meshtastic app instead of this one.
  bool _official = false;

  Future<void> _share(BuildContext button, Uri link) async {
    // An iPad shows the menu next to the button.
    final box = button.findRenderObject()! as RenderBox;
    await SharePlus.instance.share(
      ShareParams(
        text: '$link',
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.invite)),
      body: PageArea(
        child: ListenableBuilder(
          listenable: widget.c,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: _content(context, t),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, L10n t) {
    if (!widget.c.isReady) return [Text(t.deviceNeeded)];
    final d = widget.c.data!.settings;
    final radio = radioText(t, d);
    final link = TeamLink.invite(d, replace: _newDevice && radio != null);
    if (link == null) return [Text(t.cannotInvite)];
    final uri = link.toUri(official: _official);
    return [
      DemoNote(widget.c, t.demoInvite),
      Text(
        t.inviteTo(teamName(t, d.main!.settings)),
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: MeshColors.of(context).heading,
        ),
      ),
      const SizedBox(height: 12),
      if (widget.created) ...[
        Semantics(liveRegion: true, child: Text(t.createdNote)),
        const SizedBox(height: 12),
      ],
      Text(
        t.inviteWarning,
        style: TextStyle(color: MeshColors.of(context).warning),
      ),
      const SizedBox(height: 16),
      Text(t.whichApp),
      const SizedBox(height: 8),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Karida Mesh')),
          ButtonSegment(value: true, label: Text('Meshtastic')),
        ],
        selected: {_official},
        onSelectionChanged: (v) => setState(() => _official = v.single),
      ),
      const SizedBox(height: 16),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: QrView('$uri', label: t.qrLabel),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        _official ? t.forMeshtastic : t.forKaridaMesh,
        style: TextStyle(color: MeshColors.of(context).muted),
      ),
      const SizedBox(height: 16),
      if (radio != null) ...[
        Text(t.inviteRadio(radio)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _newDevice,
          onChanged: (v) => setState(() => _newDevice = v),
          title: Text(t.forNewDevice),
          subtitle: Text(t.forNewDeviceNote),
        ),
      ],
      const SizedBox(height: 16),
      Builder(
        builder: (button) => FilledButton.icon(
          onPressed: () => _share(button, uri),
          icon: const Icon(Icons.share_rounded),
          label: Text(t.shareLink),
        ),
      ),
    ];
  }
}
