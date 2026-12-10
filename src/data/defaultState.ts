import {
  BudgetGroup,
  DailyInsight,
  LockSchedule,
  MonitoredApp,
  StrictModeConfig,
} from '../types/minutelock';
import { COLORS } from '../constants/theme';

export const DEFAULT_GROUPS: BudgetGroup[] = [
  {
    id: 'social-scroll',
    name: 'Social Scroll',
    dailyLimitMinutes: 30,
    perSessionCapMinutes: 10,
    accentColor: COLORS.primary,
  },
  {
    id: 'video-binge',
    name: 'Video Binge',
    dailyLimitMinutes: 25,
    perSessionCapMinutes: 15,
    accentColor: COLORS.violet,
  },
];

export const DEFAULT_APPS: MonitoredApp[] = [
  {
    id: 'instagram',
    name: 'Instagram',
    packageNameAndroid: 'com.instagram.android',
    bundleIdIos: 'com.burbn.instagram',
    category: 'social',
    groupId: 'social-scroll',
    usedMinutesToday: 18,
    usedSecondsRemainder: 0,
    opensToday: 9,
    isSelected: true,
  },
  {
    id: 'x-twitter',
    name: 'X (Twitter)',
    packageNameAndroid: 'com.twitter.android',
    bundleIdIos: 'com.atebits.Tweetie2',
    category: 'social',
    groupId: 'social-scroll',
    usedMinutesToday: 6,
    usedSecondsRemainder: 0,
    opensToday: 4,
    isSelected: true,
  },
  {
    id: 'reddit',
    name: 'Reddit',
    packageNameAndroid: 'com.reddit.frontpage',
    bundleIdIos: 'com.reddit.Reddit',
    category: 'social',
    groupId: 'social-scroll',
    usedMinutesToday: 0,
    usedSecondsRemainder: 0,
    opensToday: 0,
    isSelected: false,
  },
  {
    id: 'youtube',
    name: 'YouTube',
    packageNameAndroid: 'com.google.android.youtube',
    bundleIdIos: 'com.google.ios.youtube',
    category: 'video',
    groupId: 'video-binge',
    usedMinutesToday: 14,
    usedSecondsRemainder: 0,
    opensToday: 5,
    isSelected: true,
  },
  {
    id: 'netflix',
    name: 'Netflix',
    packageNameAndroid: 'com.netflix.mediaclient',
    bundleIdIos: 'com.netflix.Netflix',
    category: 'video',
    groupId: 'video-binge',
    usedMinutesToday: 0,
    usedSecondsRemainder: 0,
    opensToday: 0,
    isSelected: false,
  },
];

export const DEFAULT_SCHEDULES: LockSchedule[] = [
  {
    id: 'bedtime-detox',
    name: 'Bedtime Lock',
    startHour: 22,
    startMinute: 30,
    endHour: 6,
    endMinute: 30,
    daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
    enabled: true,
  },
  {
    id: 'deep-work',
    name: 'Study / Deep Work',
    startHour: 9,
    startMinute: 30,
    endHour: 12,
    endMinute: 30,
    daysOfWeek: [1, 2, 3, 4, 5],
    enabled: false,
  },
];

export const DEFAULT_STRICT_CONFIG: StrictModeConfig = {
  enabled: true,
  preventEditWhenLocked: true,
  emergencyUnlockAllowed: true,
  emergencyHoldSeconds: 15,
  emergencyUsedToday: false,
  resetHour: 5,
};

export const SAMPLE_WEEKLY_INSIGHTS: DailyInsight[] = [
  { dayLabel: 'Mon', usedMinutes: 48, budgetMinutes: 55, withinBudget: true },
  { dayLabel: 'Tue', usedMinutes: 52, budgetMinutes: 55, withinBudget: true },
  { dayLabel: 'Wed', usedMinutes: 64, budgetMinutes: 55, withinBudget: false },
  { dayLabel: 'Thu', usedMinutes: 41, budgetMinutes: 55, withinBudget: true },
  { dayLabel: 'Fri', usedMinutes: 39, budgetMinutes: 55, withinBudget: true },
  { dayLabel: 'Sat', usedMinutes: 51, budgetMinutes: 55, withinBudget: true },
  { dayLabel: 'Sun', usedMinutes: 38, budgetMinutes: 55, withinBudget: true },
];
