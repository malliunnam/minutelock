import 'dart:math' as math;

import '../models/minutelock_models.dart';

/// Pure functions for scroll budget calculations, schedule matching, and formatting.
abstract final class BudgetEngine {
  /// Returns true for system Phone / Dialer and Carrier Text Messaging (SMS) apps.
  /// These essential communication tools remain unlocked in every mode.
  static bool isAlwaysAllowedEssentialPackage(String packageName) {
    final p = packageName.toLowerCase();
    return p == 'com.google.android.dialer' ||
        p == 'com.android.dialer' ||
        p == 'com.samsung.android.dialer' ||
        p == 'com.oneplus.dialer' ||
        p == 'com.android.incallui' ||
        p == 'com.samsung.android.incallui' ||
        p == 'com.android.server.telecom' ||
        p.endsWith('.dialer') ||
        p == 'com.google.android.apps.messaging' ||
        p == 'com.android.mms' ||
        p == 'com.samsung.android.messaging' ||
        p == 'com.oneplus.mms' ||
        p.endsWith('.mms') ||
        p == 'com.android.messaging';
  }

  static int getAppTotalUsedSeconds(MonitoredApp app) {
    return app.usedMinutesToday * 60 + app.usedSecondsRemainder;
  }

  static int getGroupUsedSeconds(String groupId, List<MonitoredApp> apps) {
    return apps
        .where((app) => app.isSelected && app.groupId == groupId)
        .fold<int>(0, (sum, app) => sum + getAppTotalUsedSeconds(app));
  }

  static int getGroupRemainingSeconds(
    BudgetGroup group,
    List<MonitoredApp> apps,
  ) {
    final limitSeconds = group.dailyLimitMinutes * 60;
    final usedSeconds = getGroupUsedSeconds(group.id, apps);
    return math.max(0, limitSeconds - usedSeconds);
  }

  static BudgetSummary getTotalBudgetSummary(
    List<BudgetGroup> groups,
    List<MonitoredApp> apps,
  ) {
    final totalLimitSeconds = groups.fold<int>(
      0,
      (sum, g) => sum + g.dailyLimitMinutes * 60,
    );
    final totalUsedSeconds = groups.fold<int>(
      0,
      (sum, g) =>
          sum + math.min(g.dailyLimitMinutes * 60, getGroupUsedSeconds(g.id, apps)),
    );
    final totalRemainingSeconds =
        math.max(0, totalLimitSeconds - totalUsedSeconds);
    final percentRemaining = totalLimitSeconds > 0
        ? ((totalRemainingSeconds / totalLimitSeconds) * 100).round()
        : 0;

    return BudgetSummary(
      totalLimitSeconds: totalLimitSeconds,
      totalUsedSeconds: totalUsedSeconds,
      totalRemainingSeconds: totalRemainingSeconds,
      percentRemaining: percentRemaining,
    );
  }

  static bool isScheduleActiveAt(LockSchedule schedule, [DateTime? now]) {
    if (!schedule.enabled) return false;
    final current = now ?? DateTime.now();

    // Dart weekday: 1 (Mon) .. 7 (Sun). Convert to 0 (Sun) .. 6 (Sat).
    final day = current.weekday % 7;
    final currentMinutes = current.hour * 60 + current.minute;
    final startMinutes = schedule.startHour * 60 + schedule.startMinute;
    final endMinutes = schedule.endHour * 60 + schedule.endMinute;

    if (startMinutes <= endMinutes) {
      return schedule.daysOfWeek.contains(day) &&
          currentMinutes >= startMinutes &&
          currentMinutes < endMinutes;
    }

    // Overnight schedule (e.g., 22:30 -> 06:30)
    final prevDay = (day + 6) % 7;
    final inEveningPart =
        schedule.daysOfWeek.contains(day) && currentMinutes >= startMinutes;
    final inMorningPart =
        schedule.daysOfWeek.contains(prevDay) && currentMinutes < endMinutes;

    return inEveningPart || inMorningPart;
  }

  static int getScheduleRemainingSeconds(
    LockSchedule schedule, [
    DateTime? now,
  ]) {
    final current = now ?? DateTime.now();
    if (!isScheduleActiveAt(schedule, current)) return 0;

    var end = DateTime(
      current.year,
      current.month,
      current.day,
      schedule.endHour,
      schedule.endMinute,
    );
    if (!end.isAfter(current)) {
      end = end.add(const Duration(days: 1));
    }
    return math.max(1, end.difference(current).inSeconds);
  }

  static int getSecondsUntilDailyReset(int resetHour, [DateTime? now]) {
    final current = now ?? DateTime.now();
    var target = DateTime(current.year, current.month, current.day, resetHour);
    if (!target.isAfter(current)) {
      target = target.add(const Duration(days: 1));
    }
    return math.max(1, target.difference(current).inSeconds);
  }

  static LockReason evaluateAppLockReason({
    required MonitoredApp app,
    required List<BudgetGroup> groups,
    required List<MonitoredApp> apps,
    required List<LockSchedule> schedules,
    required DateTime? quickFocusEndsAt,
    required DateTime? emergencyUnlockEndsAt,
    Map<String, DateTime> appLockUntil = const {},
    int resetHour = 5,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();

    if (isAlwaysAllowedEssentialPackage(app.packageNameAndroid) ||
        !app.isSelected) {
      return const UnlockedReason();
    }

    // Unbreakable per-app timed lock cannot be bypassed by emergency pass.
    final appUntil = appLockUntil[app.id];
    if (appUntil != null && current.isBefore(appUntil)) {
      final remainingSeconds = math.max(1, appUntil.difference(current).inSeconds);
      return AppTimedLockReason(
        unlocksAt: appUntil,
        remainingSeconds: remainingSeconds,
      );
    }

    // Unbreakable Quick Deep Focus sprint cannot be bypassed until timer finishes.
    if (quickFocusEndsAt != null && current.isBefore(quickFocusEndsAt)) {
      final diffMs = quickFocusEndsAt.difference(current).inMilliseconds;
      final remainingMinutes = math.max(1, (diffMs / 60000).ceil());
      final remainingSeconds = math.max(1, (diffMs / 1000).ceil());
      return QuickFocusReason(
        remainingMinutes: remainingMinutes,
        remainingSeconds: remainingSeconds,
      );
    }

    for (final schedule in schedules) {
      if (isScheduleActiveAt(schedule, current)) {
        return ScheduleActiveReason(
          schedule.name,
          remainingSeconds: getScheduleRemainingSeconds(schedule, current),
        );
      }
    }

    if (emergencyUnlockEndsAt != null &&
        current.isBefore(emergencyUnlockEndsAt)) {
      return const UnlockedReason();
    }

    for (final group in groups) {
      if (group.id == app.groupId) {
        final remainingSeconds = getGroupRemainingSeconds(group, apps);
        if (remainingSeconds <= 0) {
          return BudgetExhaustedReason(
            group.name,
            remainingSeconds: getSecondsUntilDailyReset(resetHour, current),
          );
        }
        break;
      }
    }

    return const UnlockedReason();
  }

  static String formatMinutesSeconds(int totalSeconds) {
    final safe = math.max(0, totalSeconds);
    final mins = safe ~/ 60;
    final secs = safe % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  static String formatDurationHms(int totalSeconds) {
    final safe = math.max(0, totalSeconds);
    final hours = safe ~/ 3600;
    final mins = (safe % 3600) ~/ 60;
    final secs = safe % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  static String formatScheduleTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  static String getTimeUntilDailyReset(int resetHour, [DateTime? now]) {
    final current = now ?? DateTime.now();
    var target = DateTime(current.year, current.month, current.day, resetHour);
    if (!target.isAfter(current)) {
      target = target.add(const Duration(days: 1));
    }
    final diffMinutes = math.max(
      1,
      (target.difference(current).inMilliseconds / 60000).ceil(),
    );
    final hours = diffMinutes ~/ 60;
    final mins = diffMinutes % 60;
    return '${hours}h ${mins}m';
  }
}
