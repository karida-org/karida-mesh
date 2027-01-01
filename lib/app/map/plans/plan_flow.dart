import 'package:flutter/foundation.dart';

import '../../../data/plan.dart';
import '../../../data/team_waypoint.dart';
import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../app_controller.dart';
import '../../plans/plans_controller.dart';
import '../geo.dart';
import '../map_input.dart';

/// What the map shows of the plans: one whole plan, if the user opened it, and
/// always the points of plans that the team has.
class PlanFlow extends ChangeNotifier {
  PlanFlow(this.c);
  final AppController c;

  PlansController? _plans;
  PlansController? get plans => _plans;
  set plans(PlansController? v) {
    if (v == _plans) return;
    _plans?.removeListener(notifyListeners);
    _plans = v?..addListener(notifyListeners);
  }

  String? _id, _point;

  /// Null also if it was deleted in Karida Cloud, or the person signed out.
  Plan? get plan => _plans?.find(_id);

  /// The point with the open panel.
  PlanPoint? get point => plan?.point(_point);

  void show(String id) {
    _id = id;
    _point = null;
    notifyListeners();
  }

  void close() {
    _id = _point = null;
    notifyListeners();
  }

  void choose(String point) {
    _point = point;
    notifyListeners();
  }

  void closePoint() {
    if (_point == null) return;
    _point = null;
    notifyListeners();
  }

  Waypoint waypoint(PlanPoint p) => _plans!.waypoint(plan!, p);

  /// Shows the one that was sent as [own], if it is in the open plan.
  PlanPoint? pointOf(int own) => switch (_plans?.origin(own)) {
    (final from, final point?) when from.id == plan?.id => point,
    _ => null,
  };

  /// Points of plans that the team sees at a place where the open plan has
  /// nothing. Without an open plan all of them.
  List<TeamWaypoint> get left => [
    for (final w in c.teamWaypoints)
      if (w.isOfPlan && c.sentToTeamAs(w.own!)?.id == w.id)
        if (pointOf(w.own!) case final p?) ...[
          if (w.isElsewhere(waypoint(p))) w,
        ] else
          w,
  ];

  List<Pin> pins(L10n t) => [
    if (plan case final plan?)
      for (final (i, p) in plan.points.indexed)
        Pin.ofPlan(
          i,
          p,
          team: switch (c.sentToTeam(waypoint(p))) {
            null => false,
            final sent => !sent.isElsewhere(waypoint(p)),
          },
        ),
    for (final w in left)
      if (pointOf(w.own!) == null)
        Pin.ofTeam(w)
      else
        Pin(
          Pin.teamId(w.id),
          Spot(w.lat, w.lon),
          name: t.planOldPlace,
          kind: w.kind,
          team: true,
        ),
  ];

  int? get selectedPin {
    final at = plan?.points.indexWhere((p) => p.id == _point) ?? -1;
    return at < 0 ? null : Pin.planId(at);
  }

  /// The point of the open plan with this pin.
  PlanPoint? pointOfPin(int pin) => plan?.points.indexed
      .where((x) => Pin.planId(x.$1) == pin)
      .firstOrNull
      ?.$2;

  @override
  void dispose() {
    plans = null;
    super.dispose();
  }
}
