export type AppCategory = 'social' | 'video' | 'gaming' | 'news';

export interface MonitoredApp {
  id: string;
  name: string;
  packageNameAndroid: string;
  bundleIdIos: string;
  category: AppCategory;
  groupId: string;
  usedMinutesToday: number;
  usedSecondsRemainder: number;
  opensToday: number;
  isSelected: boolean;
}

export interface BudgetGroup {
  id: string;
  name: string;
  dailyLimitMinutes: number;
  perSessionCapMinutes: number;
  accentColor: string;
}

export interface LockSchedule {
  id: string;
  name: string;
  startHour: number;
  startMinute: number;
  endHour: number;
  endMinute: number;
  daysOfWeek: number[]; // 0 = Sun .. 6 = Sat
  enabled: boolean;
}

export interface StrictModeConfig {
  enabled: boolean;
  preventEditWhenLocked: boolean;
  emergencyUnlockAllowed: boolean;
  emergencyHoldSeconds: number;
  emergencyUsedToday: boolean;
  resetHour: number; // e.g., 5 = 5:00 AM daily reset
}

export interface DailyInsight {
  dayLabel: string;
  usedMinutes: number;
  budgetMinutes: number;
  withinBudget: boolean;
}

export interface BlockerPermissionStatus {
  platform: 'android' | 'ios' | 'web';
  usageAccessGranted: boolean;
  overlayGranted: boolean;
  accessibilityEnabled: boolean;
  screenTimeAuthorized: boolean;
  isNativeBridgeAvailable: boolean;
}

export type LockReason =
  | { type: 'unlocked' }
  | { type: 'budget_exhausted'; groupName: string }
  | { type: 'schedule_active'; scheduleName: string }
  | { type: 'quick_focus'; remainingMinutes: number };
