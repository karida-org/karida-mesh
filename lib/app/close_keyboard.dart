import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// An iPhone has no button that closes the keyboard, and the keyboard covers
/// the tabs. So a tap next to the text closes it. Android has its back button.
class CloseKeyboard extends StatelessWidget {
  const CloseKeyboard({required this.child, super.key});
  final Widget child;

  static bool get _wanted => defaultTargetPlatform == TargetPlatform.iOS;

  /// For lists above a text field: pulling them closes the keyboard too.
  static ScrollViewKeyboardDismissBehavior get onPull => _wanted
      ? ScrollViewKeyboardDismissBehavior.onDrag
      : ScrollViewKeyboardDismissBehavior.manual;

  @override
  Widget build(BuildContext context) => _wanted
      ? GestureDetector(
          // Buttons and text fields below it get their taps first.
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        )
      : child;
}
