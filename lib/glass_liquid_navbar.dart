/// Glass Liquid Navbar — iOS 26-inspired Liquid Glass bottom navigation for Flutter.
///
/// Features real-time Snell's Law fragment shader refraction, chromatic
/// dispersion, Blinn-Phong specular highlights, spring physics, horizontal
/// drag-to-scrub gestures, notification badges, and full safe-area support.
///
/// ## Quick start
/// ```dart
/// import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';
///
/// Scaffold(
///   extendBody: true,
///   bottomNavigationBar: LiquidGlassNavbar(
///     currentIndex: _selectedIndex,
///     onTap: (i) => setState(() => _selectedIndex = i),
///     items: const [
///       LiquidNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
///       LiquidNavItem(icon: Icons.search_rounded, label: 'Search'),
///       LiquidNavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Alerts', badge: 3),
///       LiquidNavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
///     ],
///   ),
///   body: ...,
/// )
/// ```
library glass_liquid_navbar;

export 'src/liquid_glass_navbar.dart';
export 'src/liquid_glass_theme.dart';
export 'src/liquid_nav_item.dart';
