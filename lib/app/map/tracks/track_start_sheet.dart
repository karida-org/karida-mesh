import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../backup/backup_scope.dart';
import '../../sideways.dart';
import '../sheet_title.dart';
import 'track_pace.dart';
import 'track_rest.dart';
import 'track_text.dart';

/// Before each recording: how exactly. The first time also what a recording
/// means, before the phone asks for the location ([explain]). Null: do not
/// start.
Future<TrackChoice?> showTrackStart(
  BuildContext context, {
  required TrackChoice choice,
  required DevicePace? device,
  required bool explain,
  required bool rests,
}) => showPanel<TrackChoice>(
  context,
  builder: (_) => _Start(choice, device, explain: explain, rests: rests),
);

class _Start extends StatefulWidget {
  const _Start(
    this.choice,
    this.device, {
    required this.explain,
    required this.rests,
  });
  final TrackChoice choice;
  final DevicePace? device;
  final bool explain, rests;

  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  late TrackChoice _choice = _pace(widget.choice) == null
      ? TrackChoice.detailed
      : widget.choice;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  TrackPace? _pace(TrackChoice c) => c.pace ?? widget.device?.pace;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final side = isSideways(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(t.recordTrack),
            Flexible(
              // The button stays at the bottom beside the map.
              fit: side ? FlexFit.tight : FlexFit.loose,
              // Always with its bar: with large letters there is more below.
              child: Scrollbar(
                controller: _scroll,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(right: 8),
                  // Draws the lines between the choices, so that they end
                  // where the list ends.
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.explain) ..._about(t, m),
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: Semantics(
                            header: true,
                            child: Text(
                              t.paceTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        RadioGroup<TrackChoice>(
                          groupValue: _choice,
                          onChanged: (c) => setState(() => _choice = c!),
                          child: Column(
                            children: [
                              for (final c in TrackChoice.values) _row(t, m, c),
                            ],
                          ),
                        ),
                        if (widget.rests && TrackRest.fits(_pace(_choice)!))
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              t.paceRest(paceTime(t, _pace(_choice)!.longest)),
                              style: TextStyle(color: m.muted, fontSize: 14),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, _choice),
              icon: const Icon(Icons.route_rounded),
              label: Text(t.startRecording),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(L10n t, MeshColors m, TrackChoice c) {
    final pace = _pace(c);
    final note = switch (c) {
      TrackChoice.detailed => t.paceDetailedNote,
      TrackChoice.balanced => t.paceBalancedNote,
      TrackChoice.longBattery => t.paceLongNote,
      TrackChoice.device => switch (widget.device) {
        null => t.paceDeviceNone,
        DevicePace(limit: DeviceLimit.fixedTimes) => t.paceDeviceFixed,
        DevicePace(limit: DeviceLimit.rare) => t.paceDeviceRare(
          paceTime(t, DevicePace.mostTime),
        ),
        DevicePace(limit: DeviceLimit.far) => t.paceDeviceFar(
          DevicePace.mostMetres,
        ),
        _ => pace!.rough ? t.paceDeviceRough : t.paceDeviceNote,
      },
    };
    return RadioListTile<TrackChoice>(
      value: c,
      enabled: pace != null,
      contentPadding: EdgeInsets.zero,
      shape: Border(top: BorderSide(color: m.line)),
      title: Text(switch (c) {
        TrackChoice.detailed => t.paceDetailed,
        TrackChoice.balanced => t.paceBalanced,
        TrackChoice.longBattery => t.paceLong,
        TrackChoice.device => t.paceDevice,
      }, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        pace == null ? note : '${paceValues(t, pace)}\n$note',
        style: TextStyle(color: m.muted),
      ),
    );
  }

  /// The first sentence is there for the rules of Google Play: "location" and
  /// "closed or not in use", before the phone asks for it.
  List<Widget> _about(L10n t, MeshColors m) => [
    Text(t.trackLocationUse),
    const SizedBox(height: 12),
    for (final (icon, title, more) in [
      (Icons.my_location_rounded, t.trackPlaceOnly, t.trackPlaceOnlyMore),
      if (BackupScope.isOn(context))
        (Icons.lock_outline_rounded, t.backupTrack, t.backupTrackMore)
      else
        (Icons.lock_outline_rounded, t.trackStays, t.trackStaysMore),
      (Icons.battery_std_rounded, t.trackBattery, t.trackBatteryMore),
    ])
      ListTile(
        contentPadding: EdgeInsets.zero,
        shape: Border(top: BorderSide(color: m.line)),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(more, style: TextStyle(color: m.muted)),
      ),
    Divider(color: m.line, height: 20),
  ];
}
