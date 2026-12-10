import type {
  BudgetGroup,
  LockReason,
  LockSchedule,
  MonitoredApp,
} from '../types/minutelock';

export function getAppTotalUsedSeconds(app: MonitoredApp): number {
  return app.usedMinutesToday * 60 + app.usedSecondsRemainder;
}

export function getGroupUsedSeconds(
  groupId: string,
  apps: MonitoredApp[]
): number {
  return apps
    .filter((app) => app.isSelected && app.groupId === groupId)
    .reduce((sum, app) => sum + getAppTotalUsedSeconds(app), 0);
}

export function getGroupRemainingSeconds(
  group: BudgetGroup,
  apps: MonitoredApp[]
): number {
  const limitSeconds = group.dailyLimitMinutes * 60;
  const usedSeconds = getGroupUsedSeconds(group.id, apps);
  return Math.max(0, limitSeconds - usedSeconds);
}

export function getTotalBudgetSummary(
  groups: BudgetGroup[],
  apps: MonitoredApp[]
): {
  totalLimitSeconds: number;
  totalUsedSeconds: number;
  totalRemainingSeconds: number;
  percentRemaining: number;
} {
  const totalLimitSeconds = groups.reduce(
    (sum, g) => sum + g.dailyLimitMinutes * 60,
    0
  );
  const totalUsedSeconds = groups.reduce(
    (sum, g) => sum + Math.min(g.dailyLimitMinutes * 60, getGroupUsedSeconds(g.id, apps)),
    0
  );
  const totalRemainingSeconds = Math.max(0, totalLimitSeconds - totalUsedSeconds);
  const percentRemaining =
    totalLimitSeconds > 0
      ? Math.round((totalRemainingSeconds / totalLimitSeconds) * 100)
      : 0;

  return {
    totalLimitSeconds,
    totalUsedSeconds,
    totalRemainingSeconds,
    percentRemaining,
  };
}

export function isScheduleActiveAt(
  schedule: LockSchedule,
  now: Date = new Date()
): boolean {
  if (!schedule.enabled) return false;

  const day = now.getDay();
  const currentMinutes = now.getHours() * 60 + now.getMinutes();
  const startMinutes = schedule.startHour * 60 + schedule.startMinute;
  const endMinutes = schedule.endHour * 60 + schedule.endMinute;

  if (startMinutes <= endMinutes) {
    return (
      schedule.daysOfWeek.includes(day) &&
      currentMinutes >= startMinutes &&
      currentMinutes < endMinutes
    );
  }

  // Overnight schedule (e.g., 22:30 -> 06:30)
  const prevDay = (day + 6) % 7;
  const inEveningPart =
    schedule.daysOfWeek.includes(day) && currentMinutes >= startMinutes;
  const inMorningPart =
    schedule.daysOfWeek.includes(prevDay) && currentMinutes < endMinutes;

  return inEveningPart || inMorningPart;
}

export function evaluateAppLockReason(
  app: MonitoredApp,
  groups: BudgetGroup[],
  apps: MonitoredApp[],
  schedules: LockSchedule[],
  quickFocusEndsAt: number | null,
  emergencyUnlockEndsAt: number | null,
  nowMs: number = Date.now()
): LockReason {
  if (!app.isSelected) {
    return { type: 'unlocked' };
  }

  if (emergencyUnlockEndsAt && nowMs < emergencyUnlockEndsAt) {
    return { type: 'unlocked' };
  }

  if (quickFocusEndsAt && nowMs < quickFocusEndsAt) {
    const remainingMinutes = Math.max(
      1,
      Math.ceil((quickFocusEndsAt - nowMs) / 60000)
    );
    return { type: 'quick_focus', remainingMinutes };
  }

  const nowDate = new Date(nowMs);
  for (const schedule of schedules) {
    if (isScheduleActiveAt(schedule, nowDate)) {
      return { type: 'schedule_active', scheduleName: schedule.name };
    }
  }

  const group = groups.find((g) => g.id === app.groupId);
  if (group) {
    const remainingSeconds = getGroupRemainingSeconds(group, apps);
    if (remainingSeconds <= 0) {
      return { type: 'budget_exhausted', groupName: group.name };
    }
  }

  return { type: 'unlocked' };
}

export function formatMinutesSeconds(totalSeconds: number): string {
  const safe = Math.max(0, Math.floor(totalSeconds));
  const mins = Math.floor(safe / 60);
  const secs = safe % 60;
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
}

export function formatScheduleTime(hour: number, minute: number): string {
  const period = hour >= 12 ? 'PM' : 'AM';
  const hour12 = hour % 12 === 0 ? 12 : hour % 12;
  return `${hour12}:${String(minute).padStart(2, '0')} ${period}`;
}

export function getTimeUntilDailyReset(
  resetHour: number,
  now: Date = new Date()
): string {
  const target = new Date(now);
  target.setHours(resetHour, 0, 0, 0);
  if (target.getTime() <= now.getTime()) {
    target.setDate(target.getDate() + 1);
  }
  const diffMinutes = Math.max(
    1,
    Math.ceil((target.getTime() - now.getTime()) / 60000)
  );
  const hours = Math.floor(diffMinutes / 60);
  const mins = diffMinutes % 60;
  return `${hours}h ${mins}m`;
}
