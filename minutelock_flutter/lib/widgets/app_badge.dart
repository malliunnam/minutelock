import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../theme/app_theme.dart';

/// Market-grade sculpted squircle app icon (real Android icon or rich brand glyph).
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.appName,
    required this.packageName,
    this.iconBytes,
    this.isLocked = false,
    this.remainingSeconds = 0,
    this.size = 54,
  });

  final String appName;
  final String packageName;
  final Uint8List? iconBytes;
  final bool isLocked;
  final int remainingSeconds;
  final double size;

  @override
  Widget build(BuildContext context) {
    final squircleShape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(size * 0.42),
    );
    final spec = _resolveBrandSpec(packageName, appName);

    Widget iconBody;
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      iconBody = ClipPath(
        clipper: ShapeBorderClipper(shape: squircleShape),
        child: Image.memory(
          iconBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildVectorTile(spec, squircleShape),
        ),
      );
    } else {
      iconBody = _buildVectorTile(spec, squircleShape);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isLocked ? 0.36 : 1.0,
            child: Container(
              width: size,
              height: size,
              decoration: ShapeDecoration(
                shape: squircleShape,
                shadows: isLocked
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.44),
                          blurRadius: 14,
                          spreadRadius: -2,
                          offset: const Offset(0, 7),
                        ),
                        BoxShadow(
                          color: spec.gradient.first.withValues(alpha: 0.18),
                          blurRadius: 12,
                          spreadRadius: -3,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: iconBody,
            ),
          ),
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
                    color: AppColors.crimson.withValues(alpha: 0.8),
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

  Widget _buildVectorTile(_BrandIconSpec spec, ContinuousRectangleBorder shape) {
    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: spec.gradient,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Subtle iOS specular top sheen
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.26),
                    Colors.white.withValues(alpha: 0.04),
                    Colors.black.withValues(alpha: 0.16),
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
            // Specular edge bevel
            Container(
              decoration: ShapeDecoration(
                shape: ContinuousRectangleBorder(
                  borderRadius: shape.borderRadius,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 0.9,
                  ),
                ),
              ),
            ),
            Center(
              child: spec.letterMark != null
                  ? Text(
                      spec.letterMark!,
                      style: TextStyle(
                        color: spec.fgColor,
                        fontSize: size * 0.44,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    )
                  : Icon(
                      spec.icon ?? Icons.apps_rounded,
                      size: size * 0.52,
                      color: spec.fgColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static _BrandIconSpec _resolveBrandSpec(String pkg, String name) {
    final p = pkg.toLowerCase();
    final n = name.toLowerCase();

    if (p.contains('instagram') || n.contains('instagram')) {
      return const _BrandIconSpec(
        gradient: [Color(0xFFF58529), Color(0xFFDD2A7B), Color(0xFF8134AF)],
        icon: Icons.camera_alt_outlined,
        fgColor: Colors.white,
      );
    }
    if (p.contains('youtube') || n.contains('youtube')) {
      return const _BrandIconSpec(
        gradient: [Color(0xFFFF1A1A), Color(0xFFCC0000)],
        icon: Icons.play_arrow_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('whatsapp') || n == 'whatsapp') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF25D366), Color(0xFF128C7E)],
        icon: Icons.chat_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('twitter') || n.startsWith('x ')) {
      return const _BrandIconSpec(
        gradient: [Color(0xFF1A1D24), Color(0xFF0B0D11)],
        letterMark: '𝕏',
        fgColor: Colors.white,
      );
    }
    if (p.contains('netflix') || n == 'netflix') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF1A1416), Color(0xFF0B090A)],
        letterMark: 'N',
        fgColor: Color(0xFFE50914),
      );
    }
    if (p.contains('reddit') || n == 'reddit') {
      return const _BrandIconSpec(
        gradient: [Color(0xFFFF5722), Color(0xFFD83B01)],
        icon: Icons.forum_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('spotify') || n == 'spotify') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF1ED760), Color(0xFF169C46)],
        icon: Icons.graphic_eq_rounded,
        fgColor: Color(0xFF061B0D),
      );
    }
    if (p.contains('dialer') || n == 'phone') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF34D399), Color(0xFF059669)],
        icon: Icons.call_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('messaging') || n == 'messages') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF38BDF8), Color(0xFF2563EB)],
        icon: Icons.chat_bubble_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('camera') || n == 'camera') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF334155), Color(0xFF1E293B)],
        icon: Icons.photo_camera_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('paisa') || n.contains('pay')) {
      return const _BrandIconSpec(
        gradient: [Color(0xFF60A5FA), Color(0xFF1D4ED8)],
        icon: Icons.account_balance_wallet_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('maps') || n == 'maps') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF2DD4BF), Color(0xFF0F766E)],
        icon: Icons.near_me_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('chrome') || n == 'chrome') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF4285F4), Color(0xFF1A73E8)],
        icon: Icons.public_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('deskclock') || n == 'clock') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF6366F1), Color(0xFF4338CA)],
        icon: Icons.alarm_rounded,
        fgColor: Colors.white,
      );
    }
    if (p.contains('keep') || n == 'notes') {
      return const _BrandIconSpec(
        gradient: [Color(0xFFFBBF24), Color(0xFFD97706)],
        icon: Icons.edit_note_rounded,
        fgColor: Color(0xFF231602),
      );
    }
    if (p.contains('settings') || n == 'settings') {
      return const _BrandIconSpec(
        gradient: [Color(0xFF475569), Color(0xFF1E293B)],
        icon: Icons.settings_rounded,
        fgColor: Colors.white,
      );
    }
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return _BrandIconSpec(
      gradient: const [Color(0xFF3B4254), Color(0xFF1F2430)],
      letterMark: initial,
      fgColor: Colors.white,
    );
  }
}

class _BrandIconSpec {
  const _BrandIconSpec({
    required this.gradient,
    required this.fgColor,
    this.icon,
    this.letterMark,
  });

  final List<Color> gradient;
  final Color fgColor;
  final IconData? icon;
  final String? letterMark;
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
          trackColor: Colors.white.withValues(alpha: 0.12),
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
                  fontWeight: FontWeight.w500,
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

    final arcPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}

String formatCompactRemaining(int seconds) =>
    BudgetEngine.formatMinutesSeconds(seconds);
