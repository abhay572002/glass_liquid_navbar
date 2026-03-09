import 'dart:ui';

import 'package:flutter/material.dart';

import 'liquid_glass_theme.dart';
import 'liquid_nav_item.dart';

/// iOS-inspired smooth glass bottom navigation bar.
class LiquidGlassNavbar extends StatefulWidget {
  const LiquidGlassNavbar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.theme,
    this.showLabels = true,
    this.animationDuration = const Duration(milliseconds: 500),
    this.enableHaptics = true,
    this.floatingOffset = 16.0,
    this.isFullWidth = false,
  })  : assert(items.length >= 2 && items.length <= 6,
            'LiquidGlassNavbar requires 2–6 items.'),
        assert(currentIndex >= 0 && currentIndex < items.length,
            'currentIndex must be within the items range.');

  final List<LiquidNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final LiquidGlassTheme? theme;
  final bool showLabels;
  final Duration animationDuration;
  final bool enableHaptics;
  final double floatingOffset;
  final bool isFullWidth;

  @override
  State<LiquidGlassNavbar> createState() => _LiquidGlassNavbarState();
}

class _LiquidGlassNavbarState extends State<LiquidGlassNavbar>
    with TickerProviderStateMixin {
  late AnimationController _indicatorController;
  late Animation<double> _indicatorPosition;
  double _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex.toDouble();

    _indicatorController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _indicatorPosition = Tween<double>(
      begin: _previousIndex,
      end: _previousIndex,
    ).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: const Cubic(0.2, 0.0, 0.0, 1.0), // iOS Quintic-like smoothness
    ));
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

    _indicatorPosition = Tween<double>(
      begin: _previousIndex,
      end: newIndex.toDouble(),
    ).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: const Cubic(0.2, 0.0, 0.0, 1.0),
    ));

    _indicatorController
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Auto-detect theme if not provided
    final brightness = Theme.of(context).brightness;
    final theme = widget.theme ?? 
        (brightness == Brightness.dark 
            ? LiquidGlassTheme.dark() 
            : LiquidGlassTheme.light());

    final safeBottom = MediaQuery.of(context).padding.bottom;
    
    final double bottomPadding = widget.isFullWidth ? 0 : (safeBottom + theme.bottomSafeAreaPadding);
    final double horizontalPadding = widget.isFullWidth ? 0 : theme.horizontalPadding;
    final double totalHeight = theme.pillHeight + safeBottom + (widget.isFullWidth ? 0 : widget.floatingOffset);

    return SizedBox(
      height: totalHeight,
      child: Padding(
        padding: EdgeInsets.only(
          left: horizontalPadding,
          right: horizontalPadding,
          bottom: bottomPadding,
        ),
        child: _GlassPill(
          theme: theme,
          isFullWidth: widget.isFullWidth,
          child: AnimatedBuilder(
            animation: _indicatorPosition,
            builder: (context, _) {
              return Stack(
                children: [
                  _Indicator(
                    itemCount: widget.items.length,
                    position: _indicatorPosition.value,
                    theme: theme,
                    isFullWidth: widget.isFullWidth,
                    safeBottom: safeBottom,
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: widget.isFullWidth ? safeBottom : 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(widget.items.length, (i) {
                        return _TabItem(
                          item: widget.items[i],
                          index: i,
                          indicatorPosition: _indicatorPosition.value,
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

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.theme, 
    required this.child, 
    required this.isFullWidth,
  });

  final LiquidGlassTheme theme;
  final Widget child;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final rr = isFullWidth 
        ? BorderRadius.only(
            topLeft: Radius.circular(theme.borderRadius),
            topRight: Radius.circular(theme.borderRadius),
          )
        : BorderRadius.circular(theme.borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: rr,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: isFullWidth ? 0.03 : 0.08),
            blurRadius: theme.shadowBlurRadius,
            offset: isFullWidth ? const Offset(0, -2) : theme.shadowOffset,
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
            painter: _GlassPainter(theme: theme, isFullWidth: isFullWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({required this.theme, required this.isFullWidth});
  final LiquidGlassTheme theme;
  final bool isFullWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: Radius.circular(theme.borderRadius),
      topRight: Radius.circular(theme.borderRadius),
      bottomLeft: isFullWidth ? Radius.zero : Radius.circular(theme.borderRadius),
      bottomRight: isFullWidth ? Radius.zero : Radius.circular(theme.borderRadius),
    );

    canvas.drawRRect(
        rr,
        Paint()
          ..color = theme.glassColor
          ..style = PaintingStyle.fill);

    canvas.drawRRect(
        rr,
        Paint()
          ..color = theme.glassBorderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = theme.borderWidth);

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
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
              theme.borderWidth,
              theme.borderWidth,
              size.width - theme.borderWidth * 2,
              size.height * 0.5),
          topLeft: Radius.circular(theme.borderRadius - theme.borderWidth),
          topRight: Radius.circular(theme.borderRadius - theme.borderWidth),
        ),
        specular,
      );
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) => old.isFullWidth != isFullWidth;
}

class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.itemCount,
    required this.position,
    required this.theme,
    required this.isFullWidth,
    required this.safeBottom,
  });

  final int itemCount;
  final double position;
  final LiquidGlassTheme theme;
  final bool isFullWidth;
  final double safeBottom;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _IndicatorPainter(
        itemCount: itemCount,
        position: position,
        theme: theme,
        isFullWidth: isFullWidth,
        safeBottom: safeBottom,
      ),
    );
  }
}

class _IndicatorPainter extends CustomPainter {
  _IndicatorPainter({
    required this.itemCount,
    required this.position,
    required this.theme,
    required this.isFullWidth,
    required this.safeBottom,
  });

  final int itemCount;
  final double position;
  final LiquidGlassTheme theme;
  final bool isFullWidth;
  final double safeBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final slotW = size.width / itemCount;
    final cx = slotW * position + slotW / 2;
    
    final contentHeight = isFullWidth ? (size.height - safeBottom) : size.height;
    final cy = contentHeight / 2;

    final w = slotW * 0.82;
    final h = contentHeight * 0.78;

    final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);

    final glowPaint = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, theme.indicatorBlur)
      ..color = theme.indicatorColor.withValues(alpha: 0.1);
    
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(theme.borderRadius * 0.8)),
        glowPaint);

    final pillPaint = Paint()
      ..color = theme.indicatorColor
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(theme.borderRadius * 0.7)),
        pillPaint);
  }

  @override
  bool shouldRepaint(_IndicatorPainter old) =>
      old.position != position || old.isFullWidth != isFullWidth;
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.index,
    required this.indicatorPosition,
    required this.theme,
    required this.showLabels,
    required this.onTap,
  });

  final LiquidNavItem item;
  final int index;
  final double indicatorPosition;
  final LiquidGlassTheme theme;
  final bool showLabels;
  final VoidCallback onTap;

  double get _proximity {
    final d = (indicatorPosition - index).abs();
    // Use a non-linear proximity for smoother color fading
    return Curves.easeIn.transform((1.0 - d.clamp(0.0, 1.0)));
  }

  Color get _color {
    return Color.lerp(
        theme.unselectedColor, theme.selectedColor, _proximity)!;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              item.customIcon != null
                  ? SizedBox(
                      width: theme.iconSize,
                      height: theme.iconSize,
                      child: item.customIcon!,
                    )
                  : Icon(
                      (indicatorPosition - index).abs() < 0.2 && item.activeIcon != null
                          ? item.activeIcon!
                          : item.icon!,
                      size: theme.iconSize,
                      color: _color,
                    ),

              if (showLabels) ...[
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (theme.labelStyle ??
                          const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ))
                      .copyWith(color: _color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
