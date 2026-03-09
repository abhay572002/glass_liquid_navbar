# glass_liquid_navbar

[![Pub Version](https://img.shields.io/pub/v/glass_liquid_navbar)](https://pub.dev/packages/glass_liquid_navbar)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Demo](https://img.shields.io/badge/Live-Interactive_Demo-FF69B4?style=for-the-badge&logo=google-chrome&logoColor=white)](https://abhay572002.github.io/glass_liquid_navbar/liquid_glass_navbar_preview.html)

> **iOS 26-inspired liquid glass bottom navigation for Flutter.**
> Buttery-smooth spring physics, real backdrop blur, and a morphing liquid indicator.

---

## 🔗 Live Interactive Preview
**[Click here to try the Live Demo in your browser!](https://abhay572002.github.io/glass_liquid_navbar/liquid_glass_navbar_preview.html)**  
*Includes Light/Dark mode toggle and real spring-physics simulation.*

---

## 🖼️ Visuals

| Light Mode | Dark Mode | Liquid Transition |
| :---: | :---: | :---: |
| ![Light Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/light_preview.png) | ![Dark Preview](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/dark_preview.png) | ![Liquid Animation](https://raw.githubusercontent.com/abhay572002/glass_liquid_navbar/main/art/liquid_anim.gif) |

---

## ✨ Features

- 🌊 **Liquid Indicator:** Blob stretches & morphs using spring physics.
- 🌓 **Dual Themes:** Optimized light and dark presets (`LiquidGlassTheme.light()` / `.dark()`).
- 🪟 **Real Glass Blur:** Authentic frosted-glass depth using `BackdropFilter`.
- 💫 **Bounce Animation:** Icon-specific spring-bounce on selection.
- 📱 **Safe-Area Aware:** Handles bottom safe-area padding automatically.

---

## 🚀 Getting started

```yaml
dependencies:
  glass_liquid_navbar: ^0.1.2
```

```dart
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';
```

### ⚠️ Important: Enable Glass Effect
Set `extendBody: true` in your `Scaffold` so content scrolls behind the bar:

```dart
Scaffold(
  extendBody: true, // 👈 Required
  bottomNavigationBar: LiquidGlassNavbar(...),
  body: ... 
)
```

---

## 📖 Usage

```dart
LiquidGlassNavbar(
  theme: LiquidGlassTheme.light(), // Or .dark()
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  items: const [
    LiquidNavItem(icon: Icons.home_rounded, label: 'Home'),
    LiquidNavItem(icon: Icons.search_rounded, label: 'Search'),
    LiquidNavItem(icon: Icons.person_rounded, label: 'Profile'),
  ],
)
```

---

## 📄 License

MIT © 2026 Abhay Patel
