import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/place.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import '../app_controller.dart';
import '../map/map_text.dart';
import '../person_list.dart';
import '../widgets.dart';
import 'own_trackers.dart';

extension TrackerKindView on TrackerKind {
  IconData get icon => switch (this) {
    TrackerKind.person => Icons.person_outline_rounded,
    TrackerKind.animal => Icons.pets_rounded,
    TrackerKind.thing => Icons.backpack_outlined,
    TrackerKind.relay => Icons.cell_tower_rounded,
  };

  String word(L10n t) => switch (this) {
    TrackerKind.person => t.ownPerson,
    TrackerKind.animal => t.ownAnimal,
    TrackerKind.thing => t.ownThing,
    TrackerKind.relay => t.ownRelay,
  };
}

/// 10:38, as the phone writes it.
String clockText(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// What is known about a device of the user at the moment.
Peer peerOf(AppController c, Tracker d) =>
    c.peers[d.num] ?? Peer(d.num, name: d.name);

/// Nothing was heard for a long time.
bool isSilent(Peer p) =>
    p.lastHeard == null ||
    DateTime.now().difference(p.lastHeard!) > const Duration(minutes: 30);

bool isLow(Peer p) => p.battery != null && p.battery! <= 20;

/// Says when the position was sent, if only that is known.
String sentText(L10n t, Place p) => switch (p.time) {
  final time? when !p.isSeen => t.ownPlaceSent(ageText(t, time)),
  _ => placeText(t, p),
};

String heardAndBattery(L10n t, Peer p) => [
  heardText(t, p.lastHeard),
  if (p.battery case final b?) batteryText(t, b),
].join(' · ');

class TrackerIcon extends StatelessWidget {
  const TrackerIcon(this.kind, {super.key});
  final TrackerKind kind;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 20,
    backgroundColor: MeshColors.of(context).skyTint,
    child: Icon(
      kind.icon,
      size: 22,
      color: Theme.of(context).colorScheme.onSurface,
      semanticLabel: kind.word(L10n.of(context)),
    ),
  );
}
