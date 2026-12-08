import 'package:flutter/widgets.dart';

/// A single navigation destination in `LiquidGlassNavbar`.
///
/// Provide either [icon] (an [IconData]) or a fully custom [customIcon] widget.
/// The [label] is displayed below the icon when `LiquidGlassNavbar.showLabels`
/// is enabled.
class LiquidNavItem {
  /// Creates a navigation item.
  const LiquidNavItem({
    this.icon,
    this.customIcon,
    required this.label,
    this.activeIcon,
    this.badge,
    this.semanticLabel,
  }) : assert(icon != null || customIcon != null,
            'Provide either icon or customIcon.');

  /// Icon shown in the unselected state (and selected state if [activeIcon] is null).
  final IconData? icon;

  /// Optional alternate icon shown when this item is active/selected.
  final IconData? activeIcon;

  /// Fully custom widget used instead of [icon]. Useful for SVGs, images, etc.
  final Widget? customIcon;

  /// Short label shown beneath the icon when `showLabels` is `true`.
  final String label;

  /// Optional notification badge count.
  ///
  /// - `null`: badge is hidden.
  /// - `0`: renders a compact dot badge.
  /// - `> 0`: renders a numeric pill badge (capped at `99+`).
  final int? badge;

  /// Optional accessibility label override for screen readers.
  final String? semanticLabel;
}
