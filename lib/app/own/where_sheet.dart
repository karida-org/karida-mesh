import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/place_requests.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import '../app_controller.dart';
import '../map/geo.dart';
import '../map/map_text.dart';
import '../map/sheet_title.dart';
import '../person_list.dart';
import 'own_text.dart';
import 'own_trackers.dart';

/// How far the question "Where is it now?" is. Closing it stops nothing.
Future<void> showWhere(
  BuildContext context,
  AppController c,
  Tracker d, {
  required ValueNotifier<Spot?> own,
}) {
  // While the sheet goes away after "stop", it stays as it was.
  PlaceAsk? last;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).cardTheme.color,
    builder: (_) => ListenableBuilder(
      listenable: Listenable.merge([c, c.requests, own]),
      builder: (context, _) => WhereSheet(
        c,
        d,
        ask: last ?? c.requests.of(d.num),
        own: own.value,
        onStop: () {
          last = c.requests.of(d.num);
          Navigator.pop(context);
          c.requests.stop(d.num);
        },
      ),
    ),
  );
}

class WhereSheet extends StatelessWidget {
  const WhereSheet(
    this.c,
    this.d, {
    required this.ask,
    required this.own,
    required this.onStop,
    super.key,
  });
  final AppController c;
  final Tracker d;
  final PlaceAsk? ask;
  final VoidCallback onStop;

  /// Where the phone is, if that is known.
  final Spot? own;

  static const _big = TextStyle(fontSize: 19, fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final a = ask;
    final p = peerOf(c, d);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: switch (a) {
            null => _nothing(t, p),
            PlaceAsk(over: false) => _running(context, t, a),
            PlaceAsk(result: AskResult.answered) => _answer(context, t, a),
            _ => _none(context, t, p, a),
          },
        ),
      ),
    );
  }

  /// Stopped, for example because another device is used now.
  List<Widget> _nothing(L10n t, Peer p) => [
    SheetTitle(d.name),
    Text(heardText(t, p.lastHeard)),
    _again(t, t.where),
  ];

  List<Widget> _running(BuildContext context, L10n t, PlaceAsk a) {
    final next = switch (a.next) {
      null => null,
      _ when !c.isReady => t.whereOffline,
      final time when a.asks.isNotEmpty => t.whereNext(
        clockText(context, time),
      ),
      final time when time.difference(DateTime.now()).inSeconds > 20 =>
        t.whereFirst(clockText(context, time)),
      // Another device was asked a moment ago.
      _ => t.whereSoon,
    };
    final result = switch (a.result) {
      AskResult.resting => a.waits ? t.whereReached : t.whereRests,
      AskResult.noPlace => t.whereUnknown,
      AskResult.notSent => t.whereNotSent,
      AskResult.nothing when a.asks.isNotEmpty && !a.waits => t.whereNothing,
      _ => null,
    };
    return [
      SheetTitle(t.whereTitle(d.name)),
      const LinearProgressIndicator(),
      Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (a.asks.isNotEmpty) Text(_asked(context, t, a)),
            if (a.waits && a.result != AskResult.noPlace) ...[
              Text(t.whereWaiting, style: _big),
              Text(
                t.whereMinute,
                style: TextStyle(color: MeshColors.of(context).muted),
              ),
            ],
            if (result != null) _note(context, result),
            if (next != null)
              Text(next, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      OutlinedButton(onPressed: onStop, child: Text(t.whereStop)),
    ];
  }

  List<Widget> _answer(BuildContext context, L10n t, PlaceAsk a) {
    final place = a.place!;
    final away = own == null ? null : awayText(t, own!, place);
    return [
      SheetTitle(d.name),
      Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(t.whereAnswer),
            Text(sentText(t, place), style: _big),
            if (away != null) Text(away),
            if (a.viaInternet) Text(t.whereInternet),
          ],
        ),
      ),
      if (!place.isSeen) _note(context, t.whereOld),
      _toMap(t.showOnMap),
    ];
  }

  List<Widget> _none(BuildContext context, L10n t, Peer p, PlaceAsk a) {
    final place = p.place;
    final away = own == null || place == null ? null : awayText(t, own!, place);
    return [
      SheetTitle(
        a.result == AskResult.noPlace ? t.whereNonePlace : t.whereNone,
      ),
      Text(heardText(t, p.lastHeard), style: _big),
      if (place != null) Text([sentText(t, place), ?away].join('\n')),
      if (a.asks.isNotEmpty) Text(_asked(context, t, a)),
      _note(context, switch (a.result) {
        AskResult.noPlace => t.whereUnknown,
        AskResult.resting => t.whereReached,
        AskResult.notSent => t.whereNotSent,
        _ => t.whereValley,
      }),
      if (place != null) _toMap(t.whereToLast),
      _again(t, t.whereAgain),
    ];
  }

  static String _asked(BuildContext context, L10n t, PlaceAsk a) =>
      a.asks.length == 1 && !a.over
      ? t.whereAsked(clockText(context, a.asks.single))
      : t.whereTimes(
          a.asks.length,
          [for (final time in a.asks) clockText(context, time)]
              .join(t.localeName == 'ja' ? '、' : ', '),
        );

  Widget _toMap(String text) => FilledButton.icon(
    onPressed: () => c.showOnMap.value = [d.num],
    icon: const Icon(Icons.map_outlined),
    label: Text(text),
  );

  Widget _again(L10n t, String text) => OutlinedButton(
    onPressed: c.canSend ? () => c.requests.ask(d.num) : null,
    child: Text(c.canSend ? text : t.whereConnect),
  );

  static Widget _note(BuildContext context, String text) => DecoratedBox(
    decoration: BoxDecoration(
      color: MeshColors.of(context).skyTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(text),
    ),
  );
}
