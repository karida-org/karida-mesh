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
class Opening extends StatefulWidget {
  const Opening({required this.skip, required this.child, super.key});

  /// Somebody tapped a notification and wants to read.
  final ValueListenable<Object?> skip;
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
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _over = widget.skip.value != null;
    widget.skip.addListener(_leave);
    _run.addStatusListener((s) {
      if (s.isCompleted) setState(() => _over = true);
    });
  }

  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun || _over) return;
    _begun = true;
    // Without motion: the finished mark for a moment.
    if (MediaQuery.disableAnimationsOf(context)) _run.value = 0.65;
    _run.forward();
  }

  void _leave() {
    const last = (_all - _leaving) / _all;
    if (_over || _run.value >= last) return;
    _run
      ..value = last
      ..forward();
  }

  @override
  void dispose() {
    widget.skip.removeListener(_leave);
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _leave,
            child: Semantics(
              label: 'Karida Mesh',
              child: ExcludeSemantics(
                child: AnimatedBuilder(animation: _run, builder: _picture),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _picture(BuildContext context, _) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final still = MediaQuery.disableAnimationsOf(context);
    final name = still ? 1.0 : _from(1500, 1950, Curves.easeOut);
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
              offset: Offset(
                0,
                still ? -26 : -26 * _from(1350, 1900, Curves.easeInOut),
              ),
              child: CustomPaint(
                size: const Size.square(mark),
                painter: MarkPainter(
                  seeds: still
                      ? const [1, 1, 1]
                      : [_seed(50), _seed(200), _seed(350)],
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
