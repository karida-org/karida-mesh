import 'package:material_ui/material_ui.dart';

import 'karida_colors.dart';

/// Colours of the brand that Material has no place for.
class MeshColors extends ThemeExtension<MeshColors> {
  const MeshColors({
    required this.leaf,
    required this.muted,
    required this.warning,
    required this.heading,
    required this.line,
    required this.skyTint,
  });
  final Color leaf, muted, warning, heading, line, skyTint;

  static MeshColors of(BuildContext c) => Theme.of(c).extension<MeshColors>()!;

  @override
  MeshColors copyWith() => this;
  @override
  MeshColors lerp(MeshColors? other, double t) => t < 0.5 ? this : other!;
}

abstract final class MeshTheme {
  static final light = _make(
    Brightness.light,
    primary: KaridaLightColors.action,
    onPrimary: KaridaLightColors.onAction,
    ground: KaridaLightColors.ground,
    surface: KaridaLightColors.surface,
    ink: KaridaLightColors.ink,
    controlLine: KaridaLightColors.controlLine,
    danger: KaridaLightColors.danger,
    leafTint: KaridaLightColors.leafTint,
    more: const MeshColors(
      leaf: KaridaLightColors.leaf,
      muted: KaridaLightColors.muted,
      warning: KaridaLightColors.orange,
      heading: KaridaLightColors.heading,
      line: KaridaLightColors.line,
      skyTint: KaridaLightColors.skyTint,
    ),
  );

  static final dark = _make(
    Brightness.dark,
    primary: KaridaDarkColors.action,
    onPrimary: KaridaDarkColors.onAction,
    ground: KaridaDarkColors.ground,
    surface: KaridaDarkColors.surface,
    ink: KaridaDarkColors.ink,
    controlLine: KaridaDarkColors.controlLine,
    danger: KaridaDarkColors.danger,
    leafTint: KaridaDarkColors.leafTint,
    more: const MeshColors(
      leaf: KaridaDarkColors.leaf,
      muted: KaridaDarkColors.muted,
      warning: KaridaDarkColors.orange,
      heading: KaridaDarkColors.heading,
      line: KaridaDarkColors.line,
      skyTint: KaridaDarkColors.skyTint,
    ),
  );

  static ThemeData _make(
    Brightness b, {
    required Color primary,
    required Color onPrimary,
    required Color ground,
    required Color surface,
    required Color ink,
    required Color controlLine,
    required Color danger,
    required Color leafTint,
    required MeshColors more,
  }) {
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: b)
        .copyWith(
          primary: primary,
          onPrimary: onPrimary,
          surface: ground,
          onSurface: ink,
          onSurfaceVariant: more.muted,
          outline: controlLine,
          outlineVariant: more.line,
          error: danger,
          secondaryContainer: leafTint,
          onSecondaryContainer: primary,
        );
    const button = Size(48, 48);
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: ground,
      extensions: [more],
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: more.line),
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: leafTint,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: leafTint,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: button, textStyle: label),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: button, textStyle: label),
      ),
    );
  }
}
