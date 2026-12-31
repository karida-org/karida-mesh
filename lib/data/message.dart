/// How far a message of ours came. We only say what the radio really knows.
enum Delivery {
  /// On its way from the phone to our device.
  sending,

  /// Our device has it and sends it.
  sent,

  /// To the team: another device was heard repeating it. More is not known.
  passedOn,

  /// To one person: their device confirmed it. Not the same as "read".
  received,

  /// Nobody answered, or our device refused it.
  failed,
}

class Message {
  const Message({
    required this.id,
    required this.packetId,
    required this.talk,
    required this.from,
    required this.text,
    required this.time,
    this.delivery,
    this.waypoint,
  });

  final int id;
  final int packetId;

  /// The conversation, see [Talk].
  final String talk;
  final int from;
  final String text;
  final DateTime time;

  /// The number of a waypoint of the team, for a message that brought one.
  final int? waypoint;

  /// Only for our own messages.
  final Delivery? delivery;
  bool get isMine => delivery != null;
}

/// Names of conversations in the database.
abstract final class Talk {
  static String channel(String channelId) => 'c:$channelId';

  /// Belongs to the own device too: another device has other private messages.
  static String person(int own, int peer) => 'p:$own:$peer';

  /// The other person, or null for a channel.
  static int? peerOf(String talk) =>
      talk.startsWith('p:') ? int.tryParse(talk.split(':').last) : null;
}
