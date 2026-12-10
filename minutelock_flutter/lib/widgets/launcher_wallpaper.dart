import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';

/// Curated atmospheric wallpapers inspired by Pixel / Nothing OS launchers.
class LauncherWallpaper extends StatelessWidget {
  const LauncherWallpaper({
    super.key,
    required this.child,
    this.style = WallpaperStyle.midnightAurora,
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

    final (topBase, midBase, bottomBase, primaryAura, secondaryAura, showDots) =
        switch (style) {
      WallpaperStyle.midnightAurora => (
          const Color(0xFF0C101C),
          const Color(0xFF070910),
          const Color(0xFF040508),
          const Color(0xFF38BDF8),
          const Color(0xFF6366F1),
          true,
        ),
      WallpaperStyle.nothingMatrix => (
          const Color(0xFF101114),
          const Color(0xFF090A0D),
          const Color(0xFF050507),
          const Color(0xFFE4E4E7),
          const Color(0xFF71717A),
          true,
        ),
      WallpaperStyle.emeraldDusk => (
          const Color(0xFF081412),
          const Color(0xFF050B0A),
          const Color(0xFF030605),
          const Color(0xFF10B981),
          const Color(0xFF0EA5E9),
          true,
        ),
      WallpaperStyle.pureOled => (
          const Color(0xFF050507),
          const Color(0xFF000000),
          const Color(0xFF000000),
          const Color(0xFFF43F5E),
          const Color(0xFFFB923C),
          false,
        ),
    };

    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topBase, midBase, bottomBase],
      ).createShader(baseRect);
    canvas.drawRect(baseRect, basePaint);

    final effectivePrimary =
        isLockAccent ? const Color(0xFFF43F5E) : primaryAura;
    final effectiveSecondary =
        isLockAccent ? const Color(0xFFFB923C) : secondaryAura;

    final auraCenter = Offset(size.width * 0.84, size.height * 0.12);
    final auraRadius = size.longestSide * 0.60;
    canvas.drawCircle(
      auraCenter,
      auraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            effectivePrimary.withValues(
              alpha: style == WallpaperStyle.nothingMatrix ? 0.14 : 0.24,
            ),
            effectivePrimary.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: auraCenter, radius: auraRadius)),
    );

    final secCenter = Offset(size.width * 0.14, size.height * 0.82);
    final secRadius = size.longestSide * 0.54;
    canvas.drawCircle(
      secCenter,
      secRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            effectiveSecondary.withValues(alpha: 0.18),
            effectiveSecondary.withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: secCenter, radius: secRadius)),
    );

    if (showDots) {
      final dotAlpha = style == WallpaperStyle.nothingMatrix ? 0.06 : 0.032;
      final dotPaint = Paint()
        ..color = Colors.white.withValues(alpha: dotAlpha)
        ..style = PaintingStyle.fill;
      const step = 20.0;
      for (double y = 20; y < size.height * 0.62; y += step) {
        for (double x = 16; x < size.width; x += step) {
          canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_WallpaperPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.isLockAccent != isLockAccent;
}
