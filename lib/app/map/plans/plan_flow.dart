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

  /// The open plan, and the thing with the open panel: one of its points, or
  /// what the team has under this number.
  String? _id, _point;
  int? _sent;

  /// Null also if it was deleted in Karida Cloud, or the person signed out.
  Plan? get plan => _plans?.find(_id);

  /// The point with the open panel.
  PlanPoint? get point => plan?.point(_point);

  /// With the open panel: what the team has, where the plan has nothing.
  TeamWaypoint? get sent =>
      _sent == null ? null : left.where((w) => w.own == _sent).firstOrNull;

  bool get hasPanel => point != null || sent != null;

  /// Call it before each look. The plan or the team's waypoint may have
  /// changed: the panel then shows the same point in its new state, and never
  /// opens by itself later.
  void settle() {
    if (_sent case final own? when sent == null) {
      _sent = null;
      _point = c.sentToTeamAs(own) == null ? null : pointOf(own)?.id;
    } else if (_point case final id? when point == null) {
      _sent = _plans?.numberOf(_id ?? '', id);
      _point = null;
      if (sent == null) _sent = null;
    }
    if (_id != null && plan == null) _id = null;
  }

  void show(String id) {
    _id = id;
    _point = _sent = null;
    notifyListeners();
  }

  void close() {
    _id = _point = _sent = null;
    notifyListeners();
  }

  void choose(String point) {
    _point = point;
    _sent = null;
    notifyListeners();
  }

  void chooseSent(int own) {
    _sent = own;
    _point = null;
    notifyListeners();
  }

  void closePanel() {
    if (_point == null && _sent == null) return;
    _point = _sent = null;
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
          // Short, because long names are cut off on the map.
          name: t.planOldPlace,
          spoken: w.name.isEmpty ? null : t.planOldPlaceOf(w.name),
          kind: w.kind,
          team: true,
        ),
  ];

  int? get selectedPin {
    if (sent case final w?) return Pin.teamId(w.id);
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
