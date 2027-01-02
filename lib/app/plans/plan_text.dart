import 'dart:math';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/plan.dart';
import '../../l10n/app_localizations.dart';
import '../map/geo.dart';
import '../map/map_text.dart';
import '../map/waypoints/team_waypoint_panel.dart' show momentText;
import '../account/account_controller.dart';
import 'plans_controller.dart';

extension PlanWords on Plan {
  /// With the day of the week. The year only if it is another one.
  String dayText(L10n t) => switch (date) {
    null => t.planNoDay,
    final d =>
      (d.year == DateTime.now().year
              ? DateFormat.MMMMEEEEd(t.localeName)
              : DateFormat.yMMMMEEEEd(t.localeName))
          .format(d),
  };

  /// For a line with little room.
  String shortDay(L10n t) => DateFormat.MMMMd(t.localeName).format(date!);

  /// What is drawn: "4 points, 1 line, 1 area".
  String drawnText(L10n t) {
    final areas = shapes.where((s) => s.closed).length;
    final lines = shapes.length - areas;
    return _together(t, [
      if (points.isNotEmpty) t.planPoints(points.length),
      if (lines > 0) t.planLines(lines),
      if (areas > 0) t.planAreas(areas),
    ]);
  }

  /// How long the way is, if there is one.
  String lengthLine(L10n t) => metres < 10
      ? drawnText(t)
      : _together(t, [
          t.planLength(lengthText(metres)),
          if (points.isNotEmpty) t.planPoints(points.length),
        ]);

  static String _together(L10n t, List<String> parts) =>
      parts.isEmpty ? t.planEmpty : parts.reduce(t.planAnd);

  /// All lines together.
  double get metres {
    var sum = 0.0;
    for (final s in shapes) {
      if (s.closed) continue;
      for (var i = 1; i < s.way.length; i++) {
        sum += distance(_spot(s.way[i - 1]), _spot(s.way[i]));
      }
    }
    return sum;
  }

  List<Spot> get spots => [
    for (final p in points) Spot(p.lat, p.lon),
    for (final s in shapes)
      for (final x in s.way) _spot(x),
  ];

  /// The same with a spot at least every 500 m along lines and edges: a map has
  /// to be there for all of them, not only for the corners.
  List<Spot> get closeSpots => _close[this] ??= _findClose();

  /// Asked for with each step of a map that is being saved.
  static final _close = Expando<List<Spot>>();

  List<Spot> _findClose() {
    // Very long plans get fewer, so that the page stays fast.
    var all = 0.0;
    for (final s in shapes) {
      for (var i = 1; i < s.way.length; i++) {
        all += distance(_spot(s.way[i - 1]), _spot(s.way[i]));
      }
    }
    final step = max(500.0, all / 5000);
    return [
      for (final p in points) Spot(p.lat, p.lon),
      for (final s in shapes)
        for (final (i, x) in s.way.indexed) ...[
          if (i > 0) ..._between(_spot(s.way[i - 1]), _spot(x), step),
          _spot(x),
        ],
    ];
  }

  static Iterable<Spot> _between(Spot a, Spot b, double step) sync* {
    final parts = max(1, (distance(a, b) / step).ceil());
    for (var i = 1; i < parts; i++) {
      yield Spot(
        a.lat + (b.lat - a.lat) * i / parts,
        a.lon + (b.lon - a.lon) * i / parts,
      );
    }
  }

  static Spot _spot(({double lat, double lon}) x) => Spot(x.lat, x.lon);
}

/// When the plans were as in Karida Cloud.
String checkedText(L10n t, DateTime at) =>
    DateUtils.isSameDay(at, DateTime.now())
    ? t.plansToday(momentText(t, at))
    : momentText(t, at);

/// One line about all plans: most of all, which one is next.
String aboutPlans(L10n t, PlansController plans, AccountState? account) {
  if (!plans.isKept && plans.person() == null) {
    return switch (account) {
      AccountState.loading => t.plansLoading,
      AccountState.signedIn => t.setupShort,
      _ => t.plansSignIn,
    };
  }
  if (plans.coming.firstOrNull case final next?) {
    return t.planNext(next.shortDay(t), next.name);
  }
  return plans.checked == null && plans.others.isEmpty
      ? t.plansLoading
      : t.waypointCount(plans.others.length);
}
