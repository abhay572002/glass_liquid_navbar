# glass_liquid_navbar

[![Pub Version](https://img.shields.io/pub/v/glass_liquid_navbar)](https://pub.dev/packages/glass_liquid_navbar)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

> **iOS 26-inspired Liquid Glass bottom navigation bar for Flutter.**
> Snell's Law fragment-shader refraction, chromatic dispersion, interactive drag-to-scrub spring physics, and full edge-to-edge safe-area support.

---

## 🖼️ Previews

| Light Mode | Explore Gallery | Dark Mode | Live Physics & Scrubbing |
| :---: | :---: | :---: | :---: |
| ![Light Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/light_preview.png) | ![Explore Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/explore_preview.png) | ![Dark Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/dark_preview.png) | ![Liquid Glass Animation](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/liquid_anim.gif) |

> 🎥 Full HD MP4 recording: [art/liquid_demo.mp4](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/liquid_demo.mp4)

---

## ✨ What's New in 0.3.0

- **Optical Liquid Refraction Shader (`liquid_glass.frag`):** Physical Snell's Law refraction (`IOR 1.52` outer dome + `1.42` active droplet), R/G/B chromatic dispersion along curved bevels, and two-light Blinn-Phong specular + Fresnel highlights — with automatic fallback to `BackdropFilter` blur on unsupported backends.
- **Interactive Drag-to-Scrub & Momentum Throw:** Slide your finger horizontally across the capsule to scrub the liquid droplet across tabs in real time, complete with velocity-aware throw snapping and haptic clicks.
- **True `SpringSimulation` Physics:** Unbounded spring solver (`mass: 1.0, stiffness: 620.0, damping: 35.0`) that preserves momentum when tapping rapidly mid-transition, paired with volume-preserving gel stretch and subtle dock bounce.
- **Multi-Layer Glass Shell & Clean Outer Shadows:** `evenOdd` shadow clipping prevents drop shadows from darkening the `BackdropFilter` interior, while a 3-layer perimeter + diagonal specular + inner rim contour keeps the capsule crisp on pure `#000` and `#FFF` backgrounds.
- **Proper Safe-Area & Edge-to-Edge Handling:** Combines `viewPadding` and `padding` across bottom home indicators, keyboard `viewInsets`, and landscape display cutouts, plus responsive `maxWidth` centering on tablets/web.
- **Badges, Semantics & Reduced Motion:** Renders dot (`badge: 0`) and numeric (`99+` capped) badges, honors `MediaQuery.disableAnimationsOf(context)`, and exposes screen-reader selection semantics.

---

## 🚀 Getting started

```yaml
dependencies:
  glass_liquid_navbar: ^0.3.0
```

```dart
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';
```

### ⚠️ Enable Edge-to-Edge Glass Effect
Set `extendBody: true` in your `Scaffold` so scrollable content passes behind the floating capsule:

```dart
Scaffold(
  extendBody: true, // 👈 Required for content to refract behind the navbar
  bottomNavigationBar: LiquidGlassNavbar(
    currentIndex: _index,
    onTap: (i) => setState(() => _index = i),
    items: const [
      LiquidNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home',
      ),
      LiquidNavItem(
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: 'Explore',
      ),
      LiquidNavItem(
        icon: Icons.notifications_outlined,
        activeIcon: Icons.notifications_rounded,
        label: 'Alerts',
        badge: 4,
      ),
      LiquidNavItem(
        icon: Icons.tune_outlined,
        activeIcon: Icons.tune_rounded,
        label: 'Controls',
      ),
    ],
  ),
  body: ...,
)
```

---

## 🛠️ Customization

- **Auto Light/Dark Theme:** Automatically selects `LiquidGlassTheme.light()` or `LiquidGlassTheme.dark()` from `Theme.of(context).brightness`, or override via `theme:`.
- **Active Accent:** Pass `activeColor:` directly on `LiquidGlassNavbar` without copying the full theme.
- **Physics & Gestures:** Customize `springDescription`, toggle `enableDragScrub`, `enableShader`, `enableHaptics`, or `respectReducedMotion`.

---

## 📄 License

MIT © 2026 Abhay Patel
