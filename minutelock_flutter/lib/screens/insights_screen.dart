import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  Widget build(BuildContext context) {
    final insights = controller.weeklyInsights;
    final permissions = controller.permissions;
    final maxMinutes = insights.fold<int>(
      60,
      (acc, d) => math.max(acc, math.max(d.usedMinutes, d.budgetMinutes)),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, 36),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Current Streak',
                value: '${controller.streakDays} Days',
                valueColor: AppColors.emerald,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: _StatCard(
                icon: Icons.hourglass_bottom_rounded,
                label: 'Saved This Week',
                value: '4h 15m',
                valueColor: Color(0xFF38BDF8),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Weekly Usage vs. Budget',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '55m goal',
                      style: TextStyle(
                        color: AppColors.emerald,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 152,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in insights)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${day.usedMinutes}m',
                              style: TextStyle(
                                color: day.withinBudget
                                    ? Colors.white.withValues(alpha: 0.72)
                                    : AppColors.crimson,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 20,
                              height: 98,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor:
                                    (day.usedMinutes / maxMinutes).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: day.withinBudget
                                          ? const [
                                              Color(0xFF38BDF8),
                                              AppColors.emerald,
                                            ]
                                          : const [
                                              AppColors.crimson,
                                              Color(0xFFFB923C),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (day.withinBudget
                                                ? AppColors.emerald
                                                : AppColors.crimson)
                                            .withValues(alpha: 0.35),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              day.dayLabel,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Native Blocker Bridge Status',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                permissions.isNativeBridgeAvailable
                    ? 'Native Flutter MethodChannel blocker module connected.'
                    : 'Running in Web Preview Mode. Install the Android APK for OS-level UsageStats & Accessibility blocking.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _PermissionRow(
                icon: Icons.home_rounded,
                name: 'Default Android Home Launcher',
                status: permissions.isDefaultLauncher
                    ? 'Active'
                    : 'Tap to Set Default',
                granted: permissions.isDefaultLauncher,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller
                        .requestNativePermission(BlockerPermissionKind.launcher)
                    : null,
              ),
              _PermissionRow(
                icon: Icons.bar_chart_rounded,
                name: 'Android UsageStatsManager',
                status:
                    permissions.usageAccessGranted ? 'Granted' : 'Setup Ready',
                granted: permissions.usageAccessGranted,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller
                        .requestNativePermission(BlockerPermissionKind.usage)
                    : null,
              ),
              _PermissionRow(
                icon: Icons.layers_rounded,
                name: 'Android Overlay Permission',
                status: permissions.overlayGranted ? 'Granted' : 'Setup Ready',
                granted: permissions.overlayGranted,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller
                        .requestNativePermission(BlockerPermissionKind.overlay)
                    : null,
              ),
              _PermissionRow(
                icon: Icons.security_rounded,
                name: 'Android Accessibility Service',
                status:
                    permissions.accessibilityEnabled ? 'Active' : 'Setup Ready',
                granted: permissions.accessibilityEnabled,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller.requestNativePermission(
                        BlockerPermissionKind.accessibility)
                    : null,
              ),
              _PermissionRow(
                icon: Icons.apple_rounded,
                name: 'iOS FamilyControls / ManagedSettings',
                status: permissions.screenTimeAuthorized
                    ? 'Authorized (Pick Apps)'
                    : 'Setup Ready',
                granted: permissions.screenTimeAuthorized,
                onTap: permissions.isNativeBridgeAvailable
                    ? () {
                        if (permissions.screenTimeAuthorized) {
                          controller.openIosFamilyActivityPicker();
                        } else {
                          controller.requestNativePermission(
                              BlockerPermissionKind.screentime);
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassSurface(
          borderRadius: 20,
          enableBlur: false,
          baseOpacity: 0.08,
          highlightOpacity: 0.30,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: controller.isAnyLockActive
                ? null
                : () {
                    Navigator.of(context).pop();
                    controller.replayOnboarding();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    controller.isAnyLockActive
                        ? Icons.lock
                        : Icons.restart_alt_rounded,
                    size: 18,
                    color: controller.isAnyLockActive
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    controller.isAnyLockActive
                        ? 'Onboarding Locked While Timer Active'
                        : 'Replay Onboarding Setup',
                    style: TextStyle(
                      color: controller.isAnyLockActive
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      borderRadius: 22,
      enableBlur: false,
      baseOpacity: 0.11,
      highlightOpacity: 0.38,
      accentGlowColor: valueColor,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: valueColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.name,
    required this.status,
    required this.granted,
    this.onTap,
  });

  final IconData icon;
  final String name;
  final String status;
  final bool granted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: granted ? AppColors.emerald : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (granted ? AppColors.emerald : AppColors.amber)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: granted ? AppColors.emerald : AppColors.amber,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
