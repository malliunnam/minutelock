import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Crystal-cut Apple Liquid Glass surface with squircle geometry,
/// multi-stop frosted refraction, inner catchlight sheen, and directional specular rim.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.margin,
    this.blurSigma = 26,
    this.enableBlur = true,
    this.tintColor = Colors.white,
    this.baseOpacity = 0.10,
    this.highlightOpacity = 0.40,
    this.accentGlowColor,
    this.width,
    this.height,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final bool enableBlur;
  final Color tintColor;
  final double baseOpacity;
  final double highlightOpacity;
  final Color? accentGlowColor;
  final double? width;
  final double? height;

  static const double _maxEffectiveBlur = 16.0;

  @override
  Widget build(BuildContext context) {
    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius * 1.45),
    );

    final innerSurface = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tintColor.withValues(alpha: baseOpacity + 0.08),
            tintColor.withValues(alpha: baseOpacity * 0.45),
            const Color(0xFF060913).withValues(alpha: 0.22),
            tintColor.withValues(alpha: baseOpacity * 0.85),
          ],
          stops: const [0.0, 0.36, 0.72, 1.0],
        ),
      ),
      child: child,
    );

    final effectiveBlur = blurSigma.clamp(4.0, _maxEffectiveBlur);
    final clippedGlass = ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (enableBlur)
            BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: effectiveBlur,
                sigmaY: effectiveBlur,
              ),
              child: innerSurface,
            )
          else
            innerSurface,
          // Subtle inner crystal top reflection band
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 22,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: highlightOpacity * 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SpecularRimPainter(
                  borderRadius: borderRadius * 1.45,
                  highlightOpacity: highlightOpacity,
                  accentColor: accentGlowColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.50),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 14),
          ),
          if (accentGlowColor != null)
            BoxShadow(
              color: accentGlowColor!.withValues(alpha: 0.20),
              blurRadius: 24,
              spreadRadius: -4,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: clippedGlass,
    );
  }
}

class _SpecularRimPainter extends CustomPainter {
  const _SpecularRimPainter({
    required this.borderRadius,
    required this.highlightOpacity,
    this.accentColor,
  });

  final double borderRadius;
  final double highlightOpacity;
  final Color? accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect.deflate(0.65));

    final rimColor = accentColor ?? Colors.white;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: (highlightOpacity * 1.25).clamp(0.0, 0.72)),
          rimColor.withValues(alpha: highlightOpacity * 0.42),
          Colors.white.withValues(alpha: 0.05),
          rimColor.withValues(alpha: highlightOpacity * 0.55),
        ],
        stops: const [0.0, 0.28, 0.68, 1.0],
      ).createShader(rect);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SpecularRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.highlightOpacity != highlightOpacity ||
      oldDelegate.accentColor != accentColor;
}

/// Shared Apple Liquid Glass modal bottom sheet with frosted backdrop blur,
/// top specular border rim, and clean grab indicator.
Future<T?> showFrostedGlassBottomSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext sheetCtx) builder,
  Color accentColor = Colors.white,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF141C30).withValues(alpha: 0.88),
                  const Color(0xFF070A12).withValues(alpha: 0.97),
                ],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border(
                top: BorderSide(
                  color: accentColor.withValues(alpha: 0.36),
                  width: 1.2,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    builder(sheetCtx),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
