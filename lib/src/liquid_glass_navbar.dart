import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'liquid_glass_theme.dart';
import 'liquid_nav_item.dart';

/// iOS 26-inspired liquid glass bottom navigation bar.
///
/// Drop it into your [Scaffold.bottomNavigationBar] slot:
///
/// ```dart
/// Scaffold(
///   body: pages[_index],
///   bottomNavigationBar: LiquidGlassNavbar(
///     currentIndex: _index,
///     onTap: (i) => setState(() => _index = i),
///     items: const [
///       LiquidNavItem(icon: Icons.home_rounded,   label: 'Home'),
///       LiquidNavItem(icon: Icons.search_rounded, label: 'Search'),
///       LiquidNavItem(icon: Icons.add_box_rounded, label: 'New'),
///       LiquidNavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
///       LiquidNavItem(icon: Icons.person_rounded, label: 'Me'),
///     ],
///   ),
/// )
/// ```
class LiquidGlassNavbar extends StatefulWidget {
  const LiquidGlassNavbar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.theme = const LiquidGlassTheme(),
    this.showLabels = true,
    this.animationDuration = const Duration(milliseconds: 400),
    this.enableHaptics = true,
    this.floatingOffset = 12.0,
  })  : assert(items.length >= 2 && items.length <= 6,
            'LiquidGlassNavbar requires 2–6 items.'),
        assert(currentIndex >= 0 && currentIndex < items.length,
            'currentIndex must be within the items range.');

  /// Navigation destinations to render.
  final List<LiquidNavItem> items;

  /// Currently active tab index.
  final int currentIndex;

  /// Called when the user taps a tab.
  final ValueChanged<int> onTap;

  /// Visual theming. Defaults to a light-mode iOS 26 style.
  final LiquidGlassTheme theme;

  /// Whether to show text labels beneath icons.
  final bool showLabels;

  /// Duration of the liquid morphing animation.
  final Duration animationDuration;

  /// Whether to trigger light haptic feedback on tab change (iOS only).
  final bool enableHaptics;

  /// Distance the pill floats above the bottom safe area edge.
  final double floatingOffset;

  @override
  State<LiquidGlassNavbar> createState() => _LiquidGlassNavbarState();
}

class _LiquidGlassNavbarState extends State<LiquidGlassNavbar>
    with TickerProviderStateMixin {
  // ── Indicator spring ──────────────────────────────────────────────────────
  late AnimationController _springController;
  late Animation<double> _indicatorPosition; // 0.0 → (n-1)
  double _previousIndex = 0;

  // ── Icon / label cross-fade ───────────────────────────────────────────────
  late AnimationController _fadeController;

  // ── Ripple on press ───────────────────────────────────────────────────────
  late AnimationController _rippleController;
  int _rippleIndex = -1;

  // ── Liquid blob wobble ────────────────────────────────────────────────────
  late AnimationController _wobbleController;
  late Animation<double> _wobble;

  // ── Scale bounce on selected icon ─────────────────────────────────────────
  late List<AnimationController> _scaleControllers;
  late List<Animation<double>> _scaleAnims;

  @override
  void initState() {
    super.initState();

    _previousIndex = widget.currentIndex.toDouble();

    // Spring-physics indicator slide
    _springController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _indicatorPosition =
        Tween<double>(begin: widget.currentIndex.toDouble(), end: widget.currentIndex.toDouble())
            .animate(CurvedAnimation(
      parent: _springController,
      curve: _SpringCurve(),
    ));

    // Cross-fade controller
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..forward();

    // Ripple controller
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Wobble for the liquid morphing blob
    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _wobble = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _wobbleController, curve: Curves.easeInOut),
    );

    // Per-icon scale bounce
    _scaleControllers = List.generate(
      widget.items.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      ),
    );
    _scaleAnims = _scaleControllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 40),
        TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.92), weight: 30),
        TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.0), weight: 30),
      ]).animate(CurvedAnimation(parent: c, curve: Curves.easeOut));
    }).toList();

    // Kick off initial bounce
    _scaleControllers[widget.currentIndex].forward();
  }

  @override
  void didUpdateWidget(LiquidGlassNavbar old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _animateToIndex(widget.currentIndex);
    }
  }

  void _animateToIndex(int newIndex) {
    _previousIndex = _indicatorPosition.value;

    // Rebuild spring animation from current position → new index
    _indicatorPosition =
        Tween<double>(begin: _previousIndex, end: newIndex.toDouble())
            .animate(CurvedAnimation(
      parent: _springController,
      curve: _SpringCurve(),
    ));
    _springController
      ..reset()
      ..forward();

    _wobbleController
      ..reset()
      ..forward();

    _fadeController
      ..reset()
      ..forward();

    _rippleIndex = newIndex;
    _rippleController
      ..reset()
      ..forward();

    _scaleControllers[newIndex]
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _springController.dispose();
    _fadeController.dispose();
    _rippleController.dispose();
    _wobbleController.dispose();
    for (final c in _scaleControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final totalHeight = theme.pillHeight + safeBottom + widget.floatingOffset;

    return SizedBox(
      height: totalHeight,
      child: Padding(
        padding: EdgeInsets.only(
          left: theme.horizontalPadding,
          right: theme.horizontalPadding,
          bottom: safeBottom + theme.bottomSafeAreaPadding,
        ),
        child: _GlassPill(
          theme: theme,
          child: AnimatedBuilder(
            animation:
                Listenable.merge([_indicatorPosition, _wobble, _rippleController]),
            builder: (context, _) {
              return Stack(
                children: [
                  // ── Liquid morphing indicator ──────────────────────────
                  _LiquidIndicator(
                    itemCount: widget.items.length,
                    position: _indicatorPosition.value,
                    previousIndex: _previousIndex,
                    wobble: _wobble.value,
                    theme: theme,
                  ),

                  // ── Tab items ──────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(widget.items.length, (i) {
                      return _TabItem(
                        item: widget.items[i],
                        index: i,
                        currentIndex: widget.currentIndex,
                        indicatorPosition: _indicatorPosition.value,
                        scaleAnim: _scaleAnims[i],
                        rippleProgress: _rippleController.value,
                        rippleIndex: _rippleIndex,
                        theme: theme,
                        showLabels: widget.showLabels,
                        onTap: () {
                          if (i != widget.currentIndex) {
                            widget.onTap(i);
                          }
                        },
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Glass pill container ─────────────────────────────────────────────────────

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.theme, required this.child});

  final LiquidGlassTheme theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rr = BorderRadius.circular(theme.borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: rr,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor,
            blurRadius: theme.shadowBlurRadius,
            offset: theme.shadowOffset,
          ),
          // Inner specular glow
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.04),
            blurRadius: 1,
            spreadRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: rr,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: theme.glassBlur,
            sigmaY: theme.glassBlur,
          ),
          child: CustomPaint(
            painter: _GlassPainter(theme: theme),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({required this.theme});
  final LiquidGlassTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(theme.borderRadius),
    );

    // Base glass fill
    canvas.drawRRect(
        rr,
        Paint()
          ..color = theme.glassColor
          ..style = PaintingStyle.fill);

    // Border
    canvas.drawRRect(
        rr,
        Paint()
          ..color = theme.glassBorderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = theme.borderWidth);

    // Specular top-edge highlight
    if (theme.enableSpecularHighlight) {
      final specular = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: theme.specularHighlightOpacity),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.4],
        ).createShader(Offset.zero & size);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
              theme.borderWidth,
              theme.borderWidth,
              size.width - theme.borderWidth * 2,
              size.height * 0.5),
          Radius.circular(theme.borderRadius - theme.borderWidth),
        ),
        specular,
      );
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) => false;
}

// ── Liquid morphing indicator ─────────────────────────────────────────────────

class _LiquidIndicator extends StatelessWidget {
  const _LiquidIndicator({
    required this.itemCount,
    required this.position,
    required this.previousIndex,
    required this.wobble,
    required this.theme,
  });

  final int itemCount;
  final double position;
  final double previousIndex;
  final double wobble;
  final LiquidGlassTheme theme;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _LiquidIndicatorPainter(
        itemCount: itemCount,
        position: position,
        previousIndex: previousIndex,
        wobble: wobble,
        theme: theme,
      ),
    );
  }
}

class _LiquidIndicatorPainter extends CustomPainter {
  _LiquidIndicatorPainter({
    required this.itemCount,
    required this.position,
    required this.previousIndex,
    required this.wobble,
    required this.theme,
  });

  final int itemCount;
  final double position;
  final double previousIndex;
  final double wobble;
  final LiquidGlassTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final slotW = size.width / itemCount;
    final cx = slotW * position + slotW / 2;
    final cy = size.height / 2;

    // Travel distance factor → drives the liquid stretching
    final travel = (position - previousIndex).abs();
    final stretchX = 1.0 + travel * 0.35 * math.sin(wobble * math.pi);
    final stretchY = 1.0 - travel * 0.15 * math.sin(wobble * math.pi);

    final baseW = slotW * 0.72;
    final baseH = size.height * 0.72;
    final w = baseW * stretchX;
    final h = baseH * stretchY;

    final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);

    // Soft glow (outer)
    final glowPaint = Paint()
      ..maskFilter = MaskFilter.blur(
          BlurStyle.normal, theme.indicatorBlur * (0.5 + wobble * 0.5))
      ..color = theme.indicatorColor.withValues(alpha: 0.5);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx, cy), width: w * 1.3, height: h * 1.3),
        glowPaint);

    // Main pill
    final pillPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.8,
        colors: [
          Colors.white.withValues(alpha: 0.30),
          theme.indicatorColor,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    final rrPill = RRect.fromRectAndRadius(
        rect, Radius.circular(math.min(w, h) / 2));
    canvas.drawRRect(rrPill, pillPaint);

    // Inner specular shine
    final shinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left + 4, rect.top + 3, w * 0.55, h * 0.45),
        Radius.circular(math.min(w, h) / 2),
      ),
      shinePaint,
    );
  }

  @override
  bool shouldRepaint(_LiquidIndicatorPainter old) =>
      old.position != position ||
      old.wobble != wobble ||
      old.previousIndex != previousIndex;
}

// ── Individual tab item ───────────────────────────────────────────────────────

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.index,
    required this.currentIndex,
    required this.indicatorPosition,
    required this.scaleAnim,
    required this.rippleProgress,
    required this.rippleIndex,
    required this.theme,
    required this.showLabels,
    required this.onTap,
  });

  final LiquidNavItem item;
  final int index;
  final int currentIndex;
  final double indicatorPosition;
  final Animation<double> scaleAnim;
  final double rippleProgress;
  final int rippleIndex;
  final LiquidGlassTheme theme;
  final bool showLabels;
  final VoidCallback onTap;

  bool get _isSelected => index == currentIndex;

  // Proximity-based color blending
  double get _proximity {
    final d = (indicatorPosition - index).abs();
    return (1.0 - d.clamp(0.0, 1.0));
  }

  Color get _iconColor {
    return Color.lerp(
        theme.unselectedColor, theme.selectedColor, _proximity)!;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedBuilder(
          animation: scaleAnim,
          builder: (context, child) {
            final scale = _isSelected ? scaleAnim.value : 1.0;
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: SizedBox(
            height: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ripple effect
                    if (rippleIndex == index)
                      _RippleCircle(progress: rippleProgress, color: theme.selectedColor),

                    // Icon itself
                    AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: item.customIcon != null
                          ? SizedBox(
                              width: theme.iconSize,
                              height: theme.iconSize,
                              child: item.customIcon!,
                            )
                          : Icon(
                              _isSelected && item.activeIcon != null
                                  ? item.activeIcon!
                                  : item.icon!,
                              size: theme.iconSize,
                              color: _iconColor,
                            ),
                    ),

                    // Badge
                    if (item.badge != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: _Badge(count: item.badge!),
                      ),
                  ],
                ),

                // Label
                if (showLabels) ...[
                  const SizedBox(height: 4),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: (theme.labelStyle ??
                            const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ))
                        .copyWith(color: _iconColor),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Ripple effect ─────────────────────────────────────────────────────────────

class _RippleCircle extends StatelessWidget {
  const _RippleCircle({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final opacity = (1 - progress) * 0.25;
    final size = 12.0 + progress * 36;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}

// ── Badge ─────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: count == 0
          ? const EdgeInsets.all(3)
          : const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: const BoxDecoration(
        color: Color(0xFFFF3B30), // iOS red
        shape: BoxShape.circle,
      ),
      child: count == 0
          ? null
          : Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

// ── Spring curve (simulates UIKit spring) ─────────────────────────────────────

class _SpringCurve extends Curve {
  @override
  double transformInternal(double t) {
    const spring = SpringDescription(mass: 1.0, stiffness: 200, damping: 20);
    final sim = SpringSimulation(spring, 0, 1, 0);
    return sim.x(t * 0.9); // scale time so we capture full motion
  }
}
