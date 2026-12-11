import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Fast hardware-accelerated Liquid Glass surface using native rounded clipping,
/// multi-stop translucent refraction, and crisp hairline specular borders.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.margin,
    this.blurSigma = 12,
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

  static const double _maxEffectiveBlur = 12.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final borderColor = (accentGlowColor ?? Colors.white).withValues(
      alpha: (highlightOpacity * 0.52).clamp(0.14, 0.46),
    );

    final innerSurface = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor, width: 1.0),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tintColor.withValues(alpha: (baseOpacity + 0.08).clamp(0.06, 0.36)),
            tintColor.withValues(alpha: (baseOpacity * 0.45).clamp(0.03, 0.20)),
            const Color(0xFF060913).withValues(alpha: 0.24),
            tintColor.withValues(alpha: (baseOpacity * 0.85).clamp(0.04, 0.28)),
          ],
          stops: const [0.0, 0.36, 0.72, 1.0],
        ),
      ),
      child: child,
    );

    final Widget glassBody;
    if (enableBlur) {
      final effectiveBlur = blurSigma.clamp(4.0, _maxEffectiveBlur);
      glassBody = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: effectiveBlur,
            sigmaY: effectiveBlur,
          ),
          child: innerSurface,
        ),
      );
    } else {
      glassBody = innerSurface;
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 14,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: glassBody,
    );
  }
}

/// Shared frosted Liquid Glass modal bottom sheet with lightweight backdrop blur.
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
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF141C30).withValues(alpha: 0.90),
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
