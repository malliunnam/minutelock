import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  Widget build(BuildContext context) {
    final locked = controller.isEditingLocked;
    final strict = controller.strictConfig;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, 36),
      children: [
        const Text(
          'Schedules & Strict Rules',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Automate Bedtime Lock, Deep Work windows, and zero-bypass guards.',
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
                  'Anti-Bypass Lock Active',
                  style: TextStyle(
                    color: AppColors.crimson,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Strict rules and schedules are frozen and cannot be turned off until the active lock timer finishes.',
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
                'Scheduled Lock Windows',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final schedule in controller.schedules) ...[
                Builder(
                  builder: (context) {
                    final activeNow = BudgetEngine.isScheduleActiveAt(schedule);
                    return Container(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      schedule.name,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (activeNow) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.crimson
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'ACTIVE NOW',
                                          style: TextStyle(
                                            color: AppColors.crimson,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${BudgetEngine.formatScheduleTime(schedule.startHour, schedule.startMinute)} – ${BudgetEngine.formatScheduleTime(schedule.endHour, schedule.endMinute)}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: schedule.enabled,
                            onChanged: locked
                                ? null
                                : (_) => controller.toggleSchedule(schedule.id),
                            activeThumbColor: AppColors.primary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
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
                'Strict Anti-Bypass Protection',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _RuleSwitchRow(
                title: 'Strict Mode Enforcement',
                subtitle: 'Hard-lock apps immediately when budget reaches 00:00.',
                value: strict.enabled,
                activeColor: AppColors.emerald,
                onChanged: locked
                    ? null
                    : (val) => controller.toggleStrictSetting(enabled: val),
              ),
              _RuleSwitchRow(
                title: 'Lock Budget Editing',
                subtitle:
                    'Block raising limits, resetting, or unchecking apps while locked.',
                value: strict.preventEditWhenLocked,
                activeColor: AppColors.emerald,
                onChanged: locked
                    ? null
                    : (val) => controller.toggleStrictSetting(
                          preventEditWhenLocked: val,
                        ),
              ),
              _RuleSwitchRow(
                title: 'Allow 1 Emergency Pass / Day',
                subtitle:
                    'Off by default. Cannot be enabled while any app or timer is locked.',
                value: strict.emergencyUnlockAllowed,
                activeColor: AppColors.amber,
                onChanged: locked
                    ? null
                    : (val) => controller.toggleStrictSetting(
                          emergencyUnlockAllowed: val,
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RuleSwitchRow extends StatelessWidget {
  const _RuleSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: activeColor,
          ),
        ],
      ),
    );
  }
}
