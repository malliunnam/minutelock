import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  Widget build(BuildContext context) {
    final locked = controller.isEditingLocked;
    final summary = controller.budgetSummary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, 36),
      children: [
        // Hero Budget Summary Card
        LiquidGlassSurface(
          borderRadius: 26,
          enableBlur: false,
          baseOpacity: 0.11,
          highlightOpacity: 0.38,
          accentGlowColor:
              summary.totalRemainingSeconds <= 0 ? AppColors.crimson : AppColors.emerald,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SCROLL BUDGETS',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.60),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left today',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Shared daily limits across ${controller.apps.where((a) => a.isSelected).length} guarded apps.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.64),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              MiniBudgetGauge(
                percentRemaining: summary.percentRemaining,
                centerText: '${summary.percentRemaining}%',
                subText: 'LEFT',
                accentColor: summary.totalRemainingSeconds <= 0
                    ? AppColors.crimson
                    : AppColors.emerald,
                size: 64,
                strokeWidth: 4.5,
              ),
            ],
          ),
        ),
        if (locked) ...[
          const SizedBox(height: AppSpacing.md),
          LiquidGlassSurface(
            borderRadius: 20,
            enableBlur: false,
            baseOpacity: 0.14,
            highlightOpacity: 0.35,
            accentGlowColor: AppColors.crimson,
            tintColor: AppColors.crimson,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: const Row(
              children: [
                Icon(Icons.lock_rounded, color: AppColors.crimson, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anti-Bypass Protection Active',
                        style: TextStyle(
                          color: AppColors.crimson,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Budget editing is frozen until the active lock or focus timer ends.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        for (final group in controller.groups) ...[
          LiquidGlassSurface(
            borderRadius: 24,
            enableBlur: false,
            baseOpacity: 0.10,
            highlightOpacity: 0.36,
            accentGlowColor: group.accentColor,
            padding: const EdgeInsets.all(AppSpacing.md),
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${BudgetEngine.formatMinutesSeconds(controller.getGroupRemaining(group.id))} remaining • ${group.perSessionCapMinutes}m/session cap',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: group.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: group.accentColor.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        '${group.dailyLimitMinutes}m',
                        style: TextStyle(
                          color: group.accentColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final remSecs = controller.getGroupRemaining(group.id);
                    final capSecs = group.dailyLimitMinutes * 60;
                    final frac = capSecs > 0
                        ? (remSecs / capSecs).clamp(0.0, 1.0)
                        : 0.0;
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: frac,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          frac <= 0.15 ? AppColors.crimson : group.accentColor,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StepButton(
                        label: '− 5 min',
                        disabled: locked,
                        onTap: () => controller.updateGroupBudget(
                          group.id,
                          group.dailyLimitMinutes - 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StepButton(
                        label: '+ 5 min',
                        disabled: locked,
                        onTap: () => controller.updateGroupBudget(
                          group.id,
                          group.dailyLimitMinutes + 5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.34,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Guarded Apps',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${controller.apps.where((a) => a.isSelected).length} active',
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final app in controller.apps) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      AppBadge(
                        appName: app.name,
                        packageName: app.packageNameAndroid,
                        isLocked: controller.getAppLockReason(app.id).isLocked,
                        size: 36,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${controller.groups.where((g) => g.id == app.groupId).firstOrNull?.name ?? 'Social Scroll'} • ${app.usedMinutesToday}m used',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.56),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: app.isSelected,
                        onChanged: locked
                            ? null
                            : (_) => controller.toggleAppSelection(app.id),
                        activeThumbColor: AppColors.emerald,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.42 : 1.0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: disabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
