import 'package:flutter/widgets.dart';
import 'liquid_glass_navbar.dart';

/// A single navigation destination in [LiquidGlassNavbar].
///
/// Provide either [icon] (an [IconData]) or a fully custom [customIcon] widget.
/// The [label] is displayed below the icon when the item is selected and
/// [LiquidGlassNavbar.showLabels] is enabled on the navbar.
class LiquidNavItem {
  /// Creates a navigation item.
  const LiquidNavItem({
    this.icon,
    this.customIcon,
    required this.label,
    this.activeIcon,
    this.badge,
  }) : assert(icon != null || customIcon != null,
            'Provide either icon or customIcon.');

  /// Icon shown in the unselected state.
  final IconData? icon;

  /// Optional different icon shown when this item is selected.
  final IconData? activeIcon;

  /// Fully custom widget used instead of [icon]. Useful for SVGs, images, etc.
  final Widget? customIcon;

  /// Short label shown beneath the icon when selected.
  final String label;

  /// Optional badge count. Use 0 to show a dot, positive int for a number.
  ///
  /// `0` shows a simple dot.
  /// `null` hides the badge.
  final int? badge;
}
