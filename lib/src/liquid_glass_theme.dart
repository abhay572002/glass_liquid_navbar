import 'package:flutter/material.dart';

/// Visual configuration for the navbar.
///
/// All fields have opinionated iOS 26–style defaults so you can drop in the
/// widget with zero configuration and still get a beautiful result.
class LiquidGlassTheme {
  /// Creates a [LiquidGlassTheme] with default iOS 26 styling.
  const LiquidGlassTheme({
    this.glassColor = const Color(0x1AFFFFFF),
    this.glassBorderColor = const Color(0x33FFFFFF),
    this.glassBlur = 20.0,
    this.borderRadius = 35.0,
    this.borderWidth = 1.0,
    this.selectedColor = Colors.white,
    this.unselectedColor = const Color(0x99FFFFFF),
    this.indicatorColor = const Color(0x4DFFFFFF),
    this.indicatorBlur = 15.0,
    this.pillHeight = 64.0,
    this.horizontalPadding = 20.0,
    this.bottomSafeAreaPadding = 8.0,
    this.iconSize = 26.0,
    this.labelStyle,
    this.shadowColor = const Color(0x33000000),
    this.shadowBlurRadius = 40.0,
    this.shadowOffset = const Offset(0, 8),
    this.enableSpecularHighlight = true,
    this.specularHighlightOpacity = 0.15,
  });

  // ── Glass surface ────────────────────────────────────────────────────────────

  /// Base tint of the glass pill. Keep alpha low (≤ 0x40) for realism.
  final Color glassColor;

  /// Color of the 1-px hairline border around the pill.
  final Color glassBorderColor;

  /// Sigma used for the backdrop blur that creates the frosted-glass effect.
  final double glassBlur;

  /// Corner radius of the pill-shaped bar.
  final double borderRadius;

  /// Width of the glass border.
  final double borderWidth;

  // ── Icons & labels ───────────────────────────────────────────────────────────

  /// Color of the icon & label for the **selected** item.
  final Color selectedColor;

  /// Color of the icon & label for **unselected** items.
  final Color unselectedColor;

  // ── Active indicator ─────────────────────────────────────────────────────────

  /// Fill color of the morphing pill that follows the active tab.
  final Color indicatorColor;

  /// Blur applied to the floating indicator to make it look "liquid".
  final double indicatorBlur;

  // ── Layout ───────────────────────────────────────────────────────────────────

  /// Height of the glass pill (excluding safe-area padding).
  final double pillHeight;

  /// Horizontal margin between the screen edge and the pill.
  final double horizontalPadding;

  /// Extra padding between the pill bottom and the system safe area.
  final double bottomSafeAreaPadding;

  /// Size of navigation icons.
  final double iconSize;

  /// Style for tab labels. Defaults to a small semi-bold sans-serif.
  final TextStyle? labelStyle;

  // ── Shadow ───────────────────────────────────────────────────────────────────

  /// The shadow color.
  final Color shadowColor;

  /// The shadow blur radius.
  final double shadowBlurRadius;

  /// The shadow offset.
  final Offset shadowOffset;

  // ── Specular highlight ───────────────────────────────────────────────────────

  /// Paints a subtle top-edge sheen for extra glass realism.
  final bool enableSpecularHighlight;

  /// The opacity of the specular highlight.
  final double specularHighlightOpacity;

  /// Creates a light-mode variant optimized for bright backgrounds.
  factory LiquidGlassTheme.light({
    Color glassColor = const Color(0x99FFFFFF),
    Color glassBorderColor = const Color(0x1A000000),
    double glassBlur = 20.0,
    double borderRadius = 35.0,
    double borderWidth = 1.0,
    Color selectedColor = Colors.black,
    Color unselectedColor = const Color(0x66000000),
    Color indicatorColor = const Color(0x0D000000),
    double indicatorBlur = 12.0,
    double pillHeight = 64.0,
    double horizontalPadding = 20.0,
    double bottomSafeAreaPadding = 8.0,
    double iconSize = 26.0,
    TextStyle? labelStyle,
    Color shadowColor = const Color(0x1A000000),
    double shadowBlurRadius = 30.0,
    Offset shadowOffset = const Offset(0, 8),
    bool enableSpecularHighlight = true,
    double specularHighlightOpacity = 0.05,
  }) {
    return LiquidGlassTheme(
      glassColor: glassColor,
      glassBorderColor: glassBorderColor,
      glassBlur: glassBlur,
      borderRadius: borderRadius,
      borderWidth: borderWidth,
      selectedColor: selectedColor,
      unselectedColor: unselectedColor,
      indicatorColor: indicatorColor,
      indicatorBlur: indicatorBlur,
      pillHeight: pillHeight,
      horizontalPadding: horizontalPadding,
      bottomSafeAreaPadding: bottomSafeAreaPadding,
      iconSize: iconSize,
      labelStyle: labelStyle,
      shadowColor: shadowColor,
      shadowBlurRadius: shadowBlurRadius,
      shadowOffset: shadowOffset,
      enableSpecularHighlight: enableSpecularHighlight,
      specularHighlightOpacity: specularHighlightOpacity,
    );
  }

  /// Creates a dark-mode variant with deeper glass tinting.
  LiquidGlassTheme.dark({
    Color glassColor = const Color(0x1AFFFFFF),
    Color glassBorderColor = const Color(0x33FFFFFF),
    double glassBlur = 20.0,
    double borderRadius = 35.0,
    double borderWidth = 1.0,
    Color selectedColor = Colors.white,
    Color unselectedColor = const Color(0x99FFFFFF),
    Color indicatorColor = const Color(0x4DFFFFFF),
    double indicatorBlur = 15.0,
    double pillHeight = 64.0,
    double horizontalPadding = 20.0,
    double bottomSafeAreaPadding = 8.0,
    double iconSize = 26.0,
    TextStyle? labelStyle,
    Color shadowColor = const Color(0x66000000),
    double shadowBlurRadius = 48.0,
    Offset shadowOffset = const Offset(0, 12),
    bool enableSpecularHighlight = true,
    double specularHighlightOpacity = 0.10,
  })  : glassColor = glassColor,
        glassBorderColor = glassBorderColor,
        glassBlur = glassBlur,
        borderRadius = borderRadius,
        borderWidth = borderWidth,
        selectedColor = selectedColor,
        unselectedColor = unselectedColor,
        indicatorColor = indicatorColor,
        indicatorBlur = indicatorBlur,
        pillHeight = pillHeight,
        horizontalPadding = horizontalPadding,
        bottomSafeAreaPadding = bottomSafeAreaPadding,
        iconSize = iconSize,
        labelStyle = labelStyle,
        shadowColor = shadowColor,
        shadowBlurRadius = shadowBlurRadius,
        shadowOffset = shadowOffset,
        enableSpecularHighlight = enableSpecularHighlight,
        specularHighlightOpacity = specularHighlightOpacity;

  /// Creates a copy of this theme with the given fields replaced.
  LiquidGlassTheme copyWith({
    Color? glassColor,
    Color? glassBorderColor,
    double? glassBlur,
    double? borderRadius,
    double? borderWidth,
    Color? selectedColor,
    Color? unselectedColor,
    Color? indicatorColor,
    double? indicatorBlur,
    double? pillHeight,
    double? horizontalPadding,
    double? bottomSafeAreaPadding,
    double? iconSize,
    TextStyle? labelStyle,
    Color? shadowColor,
    double? shadowBlurRadius,
    Offset? shadowOffset,
    bool? enableSpecularHighlight,
    double? specularHighlightOpacity,
  }) {
    return LiquidGlassTheme(
      glassColor: glassColor ?? this.glassColor,
      glassBorderColor: glassBorderColor ?? this.glassBorderColor,
      glassBlur: glassBlur ?? this.glassBlur,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      selectedColor: selectedColor ?? this.selectedColor,
      unselectedColor: unselectedColor ?? this.unselectedColor,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      indicatorBlur: indicatorBlur ?? this.indicatorBlur,
      pillHeight: pillHeight ?? this.pillHeight,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      bottomSafeAreaPadding:
          bottomSafeAreaPadding ?? this.bottomSafeAreaPadding,
      iconSize: iconSize ?? this.iconSize,
      labelStyle: labelStyle ?? this.labelStyle,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlurRadius: shadowBlurRadius ?? this.shadowBlurRadius,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      enableSpecularHighlight:
          enableSpecularHighlight ?? this.enableSpecularHighlight,
      specularHighlightOpacity:
          specularHighlightOpacity ?? this.specularHighlightOpacity,
    );
  }
}
