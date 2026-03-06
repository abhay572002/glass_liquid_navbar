/// Glass Liquid Navbar — iOS 26-inspired frosted glass bottom navigation for Flutter.
///
/// ## Quick start
/// ```dart
/// import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';
///
/// LiquidGlassNavbar(
///   currentIndex: _selectedIndex,
///   onTap: (i) => setState(() => _selectedIndex = i),
///   items: const [
///     LiquidNavItem(icon: Icons.home_rounded,    label: 'Home'),
///     LiquidNavItem(icon: Icons.search_rounded,  label: 'Search'),
///     LiquidNavItem(icon: Icons.add_circle_rounded, label: 'Create'),
///     LiquidNavItem(icon: Icons.favorite_rounded, label: 'Likes'),
///     LiquidNavItem(icon: Icons.person_rounded,  label: 'Profile'),
///   ],
/// )
/// ```
library glass_liquid_navbar;

export 'src/liquid_glass_navbar.dart';
export 'src/liquid_nav_item.dart';
export 'src/liquid_glass_theme.dart';
