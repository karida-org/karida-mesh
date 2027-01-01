import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../proto/meshtastic/mesh.pb.dart';
import '../proto/meshtastic/portnums.pbenum.dart';
import 'device_settings.dart';
import 'place.dart';
import 'radio_session.dart';
import 'radio_snapshot.dart';

/// What came back from a device that was asked for its position.
enum AskResult {
  /// Nothing so far.
  nothing,

  /// It has the request, but sends no position. It has answered somebody a
  /// short time ago.
  resting,

  /// It has the request, but does not know its position or does not share it.
  noPlace,

  /// The own device did not send the request.
  notSent,

  answered,
}

/// The question "Where is it now?" for one device.
class PlaceAsk {
  PlaceAsk._(this.num, this.next);
  final int num;

  /// When it was asked in this round.
  final asks = <DateTime>[];

  /// When it is asked next. Null while an answer can still come, and at the
  /// end.
  DateTime? next;

  /// The best that came back in this round.
  AskResult result = AskResult.nothing;

  /// All tries are over, or the answer is there.
  bool over = false;

  /// The position in the answer.
  Place? place;

  /// The answer came over the internet (MQTT), and not only by radio.
  bool viaInternet = false;

  /// An answer can still come to the last request.
  bool get waits => !over && next == null && !_refused;
  final _ids = <int>{};
  int _failed = 0;

  /// The last request was answered, without a position.
  bool _refused = false;
  DateTime? _until;
}

/// Asks devices for their position, again and again until one answers.
///
/// How the firmware behaves (read in 2.7.15):
/// - After an answer a device does not answer for 3 minutes. It still confirms
///   that the request arrived.
/// - Without a position it reports NO_RESPONSE.
/// - The own device drops a request that comes less than 10 seconds after the
///   one before.
/// - Requests and answers use the key of the channel. So every device of the
///   team passes them on, also over the internet (MQTT) if it does that.
class PlaceRequests extends ChangeNotifier {
  PlaceRequests({
    this.patience = const Duration(seconds: 60),
    this.rest = const Duration(seconds: 185),
    this.space = const Duration(seconds: 11),
    this.forget = const Duration(minutes: 15),
    this.tries = 3,
  });

  /// How long an answer can take.
  final Duration patience;

  /// From one request to the next one to the same device.
  final Duration rest;

  /// From one request to the next one to any device.
  final Duration space;

  /// A request that could not go out for this long is not sent any more.
  final Duration forget;
  final int tries;

  RadioSession? _session;
  StreamSubscription<MeshPacket>? _packets;
  StreamSubscription<QueueStatus>? _queue;
  final _asks = <int, PlaceAsk>{};

  /// When each device has answered last.
  final _answers = <int, DateTime>{};
  DateTime? _lastSent;
  Timer? _timer;
  bool _sending = false;
  bool _disposed = false;
  final _random = Random.secure();

  PlaceAsk? of(int num) => _asks[num];

  /// Another device of the user is used now, or none.
  void use(RadioSession? s) {
    if (s == _session) return;
    _session?.removeListener(_tick);
    unawaited(_packets?.cancel());
    unawaited(_queue?.cancel());
    _session = s;
    _packets = s?.packetStream.listen(_onPacket);
    _queue = s?.queueStream.listen(_onQueue);
    s?.addListener(_tick);
    _lastSent = null;
    _asks.clear();
    _changed();
  }

  /// A new round. Only after a tap of the user.
  void ask(int num) {
    // The own device would take it as a position from the phone.
    if (num == _session?.snapshot?.nodeNum) return;
    final old = _asks[num];
    if (old != null && !old.over) return;
    final now = DateTime.now();
    // Also after a round without an answer: it may have got lost.
    final free = [?_answers[num], ?old?.asks.lastOrNull]
        .map((d) => d.add(rest))
        .where((d) => d.isAfter(now))
        .fold(now, (a, b) => b.isAfter(a) ? b : a);
    _asks[num] = PlaceAsk._(num, free);
    _changed();
  }

  void stop(int num) {
    final a = _asks[num];
    if (a == null) return;
    // Remembers when it was asked last.
    if (a.asks.lastOrNull case final last?) {
      final before = _answers[num];
      if (before == null || last.isAfter(before)) _answers[num] = last;
    }
    _asks.remove(num);
    _changed();
  }

  /// The device may have become free, without telling.
  void wake() => _tick();

  void _changed() {
    if (_disposed) return;
    notifyListeners();
    _tick();
  }

  void _tick() {
    if (_disposed) return;
    _timer?.cancel();
    final now = DateTime.now();
    var changed = false;
    for (final a in _asks.values) {
      if (a._until case final end? when !now.isBefore(end)) {
        a._until = null;
        if (a.asks.length >= tries) {
          a.over = true;
        } else {
          a.next = a.asks.last.add(rest);
        }
        changed = true;
      }
    }
    // The connection was away for long. Nobody waits for the answer any more.
    final s = _session;
    final ready =
        s != null &&
        s.state == RadioState.ready &&
        !s.changing &&
        s.snapshot!.canSend;
    for (final a in _asks.values) {
      final next = a.next;
      if (ready && next != null && now.difference(next) > forget) {
        a
          ..over = true
          ..next = null;
        if (a.result == AskResult.nothing) a.result = AskResult.notSent;
        changed = true;
      }
    }
    if (changed) notifyListeners();
    final waiting =
        _asks.values.where((a) => !a.over && a.next != null).toList()
          ..sort((a, b) => a.next!.compareTo(b.next!));
    final free = _lastSent?.add(space);
    DateTime? wake;
    void at(DateTime d) {
      if (wake == null || d.isBefore(wake!)) wake = d;
    }

    for (final a in _asks.values) {
      if (a._until case final end?) at(end);
    }
    // Without a connection, the session wakes us when it is back.
    if (waiting.isNotEmpty && !_sending && ready) {
      final first = waiting.first;
      final due = free != null && free.isAfter(first.next!)
          ? free
          : first.next!;
      due.isAfter(now) ? at(due) : unawaited(_send(s, first));
    }
    if (wake case final d?) {
      final wait = d.difference(now);
      _timer = Timer(wait < _shortest ? _shortest : wait, _tick);
    }
  }

  static const _shortest = Duration(milliseconds: 1);

  Future<void> _send(RadioSession s, PlaceAsk a) async {
    _sending = true;
    final data = s.snapshot!;
    // The device would change channel 0 to the one it knows.
    final known = data.channelOf[a.num];
    final channel = data.channels.containsKey(known)
        ? known!
        : data.main!.index;
    final id = 1 + _random.nextInt(0x7ffffffe);
    final now = DateTime.now();
    _lastSent = now;
    a
      .._ids.add(id)
      ..asks.add(now)
      ..next = null
      .._refused = false
      ..result = a.result == AskResult.notSent ? AskResult.nothing : a.result
      .._until = now.add(patience);
    notifyListeners();
    try {
      await s.send(
        MeshPacket(
          to: a.num,
          channel: channel,
          id: id,
          wantAck: true,
          hopLimit: data.hopLimit,
          decoded: Data(
            portnum: PortNum.POSITION_APP,
            wantResponse: true,
            payload: ownPlace(data, channel).writeToBuffer(),
          ),
        ),
      );
    } catch (_) {
      // The connection has just ended. This one does not count.
      a
        ..asks.remove(now)
        ..next = now
        .._until = null;
      // But not without end: it may have reached the device all the same.
      if (++a._failed >= tries) {
        a
          ..over = true
          ..next = null;
        if (a.result == AskResult.nothing) a.result = AskResult.notSent;
      }
    } finally {
      _sending = false;
      _changed();
    }
  }

  /// Everybody who hears the request takes the position in it as the newest of
  /// our device. An empty one would delete what they know. So it is the last
  /// position of the device, as exact as this channel may have it. Empty if
  /// the channel does not get any. Others cannot read the request.
  @visibleForTesting
  static Position ownPlace(RadioSnapshot data, int channel) {
    final place = data.self?.place;
    final bits = DeviceSettings.sentPrecision(
      data.settings.channels[channel].settings,
    );
    if (place == null || bits <= 0) return Position();
    final time = switch (place.time) {
      final time? => time.millisecondsSinceEpoch ~/ 1000,
      null => null,
    };
    return Position(
      latitudeI: _rough((place.lat * 1e7).round(), bits),
      longitudeI: _rough((place.lon * 1e7).round(), bits),
      // Only a time from the satellites is a timestamp. Others do not set
      // their clock to the other one, because it has no location source.
      timestamp: place.isSeen ? time : null,
      time: place.isSeen ? null : time,
      precisionBits: bits,
    );
  }

  /// The middle of the square, as the firmware does it.
  static int _rough(int v, int bits) =>
      bits >= 32 ? v : (v >> (32 - bits) << (32 - bits)) + (1 << (31 - bits));

  void _onPacket(MeshPacket p) {
    if (!p.hasDecoded()) return;
    switch (p.decoded.portnum) {
      case PortNum.POSITION_APP:
        _onPlace(p);
      case PortNum.ROUTING_APP:
        _onRouting(p);
      default:
        break;
    }
  }

  void _onPlace(MeshPacket p) {
    final a = _asks[p.from];
    if (a == null || a.result == AskResult.answered) return;
    final mine = a._ids.contains(p.decoded.requestId);
    // A late answer still counts.
    if (a.over && !mine) return;
    final Place? place;
    try {
      place = Place.of(
        Position.fromBuffer(p.decoded.payload),
        received: RadioSnapshot.timeOf(p.rxTime) ?? DateTime.now(),
      );
    } catch (_) {
      return; // Not readable: the next try can work.
    }
    if (mine) _answers[p.from] = DateTime.now();
    if (place == null) {
      if (mine) _noPlace(a);
      return;
    }
    // It may also send its position by itself. But a packet can have waited in
    // the own device, so that one has to be newer than the question.
    final first = a.asks.firstOrNull;
    if (!mine && (first == null || !(place.time?.isAfter(first) ?? false))) {
      return;
    }
    a
      ..result = AskResult.answered
      ..place = place
      ..viaInternet = p.viaMqtt
      ..over = true
      ..next = null
      .._until = null;
    _changed();
  }

  void _onRouting(MeshPacket p) {
    final a = _asks.values
        .where((a) => a._ids.contains(p.decoded.requestId))
        .firstOrNull;
    if (a == null || a.over) return;
    final Routing_Error error;
    try {
      final r = Routing.fromBuffer(p.decoded.payload);
      if (!r.hasErrorReason()) return;
      error = r.errorReason;
    } catch (_) {
      return;
    }
    // From the own device: somebody has passed it on, or nobody has. Neither
    // tells anything about the one we asked.
    if (p.from != a.num) {
      if (_refusals.contains(error)) _notSent(a);
      return;
    }
    if (error == Routing_Error.NONE) {
      // Can come before the answer. So it still waits for that.
      if (a.result == AskResult.nothing) _report(a, AskResult.resting);
    } else if (error == Routing_Error.NO_RESPONSE) {
      _noPlace(a);
    }
  }

  void _noPlace(PlaceAsk a) {
    a._refused = true;
    _report(a, AskResult.noPlace);
  }

  static const _refusals = {
    Routing_Error.DUTY_CYCLE_LIMIT,
    Routing_Error.NO_INTERFACE,
    Routing_Error.NO_CHANNEL,
    Routing_Error.RATE_LIMIT_EXCEEDED,
  };

  void _onQueue(QueueStatus q) {
    if (q.res == 0) return;
    final a = _asks.values.where((a) => a._ids.contains(q.meshPacketId));
    if (a.isNotEmpty && !a.first.over) _notSent(a.first);
  }

  /// Does not hide that an earlier one has arrived.
  void _notSent(PlaceAsk a) {
    if (a.result == AskResult.nothing) _report(a, AskResult.notSent);
  }

  void _report(PlaceAsk a, AskResult r) {
    a.result = r;
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _session?.removeListener(_tick);
    unawaited(_packets?.cancel());
    unawaited(_queue?.cancel());
    super.dispose();
  }
}
