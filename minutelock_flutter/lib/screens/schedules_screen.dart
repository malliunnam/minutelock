import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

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
        // Hero Shield Status Card
        LiquidGlassSurface(
          borderRadius: 26,
          enableBlur: false,
          baseOpacity: 0.11,
          highlightOpacity: 0.38,
          accentGlowColor:
              strict.enabled ? AppColors.emerald : AppColors.amber,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (strict.enabled ? AppColors.emerald : AppColors.amber)
                      .withValues(alpha: 0.18),
                  border: Border.all(
                    color: (strict.enabled ? AppColors.emerald : AppColors.amber)
                        .withValues(alpha: 0.50),
                  ),
                ),
                child: Icon(
                  strict.enabled ? Icons.verified_user_rounded : Icons.shield_outlined,
                  color: strict.enabled ? AppColors.emerald : AppColors.amber,
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strict.enabled ? 'IRON LOCK ARMED' : 'STANDARD GUARD',
                      style: TextStyle(
                        color: strict.enabled ? AppColors.emerald : AppColors.amber,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Schedules & Anti-Bypass',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Phone Calls & SMS remain unlocked in all modes.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.62),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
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
            highlightOpacity: 0.36,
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
                        'Anti-Bypass Lock Active',
                        style: TextStyle(
                          color: AppColors.crimson,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Rules and schedules are frozen until the active timer finishes.',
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
                    const dayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: (activeNow
                                          ? AppColors.crimson
                                          : Colors.white)
                                      .withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  schedule.id == 'bedtime-detox'
                                      ? Icons.bedtime_outlined
                                      : Icons.work_outline_rounded,
                                  size: 17,
                                  color: activeNow
                                      ? AppColors.crimson
                                      : Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            schedule.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (activeNow) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.crimson
                                                  .withValues(alpha: 0.20),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: AppColors.crimson
                                                    .withValues(alpha: 0.5),
                                              ),
                                            ),
                                            child: const Text(
                                              'ACTIVE',
                                              style: TextStyle(
                                                color: AppColors.crimson,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${BudgetEngine.formatScheduleTime(schedule.startHour, schedule.startMinute)} → ${BudgetEngine.formatScheduleTime(schedule.endHour, schedule.endMinute)}',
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
                                    : (_) =>
                                        controller.toggleSchedule(schedule.id),
                                activeThumbColor: AppColors.emerald,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (var d = 0; d < 7; d++)
                                Container(
                                  width: 24,
                                  height: 24,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: schedule.daysOfWeek.contains(d)
                                        ? Colors.white.withValues(alpha: 0.16)
                                        : Colors.white.withValues(alpha: 0.04),
                                    border: Border.all(
                                      color: schedule.daysOfWeek.contains(d)
                                          ? Colors.white.withValues(alpha: 0.34)
                                          : Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    dayLetters[d],
                                    style: TextStyle(
                                      color: schedule.daysOfWeek.contains(d)
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.36),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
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
                subtitle:
                    'Hard-lock apps immediately when budget reaches 00:00.',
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
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                    fontSize: 14.5,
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
