import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  Widget build(BuildContext context) {
    final locked = controller.isEditingLocked;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, 36),
      children: [
        const Text(
          'Scroll Budgets',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Group distracting apps under shared daily minute caps.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        if (locked) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.crimson.withValues(alpha: 0.14),
              border: Border.all(color: AppColors.crimson),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Anti-Bypass Protection Active',
                  style: TextStyle(
                    color: AppColors.crimson,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Budget editing is locked while a quota is exhausted or Focus Lock is running.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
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
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${BudgetEngine.formatMinutesSeconds(controller.getGroupRemaining(group.id))} remaining today • ${group.perSessionCapMinutes}m/session cap',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${group.dailyLimitMinutes}m',
                      style: TextStyle(
                        color: group.accentColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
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
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          frac <= 0.15 ? AppColors.crimson : group.accentColor,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _StepButton(
                        label: '-5 min',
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
                        label: '+5 min',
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
              const Text(
                'Monitored Apps',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final app in controller.apps) ...[
                Container(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${controller.groups.where((g) => g.id == app.groupId).firstOrNull?.name ?? 'Default'} • ${app.packageNameAndroid}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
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
                        activeThumbColor: AppColors.primary,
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
      opacity: disabled ? 0.45 : 1.0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: disabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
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
