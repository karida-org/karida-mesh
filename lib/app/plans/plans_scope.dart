import 'package:flutter/widgets.dart';

import 'plans_controller.dart';

/// Gives the plans to the screens. Builds without an account have none, and
/// then the app does not mention them.
class PlansScope extends InheritedNotifier<PlansController> {
  const PlansScope(PlansController? plans, {required super.child, super.key})
    : super(notifier: plans);

  static PlansController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlansScope>()?.notifier;
}
