import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../theme/app_theme.dart';

/// OxygenOS Zen Space inspired full-screen calm mode (unbreakable until 00:00).
/// Only Phone emergency dialer is accessible during an active Zen session.
class ZenSpaceOverlay extends StatelessWidget {
  const ZenSpaceOverlay({
    super.key,
    required this.remainingSeconds,
    required this.onOpenPhone,
  });

  final int remainingSeconds;
  final ValueChanged<InstalledApp> onOpenPhone;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 560;

    return Positioned.fill(
      child: Material(
        color: const Color(0xFF040A08),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 1.1,
              colors: [
                AppColors.emerald.withValues(alpha: 0.16),
                const Color(0xFF040A08),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 420 : double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.emerald.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Text(
                          'ZEN SPACE • UNBREAKABLE',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.emerald.withValues(alpha: 0.08),
                          border: Border.all(
                            color: AppColors.emerald.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.spa_outlined,
                                size: 28, color: AppColors.emerald),
                            const SizedBox(height: 8),
                            Text(
                              BudgetEngine.formatDurationHms(remainingSeconds),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const Text(
                        'Put the phone down.\nBreathe and focus.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'All apps are paused until the Zen timer completes. Cannot be exited early.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      OutlinedButton.icon(
                        onPressed: () => onOpenPhone(
                          const InstalledApp(
                            name: 'Phone',
                            packageNameAndroid: 'com.google.android.dialer',
                            isSystemEssential: true,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.call_outlined,
                            size: 18, color: Colors.white),
                        label: const Text(
                          'Emergency Calls Only',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
