# glass_liquid_navbar

[![Pub Version](https://img.shields.io/pub/v/glass_liquid_navbar)](https://pub.dev/packages/glass_liquid_navbar)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-v3.22+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)

> **iOS 26-inspired liquid glass bottom navigation for Flutter.**
> Buttery-smooth spring physics, real backdrop blur, and a morphing liquid indicator — zero dependencies beyond Flutter itself.

---

## 🖼️ Preview

| Light Mode | Dark Mode | Liquid Transition |
| :---: | :---: | :---: |
| ![Light Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/light_preview.png) | ![Dark Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/dark_preview.png) | ![Liquid Animation](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/liquid_anim.gif) |

> **Note:** The above images are placeholders. For the best user interaction, [host a web demo](https://abhay572002.github.io/glass_liquid_navbar/)!

---

## ✨ Features

- 🌊 **Liquid Indicator:** Blob stretches & morphs as it travels between tabs using spring physics.
- 🪟 **Real Glass Blur:** `BackdropFilter` + layered gradients for authentic frosted-glass depth.
- 💫 **Bounce Animation:** Each icon bounces on selection with a tuned spring sequence.
- 🔵 **Ripple Feedback:** Radial ripple effect on every press.
- 🎨 **Fully Themeable:** `LiquidGlassTheme` exposes every visual parameter; ships with light & dark presets.
- 🔴 **Badge Support:** Dot (count 0) and numeric (count 1–99+) badges per tab.
- 📱 **Safe-Area Aware:** Perfectly handled bottom padding for modern edge-to-edge displays.

---

## 🚀 Getting started

1. Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  glass_liquid_navbar: ^0.1.1
```

2. Import the package:

```dart
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';
```

---

## ⚠️ Important Configuration

To make the glass blur look realistic, your content must scroll **underneath** the navbar. You **must** set `extendBody: true` in your `Scaffold`:

```dart
Scaffold(
  extendBody: true, // 👈 REQUIRED for the glass blur effect
  bottomNavigationBar: LiquidGlassNavbar(...),
  body: ... 
)
```

---

## 📖 Basic Usage

```dart
LiquidGlassNavbar(
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  items: const [
    LiquidNavItem(icon: Icons.home_rounded,          label: 'Home'),
    LiquidNavItem(icon: Icons.search_rounded,         label: 'Search'),
    LiquidNavItem(icon: Icons.add_circle_rounded,     label: 'Create', badge: 0), // 0 = Dot
    LiquidNavItem(icon: Icons.notifications_rounded,  label: 'Alerts', badge: 3), // >0 = Count
    LiquidNavItem(icon: Icons.person_rounded,         label: 'Profile'),
  ],
)
```

---

## 🎓 Advanced: Sync with PageView

To create a seamless swiping experience where the navbar follows the page:

```dart
final PageController _pageController = PageController();

Scaffold(
  extendBody: true,
  body: PageView(
    controller: _pageController,
    onPageChanged: (i) => setState(() => _currentIndex = i),
    children: [ ... ],
  ),
  bottomNavigationBar: LiquidGlassNavbar(
    currentIndex: _currentIndex,
    onTap: (i) => _pageController.animateToPage(
      i, 
      duration: Duration(milliseconds: 500), 
      curve: Curves.easeOutQuart,
    ),
    items: [ ... ],
  ),
)
```

---

## 🎨 Theming

Use the pre-built `LiquidGlassTheme.dark()` or create your own:

```dart
LiquidGlassNavbar(
  theme: LiquidGlassTheme(
    glassBlur: 30,
    indicatorColor: Colors.blue.withValues(alpha: 0.3),
    selectedColor: Colors.blue,
    pillHeight: 75,
  ),
  ...
)
```

---

## 🔧 API Reference

### `LiquidGlassNavbar`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `enableHaptics` | `bool` | `true` | iOS-style light haptic feedback on tap |
| `animationDuration` | `Duration` | `400ms` | Liquid transition speed |
| `floatingOffset` | `double` | `12.0` | Gap above the safe area bottom |
| `showLabels` | `bool` | `true` | Toggle text visibility |

---

## 🤝 Contributing

Contributions are welcome! If you find a bug or have a feature request, please open an [issue](https://github.com/abhay572002/glass_liquid_navbar/issues).

## 📄 License

MIT © 2026 Abhay Patel
