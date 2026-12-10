import 'package:material_ui/material_ui.dart';

/// Refined neutral Obsidian / Zinc design system (Linear / Nothing OS aesthetic).
abstract final class AppColors {
  static const Color bg = Color(0xFF09090B);
  static const Color outerBackdrop = Color(0xFF060608);
  static const Color surface = Color(0xFF131317);
  static const Color surfaceElevated = Color(0xFF1B1B20);
  static const Color border = Color(0x12FFFFFF);
  static const Color borderSubtle = Color(0x0AFFFFFF);
  static const Color textPrimary = Color(0xFFFAFAFA);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF52525B);
  static const Color primary = Color(0xFFFAFAFA);
  static const Color emerald = Color(0xFF22C55E);
  static const Color amber = Color(0xFFF59E0B);
  static const Color crimson = Color(0xFFF43F5E);
  static const Color violet = Color(0xFFA78BFA);
  static const Color white = Color(0xFFFFFFFF);
}

abstract final class AppSpacing {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
}

abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 22;
  static const double pill = 999;
}

ThemeData buildMinuteLockTheme() {
  const fontFallback = ['SF Pro Display', 'Inter', 'Segoe UI', 'sans-serif'];
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamilyFallback: fontFallback,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.textPrimary,
      secondary: AppColors.emerald,
      surface: AppColors.surface,
      error: AppColors.crimson,
      onPrimary: AppColors.bg,
      onSurface: AppColors.textPrimary,
    ),
    dividerColor: AppColors.border,
  );
}
