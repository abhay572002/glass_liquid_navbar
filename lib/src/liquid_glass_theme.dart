import 'package:flutter/material.dart';

/// Visual and physics configuration for the Liquid Glass navbar.
class LiquidGlassTheme {
  /// Default Apple-inspired tab spring physics (mass: 1, stiffness: 620, damping: 35).
  static const SpringDescription defaultSpring = SpringDescription(
    mass: 1.0,
    stiffness: 620.0,
    damping: 35.0,
  );

  /// Creates a liquid glass theme configuration.
  const LiquidGlassTheme({
    this.glassColor = const Color(0x0AFFFFFF),
    this.glassBorderColor = const Color(0x26FFFFFF),
    this.glassBlur = 24.0,
    this.shaderBlurSigma = 2.5,
    this.borderRadius = 32.0,
    this.borderWidth = 1.0,
    this.selectedColor = Colors.white,
    this.unselectedColor = const Color(0xBDFFFFFF),
    this.indicatorColor = const Color(0x33FFFFFF),
    this.indicatorBlur = 14.0,
    this.pillHeight = 64.0,
    this.maxWidth = 460.0,
    this.horizontalPadding = 10.0,
    this.bottomSafeAreaPadding = 8.0,
    this.innerPadding =
        const EdgeInsets.symmetric(horizontal: 9.0, vertical: 5.0),
    this.iconSize = 22.0,
    this.labelStyle,
    this.shadowColor = const Color(0x59000000),
    this.shadowBlurRadius = 16.0,
    this.shadowOffset = const Offset(0, 10),
    this.enableSpecularHighlight = true,
    this.specularHighlightOpacity = 0.16,
    this.springDescription = defaultSpring,
    this.badgeColor = const Color(0xFFFF3B30),
    this.badgeTextColor = Colors.white,
  });

  /// Base translucent tint applied inside the glass capsule.
  final Color glassColor;

  /// Border tint for the outer glass rim (also used as fallback stroke).
  final Color glassBorderColor;

  /// Backdrop blur sigma when the fragment shader is disabled or unavailable.
  final double glassBlur;

  /// Subtle optical blur sigma composed beneath the refraction shader.
  final double shaderBlurSigma;

  /// Corner radius of the outer glass capsule (or top corners when full-width).
  final double borderRadius;

  /// Stroke width of the outer glass rim.
  final double borderWidth;

  /// Foreground color of the active tab icon and label.
  final Color selectedColor;

  /// Foreground color of inactive tab icons and labels.
  final Color unselectedColor;

  /// Base tint of the active floating liquid droplet pill.
  final Color indicatorColor;

  /// Soft glow blur radius behind the active droplet pill.
  final double indicatorBlur;

  /// Height of the glass capsule (excluding safe-area and floating margins).
  final double pillHeight;

  /// Maximum width of the floating capsule on wide/tablet/web viewports.
  final double maxWidth;

  /// Minimum horizontal outer margin around the floating capsule.
  final double horizontalPadding;

  /// Extra clearance added above the system bottom safe area when present.
  final double bottomSafeAreaPadding;

  /// Inner padding between the capsule rim and the sliding droplet / tab slots.
  final EdgeInsets innerPadding;

  /// Size of the tab icons.
  final double iconSize;

  /// Optional override style for tab labels.
  final TextStyle? labelStyle;

  /// Ambient shadow color rendered strictly outside the glass capsule.
  final Color shadowColor;

  /// Ambient shadow blur radius.
  final double shadowBlurRadius;

  /// Ambient shadow vertical/horizontal offset.
  final Offset shadowOffset;

  /// Whether to render diagonal specular rim highlights and top surface sheen.
  final bool enableSpecularHighlight;

  /// Opacity multiplier for the capsule surface tint/highlight.
  final double specularHighlightOpacity;

  /// Spring simulation parameters driving tab transitions and settle bounce.
  final SpringDescription springDescription;

  /// Background color for notification badges.
  final Color badgeColor;

  /// Text color for numeric notification badges.
  final Color badgeTextColor;

  /// Creates a crystal-clear light-mode preset tuned for bright backgrounds.
  factory LiquidGlassTheme.light({
    Color glassColor = const Color(0x29FFFFFF),
    Color glassBorderColor = const Color(0x1F64748B),
    double glassBlur = 24.0,
    double shaderBlurSigma = 2.5,
    double borderRadius = 32.0,
    double borderWidth = 1.0,
    Color selectedColor = const Color(0xFF0063E1),
    Color unselectedColor = const Color(0xC21E293B),
    Color indicatorColor = const Color(0x94FFFFFF),
    double indicatorBlur = 10.0,
    double pillHeight = 64.0,
    double maxWidth = 460.0,
    double horizontalPadding = 10.0,
    double bottomSafeAreaPadding = 8.0,
    EdgeInsets innerPadding = const EdgeInsets.symmetric(
      horizontal: 9.0,
      vertical: 5.0,
    ),
    double iconSize = 22.0,
    TextStyle? labelStyle,
    Color shadowColor = const Color(0x1C0F172A),
    double shadowBlurRadius = 14.0,
    Offset shadowOffset = const Offset(0, 8),
    bool enableSpecularHighlight = true,
    double specularHighlightOpacity = 0.16,
    SpringDescription springDescription = defaultSpring,
    Color badgeColor = const Color(0xFFFF3B30),
    Color badgeTextColor = Colors.white,
  }) {
    return LiquidGlassTheme(
      glassColor: glassColor,
      glassBorderColor: glassBorderColor,
      glassBlur: glassBlur,
      shaderBlurSigma: shaderBlurSigma,
      borderRadius: borderRadius,
      borderWidth: borderWidth,
      selectedColor: selectedColor,
      unselectedColor: unselectedColor,
      indicatorColor: indicatorColor,
      indicatorBlur: indicatorBlur,
      pillHeight: pillHeight,
      maxWidth: maxWidth,
      horizontalPadding: horizontalPadding,
      bottomSafeAreaPadding: bottomSafeAreaPadding,
      innerPadding: innerPadding,
      iconSize: iconSize,
      labelStyle: labelStyle,
      shadowColor: shadowColor,
      shadowBlurRadius: shadowBlurRadius,
      shadowOffset: shadowOffset,
      enableSpecularHighlight: enableSpecularHighlight,
      specularHighlightOpacity: specularHighlightOpacity,
      springDescription: springDescription,
      badgeColor: badgeColor,
      badgeTextColor: badgeTextColor,
    );
  }

  /// Creates a crystal-clear dark-mode preset tuned for dark/OLED backgrounds.
  factory LiquidGlassTheme.dark({
    Color glassColor = const Color(0x5212151E),
    Color glassBorderColor = const Color(0x47FFFFFF),
    double glassBlur = 24.0,
    double shaderBlurSigma = 2.5,
    double borderRadius = 32.0,
    double borderWidth = 1.0,
    Color selectedColor = Colors.white,
    Color unselectedColor = const Color(0xD9FFFFFF),
    Color indicatorColor = const Color(0x42FFFFFF),
    double indicatorBlur = 14.0,
    double pillHeight = 64.0,
    double maxWidth = 460.0,
    double horizontalPadding = 10.0,
    double bottomSafeAreaPadding = 8.0,
    EdgeInsets innerPadding = const EdgeInsets.symmetric(
      horizontal: 9.0,
      vertical: 5.0,
    ),
    double iconSize = 22.0,
    TextStyle? labelStyle,
    Color shadowColor = const Color(0x8F000000),
    double shadowBlurRadius = 16.0,
    Offset shadowOffset = const Offset(0, 10),
    bool enableSpecularHighlight = true,
    double specularHighlightOpacity = 0.14,
    SpringDescription springDescription = defaultSpring,
    Color badgeColor = const Color(0xFFFF453A),
    Color badgeTextColor = Colors.white,
  }) {
    return LiquidGlassTheme(
      glassColor: glassColor,
      glassBorderColor: glassBorderColor,
      glassBlur: glassBlur,
      shaderBlurSigma: shaderBlurSigma,
      borderRadius: borderRadius,
      borderWidth: borderWidth,
      selectedColor: selectedColor,
      unselectedColor: unselectedColor,
      indicatorColor: indicatorColor,
      indicatorBlur: indicatorBlur,
      pillHeight: pillHeight,
      maxWidth: maxWidth,
      horizontalPadding: horizontalPadding,
      bottomSafeAreaPadding: bottomSafeAreaPadding,
      innerPadding: innerPadding,
      iconSize: iconSize,
      labelStyle: labelStyle,
      shadowColor: shadowColor,
      shadowBlurRadius: shadowBlurRadius,
      shadowOffset: shadowOffset,
      enableSpecularHighlight: enableSpecularHighlight,
      specularHighlightOpacity: specularHighlightOpacity,
      springDescription: springDescription,
      badgeColor: badgeColor,
      badgeTextColor: badgeTextColor,
    );
  }

  /// Returns a copy of this theme with the given fields overridden.
  LiquidGlassTheme copyWith({
    Color? glassColor,
    Color? glassBorderColor,
    double? glassBlur,
    double? shaderBlurSigma,
    double? borderRadius,
    double? borderWidth,
    Color? selectedColor,
    Color? unselectedColor,
    Color? indicatorColor,
    double? indicatorBlur,
    double? pillHeight,
    double? maxWidth,
    double? horizontalPadding,
    double? bottomSafeAreaPadding,
    EdgeInsets? innerPadding,
    double? iconSize,
    TextStyle? labelStyle,
    Color? shadowColor,
    double? shadowBlurRadius,
    Offset? shadowOffset,
    bool? enableSpecularHighlight,
    double? specularHighlightOpacity,
    SpringDescription? springDescription,
    Color? badgeColor,
    Color? badgeTextColor,
  }) {
    return LiquidGlassTheme(
      glassColor: glassColor ?? this.glassColor,
      glassBorderColor: glassBorderColor ?? this.glassBorderColor,
      glassBlur: glassBlur ?? this.glassBlur,
      shaderBlurSigma: shaderBlurSigma ?? this.shaderBlurSigma,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      selectedColor: selectedColor ?? this.selectedColor,
      unselectedColor: unselectedColor ?? this.unselectedColor,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      indicatorBlur: indicatorBlur ?? this.indicatorBlur,
      pillHeight: pillHeight ?? this.pillHeight,
      maxWidth: maxWidth ?? this.maxWidth,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      bottomSafeAreaPadding:
          bottomSafeAreaPadding ?? this.bottomSafeAreaPadding,
      innerPadding: innerPadding ?? this.innerPadding,
      iconSize: iconSize ?? this.iconSize,
      labelStyle: labelStyle ?? this.labelStyle,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlurRadius: shadowBlurRadius ?? this.shadowBlurRadius,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      enableSpecularHighlight:
          enableSpecularHighlight ?? this.enableSpecularHighlight,
      specularHighlightOpacity:
          specularHighlightOpacity ?? this.specularHighlightOpacity,
      springDescription: springDescription ?? this.springDescription,
      badgeColor: badgeColor ?? this.badgeColor,
      badgeTextColor: badgeTextColor ?? this.badgeTextColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LiquidGlassTheme &&
        other.glassColor == glassColor &&
        other.glassBorderColor == glassBorderColor &&
        other.glassBlur == glassBlur &&
        other.shaderBlurSigma == shaderBlurSigma &&
        other.borderRadius == borderRadius &&
        other.borderWidth == borderWidth &&
        other.selectedColor == selectedColor &&
        other.unselectedColor == unselectedColor &&
        other.indicatorColor == indicatorColor &&
        other.indicatorBlur == indicatorBlur &&
        other.pillHeight == pillHeight &&
        other.maxWidth == maxWidth &&
        other.horizontalPadding == horizontalPadding &&
        other.bottomSafeAreaPadding == bottomSafeAreaPadding &&
        other.innerPadding == innerPadding &&
        other.iconSize == iconSize &&
        other.labelStyle == labelStyle &&
        other.shadowColor == shadowColor &&
        other.shadowBlurRadius == shadowBlurRadius &&
        other.shadowOffset == shadowOffset &&
        other.enableSpecularHighlight == enableSpecularHighlight &&
        other.specularHighlightOpacity == specularHighlightOpacity &&
        other.springDescription.mass == springDescription.mass &&
        other.springDescription.stiffness == springDescription.stiffness &&
        other.springDescription.damping == springDescription.damping &&
        other.badgeColor == badgeColor &&
        other.badgeTextColor == badgeTextColor;
  }

  @override
  int get hashCode => Object.hashAll([
        glassColor,
        glassBorderColor,
        glassBlur,
        shaderBlurSigma,
        borderRadius,
        borderWidth,
        selectedColor,
        unselectedColor,
        indicatorColor,
        indicatorBlur,
        pillHeight,
        maxWidth,
        horizontalPadding,
        bottomSafeAreaPadding,
        innerPadding,
        iconSize,
        labelStyle,
        shadowColor,
        shadowBlurRadius,
        shadowOffset,
        enableSpecularHighlight,
        specularHighlightOpacity,
        springDescription.mass,
        springDescription.stiffness,
        springDescription.damping,
        badgeColor,
        badgeTextColor,
      ]);
}
