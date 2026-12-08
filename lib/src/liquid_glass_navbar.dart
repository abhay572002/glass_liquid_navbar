import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'liquid_glass_theme.dart';
import 'liquid_nav_item.dart';

/// iOS 26-inspired Liquid Glass bottom navigation bar for Flutter.
///
/// Renders a floating glass capsule (or full-width docked bar when
/// [isFullWidth] is `true`) with:
/// - Real-time Snell's Law refraction, chromatic dispersion, and Blinn-Phong
///   specular highlights via a custom GLSL fragment shader (with automatic
///   fallback to [ui.ImageFilter.blur] on unsupported backends).
/// - Unbounded [SpringSimulation] physics that preserve momentum across rapid
///   tab switches.
/// - Interactive horizontal drag-to-scrub gesture with velocity throw,
///   volume-preserving gel stretch, dock bounce, and optional haptic feedback.
/// - Full edge-to-edge safe-area awareness (bottom home indicator / 3-button
///   bar and horizontal landscape cutouts) via `viewPadding` + `padding`.
class LiquidGlassNavbar extends StatefulWidget {
  /// Creates a Liquid Glass bottom navigation bar.
  const LiquidGlassNavbar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.theme,
    this.activeColor,
    this.showLabels = true,
    this.animationDuration = const Duration(milliseconds: 500),
    this.enableHaptics = true,
    this.floatingOffset = 14.0,
    this.isFullWidth = false,
    this.enableShader = true,
    this.enableDragScrub = true,
    this.respectReducedMotion = true,
    this.springDescription,
  })  : assert(
          items.length >= 2 && items.length <= 6,
          'LiquidGlassNavbar requires 2–6 items.',
        ),
        assert(
          currentIndex >= 0 && currentIndex < items.length,
          'currentIndex must be within the items range.',
        );

  /// Navigation destinations (2 to 6 items).
  final List<LiquidNavItem> items;

  /// Currently selected item index.
  final int currentIndex;

  /// Called when the user taps or scrubs to a destination.
  final ValueChanged<int> onTap;

  /// Optional theme configuration. Defaults to [LiquidGlassTheme.light] or
  /// [LiquidGlassTheme.dark] based on `Theme.of(context).brightness`.
  final LiquidGlassTheme? theme;

  /// Optional override for the active tab's icon and label color.
  final Color? activeColor;

  /// Whether to render text labels beneath tab icons.
  final bool showLabels;

  /// Duration hint used when reduced motion or non-spring transitions apply.
  final Duration animationDuration;

  /// Whether to trigger subtle haptic feedback on tab taps and scrub crossings.
  final bool enableHaptics;

  /// Bottom margin in floating mode when the device has zero bottom safe-area
  /// inset (e.g. classic Android buttons or desktop/web).
  final double floatingOffset;

  /// Whether to dock flush across the bottom edge (`true`) or float as a
  /// centered stadium capsule (`false`).
  final bool isFullWidth;

  /// Enables the Snell's Law refraction + chromatic dispersion fragment shader
  /// when supported by the rendering backend (Impeller). Falls back smoothly to
  /// standard [BackdropFilter] blur when unavailable or disabled.
  final bool enableShader;

  /// Enables horizontal drag-to-scrub across tabs with throw physics.
  final bool enableDragScrub;

  /// Honors `MediaQuery.disableAnimationsOf(context)` by disabling spring
  /// overshoot, gel stretch, and dock bounce.
  final bool respectReducedMotion;

  /// Optional override for the spring simulation parameters.
  final SpringDescription? springDescription;

  @override
  State<LiquidGlassNavbar> createState() => _LiquidGlassNavbarState();
}

class _LiquidGlassNavbarState extends State<LiquidGlassNavbar>
    with TickerProviderStateMixin {
  static const String _packageShaderAsset =
      'packages/glass_liquid_navbar/assets/shaders/liquid_glass.frag';
  static const String _localShaderAsset = 'assets/shaders/liquid_glass.frag';

  static ui.FragmentProgram? _cachedProgram;
  static bool _shaderLoadStarted = false;

  final GlobalKey _capsuleKey = GlobalKey();
  Rect _capsuleLogicalRect = Rect.zero;
  bool _rectSyncScheduled = false;
  ui.FragmentShader? _shaderInstance;

  late final AnimationController _posCtrl;
  late final AnimationController _pulseCtrl;
  bool _isDragging = false;
  int _lastScrubIdx = -1;
  double _dragStretch = 0.0;

  @override
  void initState() {
    super.initState();
    _posCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.currentIndex.toDouble(),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _ensureShaderLoaded();
    _scheduleRectSync();
  }

  void _ensureShaderLoaded() {
    if (!widget.enableShader ||
        _shaderLoadStarted ||
        !ui.ImageFilter.isShaderFilterSupported) {
      return;
    }
    _shaderLoadStarted = true;
    ui.FragmentProgram.fromAsset(_packageShaderAsset).then((program) {
      _cachedProgram = program;
      if (mounted) setState(() {});
    }).catchError((_) {
      ui.FragmentProgram.fromAsset(_localShaderAsset).then((program) {
        _cachedProgram = program;
        if (mounted) setState(() {});
      }).catchError((_) {
        // Gracefully fall back to standard BackdropFilter blur if unavailable.
      });
    });
  }

  void _scheduleRectSync() {
    if (_rectSyncScheduled) return;
    _rectSyncScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _rectSyncScheduled = false;
      if (!mounted) return;
      final ro = _capsuleKey.currentContext?.findRenderObject();
      if (ro is RenderBox && ro.hasSize) {
        final topLeft = ro.localToGlobal(Offset.zero);
        final next = topLeft & ro.size;
        if ((next.left - _capsuleLogicalRect.left).abs() > 0.5 ||
            (next.top - _capsuleLogicalRect.top).abs() > 0.5 ||
            (next.width - _capsuleLogicalRect.width).abs() > 0.5 ||
            (next.height - _capsuleLogicalRect.height).abs() > 0.5) {
          setState(() => _capsuleLogicalRect = next);
        }
      }
    });
  }

  bool _isReducedMotion(BuildContext context) =>
      widget.respectReducedMotion && MediaQuery.disableAnimationsOf(context);

  void _animateToIndex(int targetIdx, LiquidGlassTheme theme) {
    final double target = targetIdx.toDouble();
    if (_isReducedMotion(context)) {
      _posCtrl.value = target;
      _pulseCtrl.value = 0.0;
      return;
    }

    final SpringDescription spring =
        widget.springDescription ?? theme.springDescription;
    final double currentVel =
        _posCtrl.isAnimating ? _posCtrl.velocity.clamp(-24.0, 24.0) : 0.0;
    final simulation = SpringSimulation(
      spring,
      _posCtrl.value,
      target,
      currentVel,
      tolerance: const Tolerance(distance: 0.002, velocity: 0.01),
    );
    _posCtrl.animateWith(simulation);
    _pulseCtrl.forward(from: 0.0).then((_) {
      if (mounted) _pulseCtrl.reverse();
    });
  }

  void _handleScrubStart(
    DragStartDetails details,
    int count,
    double contentLeftPad,
    double contentRightPad,
    bool reducedMotion,
  ) {
    final double width = _capsuleLogicalRect.width > 20
        ? _capsuleLogicalRect.width
        : (_capsuleKey.currentContext?.size?.width ?? 0.0);
    final double totalHPad = contentLeftPad + contentRightPad;
    if (width <= totalHPad || count <= 1) return;

    _isDragging = true;
    _lastScrubIdx = widget.currentIndex;
    _dragStretch = 0.0;
    _posCtrl.stop();
    if (!reducedMotion) {
      _pulseCtrl.animateTo(1.0, duration: const Duration(milliseconds: 110));
    }
    _updateScrubPosition(
      details.localPosition.dx,
      width,
      count,
      contentLeftPad,
      contentRightPad,
    );
  }

  void _handleScrubUpdate(
    DragUpdateDetails details,
    int count,
    double contentLeftPad,
    double contentRightPad,
    bool reducedMotion,
  ) {
    if (!_isDragging || count <= 1) return;
    final double width = _capsuleLogicalRect.width > 20
        ? _capsuleLogicalRect.width
        : (_capsuleKey.currentContext?.size?.width ?? 0.0);
    if (width <= contentLeftPad + contentRightPad) return;

    final double dx = details.delta.dx;
    _dragStretch = reducedMotion ? 0.0 : (dx.abs() / 16.0).clamp(0.0, 0.24);
    _updateScrubPosition(
      details.localPosition.dx,
      width,
      count,
      contentLeftPad,
      contentRightPad,
    );
  }

  void _updateScrubPosition(
    double localX,
    double width,
    int count,
    double contentLeftPad,
    double contentRightPad,
  ) {
    final double innerW =
        math.max(1.0, width - contentLeftPad - contentRightPad);
    final double slotW = innerW / count;
    final double rawPos = ((localX - contentLeftPad) / slotW) - 0.5;
    final double clamped = rawPos.clamp(0.0, (count - 1).toDouble());
    _posCtrl.value = clamped;
    final int hovered = clamped.round().clamp(0, count - 1);
    if (hovered != _lastScrubIdx) {
      _lastScrubIdx = hovered;
      if (widget.enableHaptics) {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _handleScrubEnd(
    double velocityPxPerSec,
    int count,
    double contentLeftPad,
    double contentRightPad,
    LiquidGlassTheme theme,
  ) {
    if (!_isDragging) return;
    _isDragging = false;
    _dragStretch = 0.0;

    final double width = _capsuleLogicalRect.width > 20
        ? _capsuleLogicalRect.width
        : (_capsuleKey.currentContext?.size?.width ?? 300.0);
    final double slotW =
        math.max(1.0, (width - contentLeftPad - contentRightPad) / count);
    final double throwTabs = (velocityPxPerSec / slotW * 0.08).clamp(-0.8, 0.8);
    final int targetIdx =
        (_posCtrl.value + throwTabs).round().clamp(0, count - 1);

    if (targetIdx != widget.currentIndex) {
      if (widget.enableHaptics) {
        HapticFeedback.lightImpact();
      }
      widget.onTap(targetIdx);
    }
    _animateToIndex(targetIdx, theme);
  }

  LiquidGlassTheme _resolveTheme(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return widget.theme ??
        (isDark ? LiquidGlassTheme.dark() : LiquidGlassTheme.light());
  }

  @override
  void didUpdateWidget(LiquidGlassNavbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enableShader && !oldWidget.enableShader) {
      _ensureShaderLoaded();
    }
    if (widget.items.length != oldWidget.items.length) {
      _posCtrl.value = widget.currentIndex.toDouble();
    } else if (widget.currentIndex != oldWidget.currentIndex) {
      _animateToIndex(widget.currentIndex, _resolveTheme(context));
    }
    _scheduleRectSync();
  }

  @override
  void dispose() {
    _shaderInstance?.dispose();
    _shaderInstance = null;
    _posCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  ui.ImageFilter _buildGlassFilter({
    required LiquidGlassTheme theme,
    required bool isDark,
    required double dpr,
    required double activeCenterNorm,
    required double pillHalfNorm,
    required double innerPadX,
    required double innerPadY,
    required double safeBottom,
  }) {
    final ui.FragmentProgram? program = _cachedProgram;
    final bool canUseShader = widget.enableShader &&
        program != null &&
        ui.ImageFilter.isShaderFilterSupported &&
        _capsuleLogicalRect.width > 10 &&
        _capsuleLogicalRect.height > 10;

    if (canUseShader) {
      final ui.ImageFilter shaderBlur = ui.ImageFilter.blur(
        sigmaX: theme.shaderBlurSigma,
        sigmaY: theme.shaderBlurSigma,
        tileMode: TileMode.mirror,
      );
      try {
        final ui.FragmentShader shader =
            _shaderInstance ??= program.fragmentShader();
        shader.setFloat(2, _capsuleLogicalRect.left * dpr);
        shader.setFloat(3, _capsuleLogicalRect.top * dpr);
        shader.setFloat(4, _capsuleLogicalRect.width * dpr);
        shader.setFloat(5, _capsuleLogicalRect.height * dpr);
        shader.setFloat(6, dpr);
        shader.setFloat(7, isDark ? 1.0 : 0.0);
        shader.setFloat(8, activeCenterNorm);
        shader.setFloat(9, pillHalfNorm);
        shader.setFloat(10, theme.borderRadius * dpr);
        shader.setFloat(11, widget.isFullWidth ? 1.0 : 0.0);
        shader.setFloat(12, innerPadX * dpr);
        shader.setFloat(13, innerPadY * dpr);
        shader.setFloat(14, safeBottom * dpr);
        return ui.ImageFilter.compose(
          outer: ui.ImageFilter.shader(shader),
          inner: shaderBlur,
        );
      } catch (_) {
        // Fallback smoothly to blur-only filter.
      }
    }

    return ui.ImageFilter.blur(
      sigmaX: theme.glassBlur,
      sigmaY: theme.glassBlur,
      tileMode: TileMode.mirror,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.items.length;
    if (count == 0) return const SizedBox.shrink();

    _scheduleRectSync();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final LiquidGlassTheme theme = _resolveTheme(context);
    final Color accentColor = widget.activeColor ?? theme.selectedColor;
    final MediaQueryData media = MediaQuery.of(context);
    final double dpr = media.devicePixelRatio;
    final bool reducedMotion = _isReducedMotion(context);

    // Combine viewPadding + padding so safe areas hold even if keyboard opens
    // or if synthetic widget tests provide only padding.
    final double safeBottom =
        math.max(media.viewPadding.bottom, media.padding.bottom);
    final double safeLeft =
        math.max(media.viewPadding.left, media.padding.left);
    final double safeRight =
        math.max(media.viewPadding.right, media.padding.right);

    final double bottomMargin = widget.isFullWidth
        ? 0.0
        : (safeBottom > 0
            ? safeBottom + theme.bottomSafeAreaPadding
            : widget.floatingOffset);

    final double outerLeft =
        widget.isFullWidth ? 0.0 : math.max(theme.horizontalPadding, safeLeft);
    final double outerRight =
        widget.isFullWidth ? 0.0 : math.max(theme.horizontalPadding, safeRight);
    final double outerTop = widget.isFullWidth ? 0.0 : 4.0;

    final double contentLeftPad = widget.isFullWidth
        ? theme.innerPadding.left + safeLeft
        : theme.innerPadding.left;
    final double contentRightPad = widget.isFullWidth
        ? theme.innerPadding.right + safeRight
        : theme.innerPadding.right;
    final double contentTopPad = theme.innerPadding.top;
    final double contentBottomPad = widget.isFullWidth
        ? theme.innerPadding.bottom + safeBottom
        : theme.innerPadding.bottom;

    final double barHeight =
        widget.isFullWidth ? theme.pillHeight + safeBottom : theme.pillHeight;
    final double effectiveRadius = widget.isFullWidth
        ? theme.borderRadius
        : math.min(theme.borderRadius, theme.pillHeight / 2);

    final BorderRadius outerBorderRadius = widget.isFullWidth
        ? BorderRadius.vertical(top: Radius.circular(effectiveRadius))
        : BorderRadius.circular(effectiveRadius);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 100 ||
            (constraints.hasBoundedHeight && constraints.maxHeight < 50)) {
          return const SizedBox.shrink();
        }

        final Listenable mergedMotion =
            Listenable.merge([_posCtrl, _pulseCtrl]);

        final Widget barBody = RepaintBoundary(
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, capsuleChild) {
              final double dockBounce = reducedMotion
                  ? 1.0
                  : 1.0 +
                      (Curves.easeOutCubic.transform(_pulseCtrl.value) * 0.016);
              return Transform.scale(
                scale: dockBounce,
                child: capsuleChild,
              );
            },
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: widget.enableDragScrub
                  ? (d) => _handleScrubStart(
                        d,
                        count,
                        contentLeftPad,
                        contentRightPad,
                        reducedMotion,
                      )
                  : null,
              onHorizontalDragUpdate: widget.enableDragScrub
                  ? (d) => _handleScrubUpdate(
                        d,
                        count,
                        contentLeftPad,
                        contentRightPad,
                        reducedMotion,
                      )
                  : null,
              onHorizontalDragEnd: widget.enableDragScrub
                  ? (d) => _handleScrubEnd(
                        d.primaryVelocity ?? 0.0,
                        count,
                        contentLeftPad,
                        contentRightPad,
                        theme,
                      )
                  : null,
              onHorizontalDragCancel: widget.enableDragScrub
                  ? () => _handleScrubEnd(
                        0.0,
                        count,
                        contentLeftPad,
                        contentRightPad,
                        theme,
                      )
                  : null,
              child: CustomPaint(
                painter: _OuterCapsuleShadowPainter(
                  radius: effectiveRadius,
                  isDark: isDark,
                  isFullWidth: widget.isFullWidth,
                  shadowColor: theme.shadowColor,
                  shadowBlurRadius: theme.shadowBlurRadius,
                  shadowOffset: theme.shadowOffset,
                ),
                child: SizedBox(
                  key: _capsuleKey,
                  height: barHeight,
                  child: ClipRRect(
                    borderRadius: outerBorderRadius,
                    child: AnimatedBuilder(
                      animation: mergedMotion,
                      builder: (context, child) {
                        final double maxIdx = math.max(
                          0.0,
                          (count - 1).toDouble(),
                        );
                        final double currentPos = _posCtrl.value.clamp(
                          -0.06,
                          maxIdx + 0.06,
                        );
                        final double vel = _posCtrl.isAnimating
                            ? _posCtrl.velocity.abs()
                            : 0.0;
                        final double stretch = reducedMotion
                            ? 0.0
                            : (_isDragging
                                ? _dragStretch
                                : (vel / 22.0).clamp(0.0, 0.28));
                        final double gelPulse = reducedMotion
                            ? 0.0
                            : Curves.easeOutCubic.transform(_pulseCtrl.value) *
                                (_isDragging ? 0.09 : 0.06);

                        final double activeCenterNorm =
                            ((currentPos + 0.5) / count).clamp(0.05, 0.95);
                        final double pillHalfNorm =
                            ((0.46 / count) * (1.0 + stretch * 0.70))
                                .clamp(0.06, 0.34);

                        final int activeHighlightIdx = _isDragging
                            ? _lastScrubIdx.clamp(0, count - 1)
                            : widget.currentIndex;

                        return BackdropFilter(
                          filter: _buildGlassFilter(
                            theme: theme,
                            isDark: isDark,
                            dpr: dpr,
                            activeCenterNorm: activeCenterNorm,
                            pillHalfNorm: pillHalfNorm,
                            innerPadX: (contentLeftPad + contentRightPad) * 0.5,
                            innerPadY: contentTopPad,
                            safeBottom: safeBottom,
                          ),
                          child: CustomPaint(
                            painter: _LiquidGlassShellPainter(
                              radius: effectiveRadius,
                              isDark: isDark,
                              isFullWidth: widget.isFullWidth,
                              borderWidth: theme.borderWidth,
                              borderColor: theme.glassBorderColor,
                              enableSpecularHighlight:
                                  theme.enableSpecularHighlight,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: outerBorderRadius,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    theme.glassColor,
                                    theme.glassColor.withValues(
                                      alpha: theme.glassColor.a *
                                          (isDark ? 0.35 : 0.45),
                                    ),
                                  ],
                                ),
                              ),
                              child: LayoutBuilder(
                                builder: (context, innerConstraints) {
                                  final double innerW = math.max(
                                    0.0,
                                    innerConstraints.maxWidth -
                                        contentLeftPad -
                                        contentRightPad,
                                  );
                                  final double slotW = innerW / count;
                                  final double basePillW = math.max(0.0, slotW);
                                  final double stretchScaleX =
                                      1.0 + stretch + gelPulse;
                                  final double stretchScaleY = (1.0 -
                                          (stretch * 0.22) +
                                          (gelPulse * 0.5))
                                      .clamp(0.90, 1.09);
                                  final double pillLeft =
                                      contentLeftPad + (currentPos * slotW);
                                  final double pillRadius = math.max(
                                    12.0,
                                    (theme.pillHeight -
                                            theme.innerPadding.vertical) /
                                        2,
                                  );

                                  return Stack(
                                    children: [
                                      if (basePillW > 8)
                                        Positioned(
                                          left: pillLeft,
                                          top: contentTopPad,
                                          bottom: contentBottomPad,
                                          width: basePillW,
                                          child: IgnorePointer(
                                            child: Transform.scale(
                                              scaleX: stretchScaleX,
                                              scaleY: stretchScaleY,
                                              child: _ActiveLiquidPill(
                                                isDark: isDark,
                                                radius: pillRadius,
                                                indicatorColor:
                                                    theme.indicatorColor,
                                                indicatorBlur:
                                                    theme.indicatorBlur,
                                              ),
                                            ),
                                          ),
                                        ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: contentLeftPad,
                                          right: contentRightPad,
                                          bottom: widget.isFullWidth
                                              ? safeBottom
                                              : 0,
                                        ),
                                        child: SizedBox(
                                          height: theme.pillHeight,
                                          child: Row(
                                            children: List.generate(
                                              count,
                                              (i) => Expanded(
                                                child: _LiquidNavItemTile(
                                                  item: widget.items[i],
                                                  active:
                                                      i == activeHighlightIdx,
                                                  activeColor: accentColor,
                                                  unselectedColor:
                                                      theme.unselectedColor,
                                                  iconSize: theme.iconSize,
                                                  showLabel: widget.showLabels,
                                                  labelStyle: theme.labelStyle,
                                                  badgeColor: theme.badgeColor,
                                                  badgeTextColor:
                                                      theme.badgeTextColor,
                                                  reducedMotion: reducedMotion,
                                                  onTap: () {
                                                    if (widget.enableHaptics) {
                                                      HapticFeedback
                                                          .lightImpact();
                                                    }
                                                    if (i !=
                                                        widget.currentIndex) {
                                                      widget.onTap(i);
                                                    } else {
                                                      _animateToIndex(i, theme);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(
            outerLeft,
            outerTop,
            outerRight,
            bottomMargin,
          ),
          child: widget.isFullWidth
              ? barBody
              : Center(
                  heightFactor: 1.0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: theme.maxWidth),
                    child: barBody,
                  ),
                ),
        );
      },
    );
  }
}

class _OuterCapsuleShadowPainter extends CustomPainter {
  const _OuterCapsuleShadowPainter({
    required this.radius,
    required this.isDark,
    required this.isFullWidth,
    required this.shadowColor,
    required this.shadowBlurRadius,
    required this.shadowOffset,
    this.isActivePill = false,
  });

  final double radius;
  final bool isDark;
  final bool isFullWidth;
  final Color shadowColor;
  final double shadowBlurRadius;
  final Offset shadowOffset;
  final bool isActivePill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect rect = Offset.zero & size;
    final RRect rrect = isFullWidth
        ? RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.circular(radius),
            topRight: Radius.circular(radius),
          )
        : RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // Exclude capsule interior so drop shadow never bleeds into BackdropFilter.
    final Path outerClip = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(72))
      ..addRRect(rrect);

    canvas.save();
    canvas.clipPath(outerClip);

    final Paint ambientPaint = Paint()
      ..color = isActivePill
          ? (isDark
              ? Colors.black.withValues(alpha: 0.32)
              : const Color(0xFF0F172A).withValues(alpha: 0.07))
          : shadowColor
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        isActivePill ? 7.0 : shadowBlurRadius,
      );
    canvas.drawRRect(
      rrect.shift(
        isActivePill
            ? const Offset(0, 2.5)
            : (isFullWidth ? const Offset(0, -3) : shadowOffset),
      ),
      ambientPaint,
    );

    final Paint contactPaint = Paint()
      ..color = isDark
          ? Colors.black.withValues(alpha: isActivePill ? 0.18 : 0.34)
          : const Color(0xFF0F172A).withValues(
              alpha: isActivePill ? 0.04 : 0.06,
            )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        isActivePill ? 2.5 : (isDark ? 4.5 : 3.5),
      );
    canvas.drawRRect(
      rrect.shift(Offset(0, isFullWidth ? -1.0 : 1.5)),
      contactPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterCapsuleShadowPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isFullWidth != isFullWidth ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.shadowBlurRadius != shadowBlurRadius ||
      oldDelegate.shadowOffset != shadowOffset ||
      oldDelegate.isActivePill != isActivePill;
}

class _ActiveLiquidPill extends StatelessWidget {
  const _ActiveLiquidPill({
    required this.isDark,
    required this.radius,
    required this.indicatorColor,
    required this.indicatorBlur,
  });

  final bool isDark;
  final double radius;
  final Color indicatorColor;
  final double indicatorBlur;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    return CustomPaint(
      painter: _OuterCapsuleShadowPainter(
        radius: radius,
        isDark: isDark,
        isFullWidth: false,
        shadowColor: Colors.black,
        shadowBlurRadius: indicatorBlur,
        shadowOffset: const Offset(0, 2.5),
        isActivePill: true,
      ),
      child: CustomPaint(
        painter: _LiquidGlassShellPainter(
          radius: radius,
          isDark: isDark,
          isFullWidth: false,
          borderWidth: 1.0,
          borderColor: Colors.white,
          enableSpecularHighlight: true,
          isActivePill: true,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.52, 1.0],
              colors: isDark
                  ? [
                      indicatorColor,
                      indicatorColor.withValues(alpha: indicatorColor.a * 0.34),
                      indicatorColor.withValues(alpha: indicatorColor.a * 0.58),
                    ]
                  : [
                      indicatorColor,
                      indicatorColor.withValues(alpha: indicatorColor.a * 0.42),
                      indicatorColor.withValues(alpha: indicatorColor.a * 0.66),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassShellPainter extends CustomPainter {
  const _LiquidGlassShellPainter({
    required this.radius,
    required this.isDark,
    required this.isFullWidth,
    required this.borderWidth,
    required this.borderColor,
    required this.enableSpecularHighlight,
    this.isActivePill = false,
  });

  final double radius;
  final bool isDark;
  final bool isFullWidth;
  final double borderWidth;
  final Color borderColor;
  final bool enableSpecularHighlight;
  final bool isActivePill;

  RRect _makeRRect(Rect rect, double r) {
    if (isFullWidth) {
      return RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(r),
        topRight: Radius.circular(r),
      );
    }
    return RRect.fromRectAndRadius(rect, Radius.circular(r));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect rect = Offset.zero & size;
    final RRect perimeterRRect = _makeRRect(rect.deflate(0.35), radius);
    final RRect outerRRect =
        _makeRRect(rect.deflate(0.85), math.max(0.0, radius - 0.5));
    final RRect innerRRect =
        _makeRRect(rect.deflate(2.0), math.max(0.0, radius - 1.4));

    // Subtle full-perimeter contour so glass never disappears against #000/#FFF.
    final Paint perimeterPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isActivePill ? 0.65 : 0.85
      ..color = isDark
          ? borderColor.withValues(alpha: isActivePill ? 0.24 : 0.28)
          : const Color(0xFF64748B).withValues(
              alpha: isActivePill ? 0.06 : 0.14,
            );
    canvas.drawRRect(perimeterRRect, perimeterPaint);

    if (!enableSpecularHighlight) return;

    final List<Color> strokeColors = isDark
        ? [
            Colors.white.withValues(alpha: isActivePill ? 0.72 : 0.62),
            Colors.white.withValues(alpha: isActivePill ? 0.16 : 0.12),
            Colors.white.withValues(alpha: isActivePill ? 0.18 : 0.14),
            Colors.white.withValues(alpha: isActivePill ? 0.52 : 0.44),
          ]
        : [
            Colors.white.withValues(alpha: isActivePill ? 1.0 : 0.98),
            Colors.white.withValues(alpha: isActivePill ? 0.70 : 0.58),
            Colors.white.withValues(alpha: isActivePill ? 0.68 : 0.54),
            Colors.white.withValues(alpha: isActivePill ? 0.98 : 0.94),
          ];

    final Paint borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (isActivePill ? 1.15 : 1.25) * borderWidth
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        strokeColors,
        const [0.0, 0.30, 0.70, 1.0],
      );
    canvas.drawRRect(outerRRect, borderPaint);

    final Paint innerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        isDark
            ? [
                Colors.white.withValues(alpha: isActivePill ? 0.22 : 0.18),
                Colors.white.withValues(alpha: 0.02),
              ]
            : [
                Colors.white.withValues(alpha: isActivePill ? 0.85 : 0.78),
                Colors.white.withValues(alpha: 0.14),
              ],
      );
    canvas.drawRRect(innerRRect, innerRimPaint);
  }

  @override
  bool shouldRepaint(_LiquidGlassShellPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isFullWidth != isFullWidth ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.enableSpecularHighlight != enableSpecularHighlight ||
      oldDelegate.isActivePill != isActivePill;
}

class _LiquidNavItemTile extends StatefulWidget {
  const _LiquidNavItemTile({
    required this.item,
    required this.active,
    required this.activeColor,
    required this.unselectedColor,
    required this.iconSize,
    required this.showLabel,
    required this.labelStyle,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.reducedMotion,
    required this.onTap,
  });

  final LiquidNavItem item;
  final bool active;
  final Color activeColor;
  final Color unselectedColor;
  final double iconSize;
  final bool showLabel;
  final TextStyle? labelStyle;
  final Color badgeColor;
  final Color badgeTextColor;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  State<_LiquidNavItemTile> createState() => _LiquidNavItemTileState();
}

class _LiquidNavItemTileState extends State<_LiquidNavItemTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _iconScale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeOutCubic,
      ),
    );
    if (widget.active) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(_LiquidNavItemTile old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    if (widget.reducedMotion) {
      _ctrl.value = widget.active ? 1.0 : 0.0;
    } else {
      widget.active ? _ctrl.forward() : _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _buildIcon(Color fgColor) {
    if (widget.item.customIcon != null) {
      return IconTheme(
        data: IconThemeData(color: fgColor, size: widget.iconSize),
        child: SizedBox(
          width: widget.iconSize,
          height: widget.iconSize,
          child: Center(child: widget.item.customIcon!),
        ),
      );
    }

    final IconData resolvedIcon =
        (widget.active && widget.item.activeIcon != null)
            ? widget.item.activeIcon!
            : widget.item.icon!;

    return Icon(
      resolvedIcon,
      size: widget.iconSize,
      color: fgColor,
    );
  }

  Widget _buildBadge() {
    final int? badge = widget.item.badge;
    if (badge == null || badge < 0) return const SizedBox.shrink();

    if (badge == 0) {
      return Positioned(
        top: -2,
        right: -4,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: widget.badgeColor,
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    final String label = badge > 99 ? '99+' : '$badge';
    return Positioned(
      top: -5,
      right: -10,
      child: Container(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: widget.badgeColor,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: widget.badgeTextColor,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int? badge = widget.item.badge;
    final String baseSemantic = widget.item.semanticLabel ?? widget.item.label;
    final String semanticText =
        (badge != null && badge > 0) ? '$baseSemantic, $badge' : baseSemantic;

    return Semantics(
      button: true,
      selected: widget.active,
      label: semanticText,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final Color fgColor = Color.lerp(
              widget.unselectedColor,
              widget.activeColor,
              _ctrl.value,
            )!;
            final double iconLift =
                widget.reducedMotion ? 0.0 : -1.0 * _ctrl.value;
            final double scale = widget.reducedMotion ? 1.0 : _iconScale.value;

            return LayoutBuilder(
              builder: (context, itemConstraints) {
                if (itemConstraints.maxWidth < 10 ||
                    (itemConstraints.hasBoundedHeight &&
                        itemConstraints.maxHeight < 20)) {
                  return const SizedBox.shrink();
                }

                final TextStyle resolvedLabelStyle = (widget.labelStyle ??
                        const TextStyle(
                          fontSize: 11.0,
                          letterSpacing: 0.05,
                          height: 1.05,
                        ))
                    .copyWith(
                  color: fgColor,
                  fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500,
                );

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(0, iconLift),
                        child: Transform.scale(
                          scale: scale,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _buildIcon(fgColor),
                              if (badge != null && badge >= 0) _buildBadge(),
                            ],
                          ),
                        ),
                      ),
                      if (widget.showLabel) ...[
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.item.label,
                            style: resolvedLabelStyle,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
