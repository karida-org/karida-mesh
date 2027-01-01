import 'package:material_ui/material_ui.dart';

/// Text, lists and forms stay readable on a tablet: no wider than this.
const double pageMaxWidth = 720;

/// Keeps [child] readable in the middle of a wide screen.
class PageWidth extends StatelessWidget {
  const PageWidth({required this.child, this.heightFactor, super.key});

  final Widget child;

  /// 1 for a panel that is only as tall as its content.
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: heightFactor,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: pageMaxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// A [SafeArea] for a page with text, a list or a form. Maps use the whole
/// screen and do not need this.
class PageArea extends StatelessWidget {
  const PageArea({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SafeArea(child: PageWidth(child: child));
}
