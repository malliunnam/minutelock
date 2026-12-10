import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';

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
        const Text(
          'Insights & Native Setup',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Weekly scroll discipline and OS-level blocker bridge status.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Current Streak',
                value: '${controller.streakDays} Days',
                valueColor: AppColors.emerald,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: _StatCard(
                label: 'Saved This Week',
                value: '4h 15m',
                valueColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weekly Usage vs. Budget',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 145,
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
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 18,
                              height: 96,
                              decoration: BoxDecoration(
                                color: AppColors.bg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor:
                                    (day.usedMinutes / maxMinutes).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: day.withinBudget
                                        ? AppColors.emerald
                                        : AppColors.crimson,
                                    borderRadius: BorderRadius.circular(6),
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
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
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
                    : 'Running in Dart/UI Simulation Mode (Web/Desktop). On Android/iOS, native MethodChannel bridges connect OS-level blockers.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _PermissionRow(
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
                name: 'Android Overlay Permission',
                status: permissions.overlayGranted ? 'Granted' : 'Setup Ready',
                granted: permissions.overlayGranted,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller
                        .requestNativePermission(BlockerPermissionKind.overlay)
                    : null,
              ),
              _PermissionRow(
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
                name: 'iOS FamilyControls / ManagedSettings',
                status: permissions.screenTimeAuthorized
                    ? 'Authorized'
                    : 'Template Ready',
                granted: permissions.screenTimeAuthorized,
                onTap: permissions.isNativeBridgeAvailable
                    ? () => controller.requestNativePermission(
                        BlockerPermissionKind.screentime)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: controller.isAnyLockActive
                ? null
                : () {
                    Navigator.of(context).pop();
                    controller.replayOnboarding();
                  },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            icon: Icon(
              controller.isAnyLockActive ? Icons.lock : Icons.restart_alt_rounded,
              size: 18,
              color: controller.isAnyLockActive
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
            ),
            label: Text(
              controller.isAnyLockActive
                  ? 'Onboarding Locked While Timer Active'
                  : 'Replay Onboarding Setup',
              style: TextStyle(
                color: controller.isAnyLockActive
                    ? AppColors.textMuted
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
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
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 22,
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
    required this.name,
    required this.status,
    required this.granted,
    this.onTap,
  });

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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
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
            Text(
              status,
              style: TextStyle(
                color: granted ? AppColors.emerald : AppColors.amber,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
