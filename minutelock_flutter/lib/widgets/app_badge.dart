import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../theme/app_theme.dart';

enum _BrandGlyph {
  instagram,
  youtube,
  whatsapp,
  xTwitter,
  netflix,
  reddit,
  spotify,
  phone,
  messages,
  camera,
  wallet,
  maps,
  chrome,
  clock,
  notes,
  settings,
  generic,
}

/// Sculpted flagship squircle app icon (real Android icon or custom-painted brand artwork).
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.appName,
    required this.packageName,
    this.iconBytes,
    this.isLocked = false,
    this.remainingSeconds = 0,
    this.size = 54,
    this.iconShape = LauncherIconShape.squircle,
  });

  final String appName;
  final String packageName;
  final Uint8List? iconBytes;
  final bool isLocked;
  final int remainingSeconds;
  final double size;
  final LauncherIconShape iconShape;

  static final Map<int, ImageProvider> _imageCache = {};

  static ImageProvider _cachedMemoryImage(Uint8List bytes, int cachePx) {
    final key = Object.hash(identityHashCode(bytes), cachePx);
    return _imageCache.putIfAbsent(
      key,
      () => ResizeImage(
        MemoryImage(bytes),
        width: cachePx,
        height: cachePx,
      ),
    );
  }

  Widget _clipToShape(Widget child) {
    if (iconShape == LauncherIconShape.circle) {
      return ClipOval(child: child);
    }
    final radius = iconShape == LauncherIconShape.squircle
        ? size * 0.28
        : size * 0.22;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = _resolveBrandSpec(packageName, appName);

    Widget iconBody;
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      final cachePx = (size * 2.0).round().clamp(48, 144);
      iconBody = _clipToShape(
        Image(
          image: _cachedMemoryImage(iconBytes!, cachePx),
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.low,
          errorBuilder: (_, _, _) => _buildSculptedTile(spec),
        ),
      );
    } else {
      iconBody = _buildSculptedTile(spec);
    }

    final radius = iconShape == LauncherIconShape.squircle
        ? size * 0.28
        : size * 0.22;

    Widget badgedBody = (size >= 46 && !isLocked)
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: iconShape == LauncherIconShape.circle
                  ? BoxShape.circle
                  : BoxShape.rectangle,
              borderRadius: iconShape == LauncherIconShape.circle
                  ? null
                  : BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.36),
                  blurRadius: 10,
                  spreadRadius: -2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: iconBody,
          )
        : SizedBox(width: size, height: size, child: iconBody);

    if (isLocked) {
      badgedBody = Opacity(opacity: 0.36, child: badgedBody);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          badgedBody,
          if (isLocked)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F0B10),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.crimson.withValues(alpha: 0.88),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_rounded,
                        size: 9, color: AppColors.crimson),
                    if (remainingSeconds > 0) ...[
                      const SizedBox(width: 2),
                      Text(
                        _shortTimer(remainingSeconds),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _shortTimer(int secs) {
    if (secs >= 3600) return '${(secs / 3600).ceil()}h';
    if (secs >= 60) return '${(secs / 60).ceil()}m';
    return '${secs}s';
  }

  Widget _buildSculptedTile(_BrandIconSpec spec) {
    return _clipToShape(
      RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            isComplex: true,
            willChange: false,
            painter: _BrandIconPainter(spec: spec, fallbackLetter: _initial),
          ),
        ),
      ),
    );
  }

  String get _initial =>
      appName.trim().isNotEmpty ? appName.trim()[0].toUpperCase() : '?';

  static _BrandIconSpec _resolveBrandSpec(String pkg, String name) {
    final p = pkg.toLowerCase();
    final n = name.toLowerCase();

    if (p.contains('instagram') || n.contains('instagram')) {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.instagram,
        glowColor: Color(0xFFDD2A7B),
      );
    }
    if (p.contains('youtube') || n.contains('youtube')) {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.youtube,
        glowColor: Color(0xFFFF1A1A),
      );
    }
    if (p.contains('whatsapp') || n == 'whatsapp') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.whatsapp,
        glowColor: Color(0xFF25D366),
      );
    }
    if (p.contains('twitter') || n.startsWith('x ')) {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.xTwitter,
        glowColor: Color(0xFF64748B),
      );
    }
    if (p.contains('netflix') || n == 'netflix') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.netflix,
        glowColor: Color(0xFFE50914),
      );
    }
    if (p.contains('reddit') || n == 'reddit') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.reddit,
        glowColor: Color(0xFFFF4500),
      );
    }
    if (p.contains('spotify') || n == 'spotify') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.spotify,
        glowColor: Color(0xFF1ED760),
      );
    }
    if (p.contains('dialer') || n == 'phone') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.phone,
        glowColor: Color(0xFF10B981),
      );
    }
    if (p.contains('messaging') || n == 'messages' || p.endsWith('.mms')) {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.messages,
        glowColor: Color(0xFF38BDF8),
      );
    }
    if (p.contains('camera') || n == 'camera') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.camera,
        glowColor: Color(0xFF94A3B8),
      );
    }
    if (p.contains('paisa') || n.contains('pay')) {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.wallet,
        glowColor: Color(0xFF3B82F6),
      );
    }
    if (p.contains('maps') || n == 'maps') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.maps,
        glowColor: Color(0xFF14B8A6),
      );
    }
    if (p.contains('chrome') || n == 'chrome') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.chrome,
        glowColor: Color(0xFF4285F4),
      );
    }
    if (p.contains('deskclock') || n == 'clock') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.clock,
        glowColor: Color(0xFFF59E0B),
      );
    }
    if (p.contains('keep') || n == 'notes') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.notes,
        glowColor: Color(0xFFFBBF24),
      );
    }
    if (p.contains('settings') || n == 'settings') {
      return const _BrandIconSpec(
        glyph: _BrandGlyph.settings,
        glowColor: Color(0xFF94A3B8),
      );
    }
    return const _BrandIconSpec(
      glyph: _BrandGlyph.generic,
      glowColor: Color(0xFF6366F1),
    );
  }
}

class _BrandIconSpec {
  const _BrandIconSpec({
    required this.glyph,
    required this.glowColor,
  });

  final _BrandGlyph glyph;
  final Color glowColor;
}

class _BrandIconPainter extends CustomPainter {
  const _BrandIconPainter({
    required this.spec,
    required this.fallbackLetter,
  });

  final _BrandIconSpec spec;
  final String fallbackLetter;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);
    final rect = Offset.zero & size;

    switch (spec.glyph) {
      case _BrandGlyph.instagram:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                Color(0xFFFED373),
                Color(0xFFF15245),
                Color(0xFFD92E7F),
                Color(0xFF9B36B7),
                Color(0xFF515ECF),
              ],
            ).createShader(rect),
        );
        final frameRect = Rect.fromCenter(
            center: c, width: w * 0.62, height: h * 0.62);
        canvas.drawRRect(
          RRect.fromRectAndRadius(frameRect, Radius.circular(w * 0.17)),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.068,
        );
        canvas.drawCircle(
          c,
          w * 0.145,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.068,
        );
        canvas.drawCircle(
          Offset(w * 0.68, h * 0.32),
          w * 0.045,
          Paint()..color = Colors.white,
        );

      case _BrandGlyph.youtube:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
            ).createShader(rect),
        );
        final pill = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: w * 0.72, height: h * 0.50),
          Radius.circular(w * 0.15),
        );
        canvas.drawRRect(
          pill,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF2E2E), Color(0xFFD50000)],
            ).createShader(rect),
        );
        final tri = Path()
          ..moveTo(w * 0.43, h * 0.39)
          ..lineTo(w * 0.63, h * 0.50)
          ..lineTo(w * 0.43, h * 0.61)
          ..close();
        canvas.drawPath(tri, Paint()..color = Colors.white);

      case _BrandGlyph.whatsapp:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF5AF27A), Color(0xFF1DB954), Color(0xFF128C7E)],
            ).createShader(rect),
        );
        final bubble = Path()
          ..addOval(Rect.fromCircle(center: c, radius: w * 0.29))
          ..moveTo(w * 0.29, h * 0.65)
          ..lineTo(w * 0.22, h * 0.79)
          ..lineTo(w * 0.38, h * 0.74)
          ..close();
        canvas.drawPath(
          bubble,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.065
            ..strokeJoin = StrokeJoin.round,
        );
        final phoneArc = Path()
          ..moveTo(w * 0.39, h * 0.37)
          ..quadraticBezierTo(w * 0.36, h * 0.54, w * 0.58, h * 0.60);
        canvas.drawPath(
          phoneArc,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.085
            ..strokeCap = StrokeCap.round,
        );

      case _BrandGlyph.xTwitter:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E222B), Color(0xFF090B0F)],
            ).createShader(rect),
        );
        final p1 = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.078
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.29, h * 0.28), Offset(w * 0.71, h * 0.72), p1);
        canvas.drawLine(Offset(w * 0.71, h * 0.28), Offset(w * 0.29, h * 0.72), p1);

      case _BrandGlyph.netflix:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF191214), Color(0xFF090607)],
            ).createShader(rect),
        );
        final barPaint = Paint()..color = const Color(0xFFB80710);
        canvas.drawRect(Rect.fromLTWH(w * 0.30, h * 0.22, w * 0.11, h * 0.56), barPaint);
        canvas.drawRect(Rect.fromLTWH(w * 0.59, h * 0.22, w * 0.11, h * 0.56), barPaint);
        final ribbon = Path()
          ..moveTo(w * 0.30, h * 0.22)
          ..lineTo(w * 0.41, h * 0.22)
          ..lineTo(w * 0.70, h * 0.78)
          ..lineTo(w * 0.59, h * 0.78)
          ..close();
        canvas.drawPath(ribbon, Paint()..color = const Color(0xFFE50914));

      case _BrandGlyph.reddit:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF6428), Color(0xFFE03900)],
            ).createShader(rect),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.50, h * 0.56), width: w * 0.52, height: h * 0.38),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(Offset(w * 0.27, h * 0.50), w * 0.065, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(w * 0.73, h * 0.50), w * 0.065, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(w * 0.41, h * 0.54), w * 0.045, Paint()..color = const Color(0xFFFF4500));
        canvas.drawCircle(Offset(w * 0.59, h * 0.54), w * 0.045, Paint()..color = const Color(0xFFFF4500));
        canvas.drawLine(
          Offset(w * 0.50, h * 0.38),
          Offset(w * 0.62, h * 0.25),
          Paint()
            ..color = Colors.white
            ..strokeWidth = w * 0.045
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(w * 0.65, h * 0.25), w * 0.045, Paint()..color = Colors.white);

      case _BrandGlyph.spotify:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF181C20), Color(0xFF0B0E11)],
            ).createShader(rect),
        );
        canvas.drawCircle(c, w * 0.34, Paint()..color = const Color(0xFF1ED760));
        final wavePaint = Paint()
          ..color = const Color(0xFF0A0D10)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final dy = h * (0.41 + i * 0.095);
          final span = w * (0.20 - i * 0.028);
          wavePaint.strokeWidth = w * (0.056 - i * 0.008);
          final wave = Path()
            ..moveTo(c.dx - span, dy + h * 0.015)
            ..quadraticBezierTo(c.dx + w * 0.01, dy - h * 0.055, c.dx + span, dy + h * 0.03);
          canvas.drawPath(wave, wavePaint);
        }

      case _BrandGlyph.phone:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4ADE80), Color(0xFF10B981), Color(0xFF059669)],
            ).createShader(rect),
        );
        final receiver = Path()
          ..moveTo(w * 0.32, h * 0.30)
          ..quadraticBezierTo(w * 0.25, h * 0.56, w * 0.64, h * 0.72)
          ..quadraticBezierTo(w * 0.74, h * 0.66, w * 0.69, h * 0.57)
          ..quadraticBezierTo(w * 0.59, h * 0.55, w * 0.54, h * 0.50)
          ..quadraticBezierTo(w * 0.45, h * 0.43, w * 0.43, h * 0.33)
          ..quadraticBezierTo(w * 0.40, h * 0.25, w * 0.32, h * 0.30)
          ..close();
        canvas.drawPath(receiver, Paint()..color = Colors.white);

      case _BrandGlyph.messages:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
            ).createShader(rect),
        );
        final chat = Path()
          ..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.48), width: w * 0.60, height: h * 0.48))
          ..moveTo(w * 0.32, h * 0.64)
          ..lineTo(w * 0.24, h * 0.77)
          ..lineTo(w * 0.42, h * 0.70)
          ..close();
        canvas.drawPath(chat, Paint()..color = Colors.white);
        final dot = Paint()..color = const Color(0xFF2563EB);
        canvas.drawCircle(Offset(w * 0.38, h * 0.48), w * 0.036, dot);
        canvas.drawCircle(Offset(w * 0.50, h * 0.48), w * 0.036, dot);
        canvas.drawCircle(Offset(w * 0.62, h * 0.48), w * 0.036, dot);

      case _BrandGlyph.camera:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE2E8F0), Color(0xFF94A3B8)],
            ).createShader(rect),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c, width: w * 0.68, height: h * 0.52),
            Radius.circular(w * 0.11),
          ),
          Paint()..color = const Color(0xFF1E293B),
        );
        canvas.drawCircle(c, w * 0.19, Paint()..color = const Color(0xFF475569));
        canvas.drawCircle(
          c,
          w * 0.14,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFF38BDF8), Color(0xFF0F172A)],
            ).createShader(Rect.fromCircle(center: c, radius: w * 0.14)),
        );
        canvas.drawCircle(
          Offset(w * 0.45, h * 0.45),
          w * 0.038,
          Paint()..color = Colors.white.withValues(alpha: 0.75),
        );
        canvas.drawCircle(
          Offset(w * 0.72, h * 0.33),
          w * 0.028,
          Paint()..color = const Color(0xFFFACC15),
        );

      case _BrandGlyph.wallet:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ).createShader(rect),
        );
        final cardColors = [
          const Color(0xFF4285F4),
          const Color(0xFF34A853),
          const Color(0xFFFBBC05),
          const Color(0xFFEA4335),
        ];
        for (var i = 0; i < 4; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.22, h * (0.22 + i * 0.06), w * 0.56, h * 0.26),
              Radius.circular(w * 0.06),
            ),
            Paint()..color = cardColors[i],
          );
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.18, h * 0.44, w * 0.64, h * 0.34),
            Radius.circular(w * 0.09),
          ),
          Paint()..color = const Color(0xFF334155),
        );

      case _BrandGlyph.maps:
        canvas.drawRect(rect, Paint()..color = const Color(0xFFE2E8F0));
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.55, w, h * 0.45),
          Paint()..color = const Color(0xFF86EFAC),
        );
        canvas.drawLine(
          Offset(0, h * 0.78),
          Offset(w, h * 0.28),
          Paint()
            ..color = const Color(0xFF38BDF8)
            ..strokeWidth = w * 0.14,
        );
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.42),
          w * 0.18,
          Paint()..color = const Color(0xFFEF4444),
        );
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.42),
          w * 0.075,
          Paint()..color = Colors.white,
        );

      case _BrandGlyph.chrome:
        canvas.drawRect(rect, Paint()..color = Colors.white);
        final arcR = w * 0.33;
        final arcRect = Rect.fromCircle(center: c, radius: arcR);
        canvas.drawArc(arcRect, -math.pi * 0.85, math.pi * 0.75, true, Paint()..color = const Color(0xFFEA4335));
        canvas.drawArc(arcRect, -math.pi * 0.10, math.pi * 0.70, true, Paint()..color = const Color(0xFFFBBC05));
        canvas.drawArc(arcRect, math.pi * 0.60, math.pi * 0.55, true, Paint()..color = const Color(0xFF34A853));
        canvas.drawCircle(c, w * 0.165, Paint()..color = Colors.white);
        canvas.drawCircle(c, w * 0.13, Paint()..color = const Color(0xFF4285F4));

      case _BrandGlyph.clock:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ).createShader(rect),
        );
        canvas.drawCircle(c, w * 0.36, Paint()..color = Colors.white);
        final hand = Paint()
          ..color = const Color(0xFF0F172A)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.055;
        canvas.drawLine(c, Offset(w * 0.50, h * 0.27), hand);
        canvas.drawLine(c, Offset(w * 0.66, h * 0.56), hand);
        canvas.drawCircle(c, w * 0.045, Paint()..color = const Color(0xFFF59E0B));

      case _BrandGlyph.notes:
        canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFBEB));
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h * 0.28),
          Paint()..color = const Color(0xFFFACC15),
        );
        final rule = Paint()
          ..color = const Color(0xFFCBD5E1)
          ..strokeWidth = w * 0.03;
        canvas.drawLine(Offset(w * 0.2, h * 0.46), Offset(w * 0.8, h * 0.46), rule);
        canvas.drawLine(Offset(w * 0.2, h * 0.62), Offset(w * 0.8, h * 0.62), rule);
        canvas.drawLine(Offset(w * 0.2, h * 0.78), Offset(w * 0.62, h * 0.78), rule);

      case _BrandGlyph.settings:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF475569), Color(0xFF1E293B)],
            ).createShader(rect),
        );
        final gearPaint = Paint()
          ..color = const Color(0xFFE2E8F0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.09;
        canvas.drawCircle(c, w * 0.20, gearPaint);
        final tooth = Paint()
          ..color = const Color(0xFFE2E8F0)
          ..strokeWidth = w * 0.075
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(c.dx + math.cos(a) * w * 0.22, c.dy + math.sin(a) * h * 0.22),
            Offset(c.dx + math.cos(a) * w * 0.32, c.dy + math.sin(a) * h * 0.32),
            tooth,
          );
        }

      case _BrandGlyph.generic:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F46E5), Color(0xFF312E81)],
            ).createShader(rect),
        );
        final tp = TextPainter(
          text: TextSpan(
            text: fallbackLetter,
            style: TextStyle(
              color: Colors.white,
              fontSize: w * 0.46,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
    }

    // Universal top glass highlight + delicate specular bezel rim
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.26),
            Colors.white.withValues(alpha: 0.03),
            Colors.black.withValues(alpha: 0.14),
          ],
          stops: const [0.0, 0.36, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_BrandIconPainter oldDelegate) =>
      oldDelegate.spec.glyph != spec.glyph ||
      oldDelegate.fallbackLetter != fallbackLetter;
}

/// Precision arc gauge for Focus widget.
class MiniBudgetGauge extends StatelessWidget {
  const MiniBudgetGauge({
    super.key,
    required this.percentRemaining,
    required this.centerText,
    required this.subText,
    required this.accentColor,
    this.size = 76,
    this.strokeWidth = 4.5,
  });

  final int percentRemaining;
  final String centerText;
  final String subText;
  final Color accentColor;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final progress = (percentRemaining.clamp(0, 100)) / 100.0;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          progress: progress,
          accentColor: accentColor,
          trackColor: Colors.white.withValues(alpha: 0.14),
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                centerText,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: size * 0.21,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                subText,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: size * 0.13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color accentColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final arcRect = Rect.fromCircle(center: center, radius: radius);
    final sweepColors = accentColor == AppColors.crimson
        ? const [Color(0xFFF43F5E), Color(0xFFFB923C), Color(0xFFF43F5E)]
        : const [Color(0xFF10B981), Color(0xFF38BDF8), Color(0xFF10B981)];

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: sweepColors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(arcRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );

    if (progress > 0.02) {
      final tipAngle = -math.pi / 2 + 2 * math.pi * progress;
      final tip = Offset(
        center.dx + math.cos(tipAngle) * radius,
        center.dy + math.sin(tipAngle) * radius,
      );
      canvas.drawCircle(
        tip,
        strokeWidth * 1.15,
        Paint()..color = sweepColors[1].withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        tip,
        strokeWidth * 0.55,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}

String formatCompactRemaining(int seconds) =>
    BudgetEngine.formatMinutesSeconds(seconds);
