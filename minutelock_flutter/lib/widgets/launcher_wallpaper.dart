import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';

/// Atmospheric multi-layer wallpapers crafted for Liquid Glass refraction.
class LauncherWallpaper extends StatelessWidget {
  const LauncherWallpaper({
    super.key,
    required this.child,
    this.style = WallpaperStyle.iosLiquidGlass,
    this.isLockAccent = false,
  });

  final Widget child;
  final WallpaperStyle style;
  final bool isLockAccent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _WallpaperPainter(
            style: style,
            isLockAccent: isLockAccent,
          ),
        ),
        child,
      ],
    );
  }
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter({
    required this.style,
    required this.isLockAccent,
  });

  final WallpaperStyle style;
  final bool isLockAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final baseRect = Offset.zero & size;

    if (style == WallpaperStyle.pureOled && !isLockAccent) {
      canvas.drawRect(baseRect, Paint()..color = const Color(0xFF000000));
      return;
    }

    final (
      topBase,
      midBase,
      bottomBase,
      auraOne,
      auraTwo,
      auraThree,
      intensity,
    ) = switch (style) {
      WallpaperStyle.iosLiquidGlass => (
          const Color(0xFF0B1437),
          const Color(0xFF0A1128),
          const Color(0xFF060919),
          const Color(0xFF38BDF8),
          const Color(0xFF8B5CF6),
          const Color(0xFFF43F5E),
          1.28,
        ),
      WallpaperStyle.midnightAurora => (
          const Color(0xFF0B1328),
          const Color(0xFF060A15),
          const Color(0xFF030409),
          const Color(0xFF0EA5E9),
          const Color(0xFF6366F1),
          const Color(0xFF2DD4BF),
          0.85,
        ),
      WallpaperStyle.nothingMatrix => (
          const Color(0xFF13151B),
          const Color(0xFF0A0B0F),
          const Color(0xFF050507),
          const Color(0xFFE4E4E7),
          const Color(0xFF71717A),
          const Color(0xFF94A3B8),
          0.55,
        ),
      WallpaperStyle.emeraldDusk => (
          const Color(0xFF051814),
          const Color(0xFF040D0C),
          const Color(0xFF020605),
          const Color(0xFF10B981),
          const Color(0xFF06B6D4),
          const Color(0xFF34D399),
          0.90,
        ),
      WallpaperStyle.pureOled => (
          const Color(0xFF050507),
          const Color(0xFF000000),
          const Color(0xFF000000),
          const Color(0xFFF43F5E),
          const Color(0xFFFB923C),
          const Color(0xFFF43F5E),
          0.65,
        ),
    };

    canvas.drawRect(
      baseRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topBase, midBase, bottomBase],
        ).createShader(baseRect),
    );

    final c1 = isLockAccent ? const Color(0xFFF43F5E) : auraOne;
    final c2 = isLockAccent ? const Color(0xFFFB7185) : auraTwo;
    final c3 = isLockAccent ? const Color(0xFFFB923C) : auraThree;

    // Sweeping upper luminous caustic wave (refraction backdrop for Clock & Widgets)
    final p1 = Offset(size.width * 0.78, size.height * 0.16);
    final r1 = size.longestSide * 0.62;
    canvas.drawCircle(
      p1,
      r1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c1.withValues(alpha: 0.34 * intensity),
            c1.withValues(alpha: 0.10 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: p1, radius: r1)),
    );

    // Mid-left violet/teal depth bloom behind Bento widgets
    final p2 = Offset(size.width * 0.12, size.height * 0.42);
    final r2 = size.longestSide * 0.56;
    canvas.drawCircle(
      p2,
      r2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c2.withValues(alpha: 0.28 * intensity),
            c2.withValues(alpha: 0.08 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: p2, radius: r2)),
    );

    // Lower prism catchlight right behind the Floating Liquid Glass Dock
    final p3 = Offset(size.width * 0.62, size.height * 0.88);
    final r3 = size.longestSide * 0.52;
    canvas.drawCircle(
      p3,
      r3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c3.withValues(alpha: 0.24 * intensity),
            c3.withValues(alpha: 0.06 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: p3, radius: r3)),
    );

    // Delicate diagonal glass silk ribbon
    if (style != WallpaperStyle.pureOled) {
      final path = Path()
        ..moveTo(-size.width * 0.15, size.height * 0.56)
        ..quadraticBezierTo(
          size.width * 0.42,
          size.height * 0.22,
          size.width * 1.15,
          size.height * 0.46,
        )
        ..lineTo(size.width * 1.15, size.height * 0.68)
        ..quadraticBezierTo(
          size.width * 0.45,
          size.height * 0.38,
          -size.width * 0.15,
          size.height * 0.74,
        )
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c1.withValues(alpha: 0.11 * intensity),
              c3.withValues(alpha: 0.08 * intensity),
              Colors.transparent,
            ],
            transform: const GradientRotation(math.pi / 12),
          ).createShader(baseRect),
      );
    }
  }

  @override
  bool shouldRepaint(_WallpaperPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.isLockAccent != isLockAccent;
}
