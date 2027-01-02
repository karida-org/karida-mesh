import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Wider than high, with room for something beside the page: a phone or a
/// tablet held sideways. Then there is little height, so the tabs and the
/// panels are at the sides.
bool isSideways(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width > size.height && size.width >= 600;
}

/// How wide a panel beside the page is, with the camera of the phone if that
/// is on the same side.
double panelWidth(BuildContext context) =>
    min(336.0, MediaQuery.sizeOf(context).width / 2) +
    MediaQuery.paddingOf(context).right;

/// The corners and the shadow of a panel, at the bottom or beside the page.
class PanelSurface extends StatelessWidget {
  const PanelSurface({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = isSideways(context);
    return Material(
      color: Theme.of(context).cardTheme.color,
      elevation: side ? 6 : 0,
      borderRadius: side
          ? const BorderRadius.horizontal(left: Radius.circular(24))
          : const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      // The camera on the left is far away from here.
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: side,
        child: child,
      ),
    );
  }
}

/// A question or a choice: from below, or beside the page if the phone is
/// held sideways. Also changes its place when the phone is turned.
Future<T?> showPanel<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Color? barrierColor,
}) {
  final navigator = Navigator.of(context);
  final words = MaterialLocalizations.of(context);
  // What the user has chosen so far stays when the phone is turned.
  final content = GlobalKey();
  closePanels(context);
  return navigator.push(
    _PanelRoute<T>(
      builder: (x) => KeyedSubtree(key: content, child: builder(x)),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: words.scrimLabel,
      barrierOnTapHint: words.scrimOnTapHint(words.bottomSheetLabel),
      backgroundColor: Theme.of(context).cardTheme.color,
      modalBarrierColor:
          barrierColor ??
          Theme.of(context).bottomSheetTheme.modalBarrierColor ??
          Colors.black54,
    ),
  );
}

/// How many of them are open, also without a page that knows about it.
class OpenPanels extends ChangeNotifier {
  OpenPanels._();
  static final now = OpenPanels._();
  int _count = 0;
  DateTime? _tapped;

  bool get any => _count > 0;

  /// One was just closed by a tap next to it. The map below gets the same tap
  /// a moment later, and should not close something else then.
  bool get closedByTap =>
      _tapped != null &&
      DateTime.now().difference(_tapped!) < const Duration(milliseconds: 500);

  void _add(int n, {bool tell = true}) {
    _count += n;
    if (tell) notifyListeners();
  }
}

/// The user goes on with something else on the page beside them.
void closePanels(BuildContext context) =>
    Navigator.of(context).popUntil((r) => r is! _PanelRoute);

class _PanelRoute<T> extends ModalBottomSheetRoute<T> {
  _PanelRoute({
    required super.builder,
    required super.capturedThemes,
    required super.barrierLabel,
    required super.barrierOnTapHint,
    required super.backgroundColor,
    required super.modalBarrierColor,
  }) : super(isScrollControlled: true, useSafeArea: true);

  bool _counted = false;

  @override
  TickerFuture didPush() {
    _counted = true;
    OpenPanels.now._add(1);
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) _forget();
    return popped;
  }

  @override
  void dispose() {
    // Without a pop, for example when the whole app goes away. Then nobody may
    // draw anything.
    _forget(tell: false);
    super.dispose();
  }

  void _forget({bool tell = true}) {
    if (!_counted) return;
    _counted = false;
    OpenPanels.now._add(-1, tell: tell);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    if (!isSideways(context)) {
      return super.buildPage(context, animation, secondaryAnimation);
    }
    final panel = Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: panelWidth(context),
        height: double.infinity,
        child: SlideTransition(
          position: animation.drive(
            Tween(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
          ),
          // Read aloud when it opens, like the sheet at the bottom.
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: switch (Theme.of(context).platform) {
              TargetPlatform.iOS || TargetPlatform.macOS => '',
              _ => MaterialLocalizations.of(context).dialogLabel,
            },
            child: PanelSurface(child: Builder(builder: builder)),
          ),
        ),
      ),
    );
    return capturedThemes?.wrap(panel) ?? panel;
  }

  /// Beside the page there is none: the map can still be moved.
  @override
  Widget buildModalBarrier() => Builder(
    builder: (context) => isSideways(context)
        ? _TapOutside(onTap: () => _close(context))
        : super.buildModalBarrier(),
  );

  void _close(BuildContext context) {
    if (!isCurrent) return;
    OpenPanels.now._tapped = DateTime.now();
    Navigator.of(context).pop();
  }
}

/// Tells about a short tap, and leaves every touch to what lies below.
class _TapOutside extends StatefulWidget {
  const _TapOutside({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_TapOutside> createState() => _TapOutsideState();
}

class _TapOutsideState extends State<_TapOutside> {
  final _down = <int>{};
  PointerDownEvent? _first;

  void _end(PointerEvent e) {
    _down.remove(e.pointer);
    final first = _first;
    if (first?.pointer != e.pointer) return;
    _first = null;
    if (e is PointerUpEvent &&
        e.timeStamp - first!.timeStamp < kLongPressTimeout &&
        (e.position - first.position).distance < kTouchSlop) {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) {
      // A second finger: the user zooms.
      _first = _down.isEmpty ? e : null;
      _down.add(e.pointer);
    },
    onPointerUp: _end,
    onPointerCancel: _end,
    child: const SizedBox.expand(),
  );
}
