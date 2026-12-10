import test from 'node:test';
import assert from 'node:assert/strict';
import {
  evaluateAppLockReason,
  formatMinutesSeconds,
  formatScheduleTime,
  getGroupRemainingSeconds,
  getTimeUntilDailyReset,
  getTotalBudgetSummary,
  isScheduleActiveAt,
} from '../budgetEngine.ts';
import type { BudgetGroup, LockSchedule, MonitoredApp } from '../../types/minutelock.ts';

const sampleGroups: BudgetGroup[] = [
  {
    id: 'social',
    name: 'Social Scroll',
    dailyLimitMinutes: 30,
    perSessionCapMinutes: 10,
    accentColor: '#38BDF8',
  },
];

const sampleApps: MonitoredApp[] = [
  {
    id: 'ig',
    name: 'Instagram',
    packageNameAndroid: 'com.instagram.android',
    bundleIdIos: 'com.burbn.instagram',
    category: 'social',
    groupId: 'social',
    usedMinutesToday: 20,
    usedSecondsRemainder: 30,
    opensToday: 3,
    isSelected: true,
  },
  {
    id: 'x',
    name: 'X',
    packageNameAndroid: 'com.twitter.android',
    bundleIdIos: 'com.atebits.Tweetie2',
    category: 'social',
    groupId: 'social',
    usedMinutesToday: 9,
    usedSecondsRemainder: 30,
    opensToday: 2,
    isSelected: true,
  },
];

test('getGroupRemainingSeconds reaches 0 when combined group usage meets cap', () => {
  const remaining = getGroupRemainingSeconds(sampleGroups[0], sampleApps);
  assert.equal(remaining, 0);
});

test('getTotalBudgetSummary computes remaining seconds and percentage', () => {
  const partialApps: MonitoredApp[] = [
    { ...sampleApps[0], usedMinutesToday: 15, usedSecondsRemainder: 0 },
  ];
  const summary = getTotalBudgetSummary(sampleGroups, partialApps);
  assert.equal(summary.totalLimitSeconds, 1800);
  assert.equal(summary.totalUsedSeconds, 900);
  assert.equal(summary.totalRemainingSeconds, 900);
  assert.equal(summary.percentRemaining, 50);
});

test('isScheduleActiveAt handles overnight bedtime lock across midnight', () => {
  const bedtime: LockSchedule = {
    id: 'bedtime',
    name: 'Bedtime Lock',
    startHour: 22,
    startMinute: 30,
    endHour: 6,
    endMinute: 30,
    daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
    enabled: true,
  };

  assert.equal(isScheduleActiveAt(bedtime, new Date(2026, 11, 10, 23, 15)), true);
  assert.equal(isScheduleActiveAt(bedtime, new Date(2026, 11, 11, 5, 45)), true);
  assert.equal(isScheduleActiveAt(bedtime, new Date(2026, 11, 10, 14, 0)), false);
});

test('evaluateAppLockReason prioritizes emergency pass over budget exhaustion', () => {
  const now = new Date(2026, 11, 10, 12, 0).getTime();
  const locked = evaluateAppLockReason(
    sampleApps[0],
    sampleGroups,
    sampleApps,
    [],
    null,
    null,
    now
  );
  assert.deepEqual(locked, {
    type: 'budget_exhausted',
    groupName: 'Social Scroll',
  });

  const unlockedWithEmergency = evaluateAppLockReason(
    sampleApps[0],
    sampleGroups,
    sampleApps,
    [],
    null,
    now + 60_000,
    now
  );
  assert.deepEqual(unlockedWithEmergency, { type: 'unlocked' });
});

test('formatting helpers format mm:ss, 12h schedule time, and reset countdown', () => {
  assert.equal(formatMinutesSeconds(125), '02:05');
  assert.equal(formatScheduleTime(22, 30), '10:30 PM');
  assert.equal(
    getTimeUntilDailyReset(5, new Date(2026, 11, 10, 3, 30)),
    '1h 30m'
  );
});
