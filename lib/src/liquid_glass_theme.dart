import 'package:flutter/material.dart';

/// Visual configuration for the navbar.
class LiquidGlassTheme {
  const LiquidGlassTheme({
    this.glassColor = const Color(0x08FFFFFF), // Ultra-transparent (approx 3%)
    this.glassBorderColor = const Color(0x26FFFFFF),
    this.glassBlur = 25.0, // Increased blur for better refraction
    this.borderRadius = 35.0,
    this.borderWidth = 1.0,
    this.selectedColor = Colors.white,
    this.unselectedColor = const Color(0x80FFFFFF),
    this.indicatorColor = const Color(0x33FFFFFF),
    this.indicatorBlur = 15.0,
    this.pillHeight = 64.0,
    this.horizontalPadding = 20.0,
    this.bottomSafeAreaPadding = 8.0,
    this.iconSize = 26.0,
    this.labelStyle,
    this.shadowColor = const Color(0x26000000),
    this.shadowBlurRadius = 40.0,
    this.shadowOffset = const Offset(0, 8),
    this.enableSpecularHighlight = true,
    this.specularHighlightOpacity = 0.20, // Stronger highlight for glass realism
  });

  final Color glassColor;
  final Color glassBorderColor;
  final double glassBlur;
  final double borderRadius;
  final double borderWidth;
  final Color selectedColor;
  final Color unselectedColor;
  final Color indicatorColor;
  final double indicatorBlur;
  final double pillHeight;
  final double horizontalPadding;
  final double bottomSafeAreaPadding;
  final double iconSize;
  final TextStyle? labelStyle;
  final Color shadowColor;
  final double shadowBlurRadius;
  final Offset shadowOffset;
  final bool enableSpecularHighlight;
  final double specularHighlightOpacity;

  /// Creates a refined light-mode variant.
  factory LiquidGlassTheme.light({
    Color glassColor = const Color(0x08FFFFFF), // Ultra-transparent
    Color glassBorderColor = const Color(0x1A000000),
    double glassBlur = 30.0, // High blur to maintain "frosted" look
    double borderRadius = 35.0,
    double borderWidth = 1.0,
    Color selectedColor = Colors.black,
    Color unselectedColor = const Color(0x4D000000),
    Color indicatorColor = const Color(0x14000000),
    double indicatorBlur = 12.0,
    double pillHeight = 64.0,
    double horizontalPadding = 20.0,
    double bottomSafeAreaPadding = 8.0,
    double iconSize = 26.0,
    TextStyle? labelStyle,
    Color shadowColor = const Color(0x0D000000),
    double shadowBlurRadius = 30.0,
    Offset shadowOffset = const Offset(0, 10),
    bool enableSpecularHighlight = true,
    double specularHighlightOpacity = 0.08,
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

  /// Creates a refined dark-mode variant.
  factory LiquidGlassTheme.dark({
    Color glassColor = const Color(0x08FFFFFF), // Ultra-transparent
    Color glassBorderColor = const Color(0x26FFFFFF),
    double glassBlur = 25.0,
    double borderRadius = 35.0,
    double borderWidth = 1.0,
    Color selectedColor = Colors.white,
    Color unselectedColor = const Color(0x66FFFFFF),
    Color indicatorColor = const Color(0x33FFFFFF),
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
    double specularHighlightOpacity = 0.15,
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
