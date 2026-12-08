## 0.3.0

* **Liquid Glass Fragment Shader:** Added bundled GLSL shader (`assets/shaders/liquid_glass.frag`) implementing Snell's Law refraction, R/G/B chromatic dispersion, and two-light Blinn-Phong specular + Fresnel highlights, with graceful `BackdropFilter` blur fallback when shader filters are unsupported.
* **True Spring Physics & Gel Deformation:** Replaced fixed curve animation with unbounded `SpringSimulation` (`mass: 1.0, stiffness: 620.0, damping: 35.0`) preserving velocity across rapid tab switches, plus volume-preserving active pill stretch and dock settle bounce.
* **Horizontal Drag-to-Scrub:** Added interactive horizontal drag gesture across the capsule with live tab highlighting, velocity throw calculation, and haptic selection clicks (`enableDragScrub`, `enableHaptics`).
* **Multi-Layer Glass Shell & Shadow Isolation:** Added `evenOdd` outer shadow clipping so drop shadows never darken the glass interior, and a 3-layer perimeter/specular/inner-rim shell painter.
* **Comprehensive Safe-Area & Responsive Support:** Uses combined `viewPadding` + `padding` for bottom gesture bars, keyboard `viewInsets`, and landscape horizontal cutouts in both floating and `isFullWidth` modes, plus `maxWidth` capsule constraint and `FittedBox` label scaling.
* **Badges, Semantics & Reduced Motion:** Added notification dot/numeric badges (`LiquidNavItem.badge`), screen-reader `Semantics`, and `MediaQuery.disableAnimationsOf` support (`respectReducedMotion`).

## 0.2.0

*   **iOS 26 Liquid Glass Refinement:** Significant improvements to the frosted glass effect.
*   **Ultra-Transparency:** Pushed glass transparency to the absolute limit (3% opacity) for a premium look.
*   **Smoother Transitions:** Replaced spring physics with an ultra-smooth Quintic-like curve for indicator movement.
*   **Smart Theme Auto-Detection:** Navbar now automatically detects and switches between Dark and Light modes based on the system theme.
*   **Refined Indicator:** Simplified the active indicator into a soft, diffuse pill with a gentle outer glow.
*   **Performance:** Removed unnecessary animations (ripples/wobbles) for a cleaner, faster experience.
*   **Modern Example:** Updated the example app with a high-quality, colorful UI showcasing the transparency.
