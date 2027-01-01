import '../data/message.dart';
import '../l10n/app_localizations.dart';
import '../proto/meshtastic/channel.pb.dart';
import '../radio/device_settings.dart';
import '../radio/frequency_slot.dart';
import '../radio/place.dart';
import '../team/join_plan.dart';
import '../team/team_link.dart';
import 'my_device.dart';

String teamName(L10n t, ChannelSettings s) => s.name.isNotEmpty
    ? s.name
    : DeviceSettings.isPublic(s)
    ? t.standardChannel
    : t.unnamedTeam;

/// How far a message of ours came.
String deliveryText(L10n t, Message m) => switch (m.delivery!) {
  Delivery.sending => t.dSending,
  Delivery.sent => t.dSent,
  Delivery.passedOn => t.dPassedOn,
  Delivery.received => t.dReceived,
  Delivery.failed => m.talk.startsWith('c:') ? t.dFailedTeam : t.dFailedPerson,
};

/// The team a device is set to, also while it is away.
String teamOf(L10n t, MyDevice d) => d.channelName.isNotEmpty
    ? d.channelName
    : d.isPublic
    ? t.standardChannel
    : t.unnamedTeam;

/// The same, and which one is meant if two channels have this name.
String teamNameIn(L10n t, JoinPlan p, ChannelSettings s) {
  final name = teamName(t, s);
  if (!p.isAmbiguous(s)) return name;
  return p.isNew(s) ? t.newOne(name) : t.oldOne(name);
}

String linkProblem(L10n t, LinkProblem p) => switch (p) {
  LinkProblem.notAnInvitation => t.notAnInvitation,
  LinkProblem.damaged => t.linkDamaged,
  LinkProblem.otherCountry => t.otherCountry,
  LinkProblem.unusualRadio => t.unusualRadio,
};

/// How exact a shared position is, or null if it is practically exact. The
/// numbers are the ones the Meshtastic apps show.
String? accuracy(int precision) {
  if (precision >= 20) return null;
  final metres = Place.halfSquare(precision);
  return metres >= 1000
      ? '${(metres / 1000).toStringAsFixed(metres < 10000 ? 1 : 0)} km'
      : '${metres.round()} m';
}

/// Null if this app does not know the settings.
String? radioText(L10n t, DeviceSettings d) {
  final slot = d.slot;
  if (slot == null) return null;
  return t.slotOnly(presets[d.lora.modemPreset]!.name, slot);
}
