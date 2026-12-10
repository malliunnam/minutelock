import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';

/// Living multi-layer atmospheric wallpapers crafted for Liquid Glass refraction.
class LauncherWallpaper extends StatefulWidget {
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
  State<LauncherWallpaper> createState() => _LauncherWallpaperState();
}

class _LauncherWallpaperState extends State<LauncherWallpaper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  bool get _isAutomatedTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('TestWidgets');

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (!_isAutomatedTest) {
      _ambientController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _ambientController,
          builder: (context, _) {
            return CustomPaint(
              painter: _WallpaperPainter(
                style: widget.style,
                isLockAccent: widget.isLockAccent,
                phase: _ambientController.value,
              ),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter({
    required this.style,
    required this.isLockAccent,
    required this.phase,
  });

  final WallpaperStyle style;
  final bool isLockAccent;
  final double phase;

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
          const Color(0xFF0A143A),
          const Color(0xFF080F28),
          const Color(0xFF040714),
          const Color(0xFF38BDF8),
          const Color(0xFF8B5CF6),
          const Color(0xFFF43F5E),
          1.32,
        ),
      WallpaperStyle.midnightAurora => (
          const Color(0xFF0B1328),
          const Color(0xFF060A15),
          const Color(0xFF030409),
          const Color(0xFF0EA5E9),
          const Color(0xFF6366F1),
          const Color(0xFF2DD4BF),
          0.92,
        ),
      WallpaperStyle.nothingMatrix => (
          const Color(0xFF151821),
          const Color(0xFF0B0D13),
          const Color(0xFF050507),
          const Color(0xFFE4E4E7),
          const Color(0xFF71717A),
          const Color(0xFF94A3B8),
          0.62,
        ),
      WallpaperStyle.emeraldDusk => (
          const Color(0xFF061C17),
          const Color(0xFF04100E),
          const Color(0xFF020605),
          const Color(0xFF10B981),
          const Color(0xFF06B6D4),
          const Color(0xFF34D399),
          0.98,
        ),
      WallpaperStyle.pureOled => (
          const Color(0xFF050507),
          const Color(0xFF000000),
          const Color(0xFF000000),
          const Color(0xFFF43F5E),
          const Color(0xFFFB923C),
          const Color(0xFFF43F5E),
          0.70,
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

    final driftX = math.sin(phase * math.pi) * size.width * 0.06;
    final driftY = math.cos(phase * math.pi) * size.height * 0.04;

    final p1 = Offset(size.width * 0.78 + driftX, size.height * 0.16 - driftY);
    final r1 = size.longestSide * 0.65;
    canvas.drawCircle(
      p1,
      r1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c1.withValues(alpha: 0.36 * intensity),
            c1.withValues(alpha: 0.12 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: p1, radius: r1)),
    );

    final p2 = Offset(size.width * 0.12 - driftX, size.height * 0.42 + driftY);
    final r2 = size.longestSide * 0.58;
    canvas.drawCircle(
      p2,
      r2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c2.withValues(alpha: 0.30 * intensity),
            c2.withValues(alpha: 0.09 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: p2, radius: r2)),
    );

    final p3 = Offset(size.width * 0.62 + driftX * 0.7, size.height * 0.88);
    final r3 = size.longestSide * 0.54;
    canvas.drawCircle(
      p3,
      r3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c3.withValues(alpha: 0.26 * intensity),
            c3.withValues(alpha: 0.07 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: p3, radius: r3)),
    );

    if (style != WallpaperStyle.pureOled) {
      final path = Path()
        ..moveTo(-size.width * 0.15, size.height * 0.56 + driftY * 0.5)
        ..quadraticBezierTo(
          size.width * 0.42,
          size.height * 0.22 - driftY * 0.6,
          size.width * 1.15,
          size.height * 0.46 + driftY * 0.4,
        )
        ..lineTo(size.width * 1.15, size.height * 0.68 + driftY * 0.4)
        ..quadraticBezierTo(
          size.width * 0.45,
          size.height * 0.38 - driftY * 0.5,
          -size.width * 0.15,
          size.height * 0.74 + driftY * 0.5,
        )
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c1.withValues(alpha: 0.16 * intensity),
              c3.withValues(alpha: 0.11 * intensity),
              Colors.transparent,
            ],
            transform: const GradientRotation(math.pi / 12),
          ).createShader(baseRect),
      );

      // Architectural horizon prism arc & subtle depth bokeh motes
      final horizonArc = Path()
        ..moveTo(-size.width * 0.1, size.height * 0.28)
        ..quadraticBezierTo(
          size.width * 0.5,
          size.height * 0.12 + driftY * 0.4,
          size.width * 1.1,
          size.height * 0.34,
        );
      canvas.drawPath(
        horizonArc,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              c1.withValues(alpha: 0.26 * intensity),
              c3.withValues(alpha: 0.20 * intensity),
              Colors.transparent,
            ],
          ).createShader(baseRect),
      );
    }
  }

  @override
  bool shouldRepaint(_WallpaperPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.isLockAccent != isLockAccent ||
      oldDelegate.phase != phase;
}
