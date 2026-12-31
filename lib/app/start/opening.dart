import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import '../../theme/mesh_theme.dart';
import 'mark_painter.dart';

/// Covers the [child] after a fresh start until the mark is drawn and the name
/// has appeared. The app starts behind it and does not wait.
///
/// It begins with the three seeds, exactly like the still picture of the phone
/// before it (`splash.png`).
///
/// It is left out for people who asked their phone for less motion, and with a
/// screen reader, which would otherwise start on something that goes away.
class Opening extends StatefulWidget {
  const Opening({required this.skip, required this.child, super.key});

  /// Somebody tapped a notification or an invitation and wants to read.
  final List<ValueListenable<Object?>> skip;
  final Widget child;

  @override
  State<Opening> createState() => _OpeningState();
}

class _OpeningState extends State<Opening> with SingleTickerProviderStateMixin {
  /// All times below are in milliseconds.
  static const _all = 2800;
  static const _leaving = 300;

  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _all),
  );
  late final _taps = Listenable.merge(widget.skip);
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _over = widget.skip.any((s) => s.value != null);
    _taps.addListener(_end);
    _run.addStatusListener((s) {
      if (s.isCompleted) setState(() => _over = true);
    });
  }

  /// The phone can tell its settings after the first picture, so this looks at
  /// them each time.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_over) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _over = true;
      _run.stop();
    } else if (!_run.isAnimating) {
      _run.forward();
    }
  }

  /// At once: somebody wants to read a message.
  void _end() {
    if (_over) return;
    _run.stop();
    setState(() => _over = true);
  }

  /// After a tap: fades out.
  void _leave() {
    const last = (_all - _leaving) / _all;
    if (_over || _run.value >= last) return;
    _run
      ..value = last
      ..forward();
  }

  @override
  void dispose() {
    _taps.removeListener(_end);
    _run.dispose();
    super.dispose();
  }

  double _from(int start, int end, [Curve curve = Curves.linear]) =>
      Interval(start / _all, end / _all, curve: curve).transform(_run.value);

  /// Swells a little and goes back.
  double _seed(int start) {
    final t = _from(start, start + 350);
    return 1 + 0.25 * Curves.easeOut.transform(1 - (2 * t - 1).abs());
  }

  @override
  Widget build(BuildContext context) => Stack(
    textDirection: TextDirection.ltr,
    children: [
      Positioned.fill(key: const ValueKey('app'), child: widget.child),
      if (!_over)
        Positioned.fill(
          // The app behind it cannot be reached by other helpers either.
          child: BlockSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _leave,
              child: Semantics(
                label: 'Karida Mesh',
                child: ExcludeSemantics(
                  child: AnimatedBuilder(animation: _run, builder: _picture),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _picture(BuildContext context, _) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final name = _from(1500, 1950, Curves.easeOut);
    // The size of the mark in the phone's still picture.
    const mark = 208.3;
    return Opacity(
      opacity: 1 - _from(_all - _leaving, _all, Curves.easeIn),
      child: ColoredBox(
        color: dark ? KaridaDarkColors.ground : KaridaLightColors.ground,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              // Makes room for the name.
              offset: Offset(0, -26 * _from(1350, 1900, Curves.easeInOut)),
              child: CustomPaint(
                size: const Size.square(mark),
                painter: MarkPainter(
                  seeds: [_seed(50), _seed(200), _seed(350)],
                  line: _from(350, 750, Curves.easeOut),
                  lineShown: 1 - _from(1350, 1650),
                  bean: _from(600, 1300, Curves.easeInOut),
                  signal: _from(1150, 1700, Curves.easeOut),
                  leaf: dark ? KaridaDarkColors.leaf : KaridaLightColors.leaf,
                  sky: dark ? KaridaDarkColors.sky : KaridaLightColors.sky,
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, 104 + 12 * (1 - name)),
              child: Opacity(
                opacity: name,
                child: Text(
                  'Karida Mesh',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: 'MPLUSRounded1cLatin',
                    fontWeight: FontWeight.w700,
                    fontSize: 34,
                    height: 1,
                    decoration: TextDecoration.none,
                    color: MeshColors.of(context).heading,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
