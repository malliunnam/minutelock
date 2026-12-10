import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import {
  DEFAULT_APPS,
  DEFAULT_GROUPS,
  DEFAULT_SCHEDULES,
  DEFAULT_STRICT_CONFIG,
  SAMPLE_WEEKLY_INSIGHTS,
} from '../data/defaultState';
import {
  BlockerPermissionStatus,
  BudgetGroup,
  DailyInsight,
  LockReason,
  LockSchedule,
  MonitoredApp,
  StrictModeConfig,
} from '../types/minutelock';
import {
  evaluateAppLockReason,
  getGroupRemainingSeconds,
  getTotalBudgetSummary,
} from '../services/budgetEngine';
import { nativeBlockerBridge } from '../services/nativeBlockerBridge';

interface MinuteLockContextValue {
  apps: MonitoredApp[];
  groups: BudgetGroup[];
  schedules: LockSchedule[];
  strictConfig: StrictModeConfig;
  weeklyInsights: DailyInsight[];
  permissions: BlockerPermissionStatus;
  quickFocusEndsAt: number | null;
  emergencyUnlockEndsAt: number | null;
  activeSimulatedAppId: string | null;
  lockedOverlayApp: MonitoredApp | null;
  lockedOverlayReason: LockReason | null;
  budgetSummary: ReturnType<typeof getTotalBudgetSummary>;
  isEditingLocked: boolean;
  streakDays: number;
  toggleAppSelection: (appId: string) => void;
  updateGroupBudget: (groupId: string, dailyLimitMinutes: number) => void;
  toggleSchedule: (scheduleId: string) => void;
  toggleStrictSetting: (
    key: 'enabled' | 'preventEditWhenLocked' | 'emergencyUnlockAllowed'
  ) => void;
  startQuickFocus: (minutes: number) => void;
  stopQuickFocus: () => void;
  startSimulatedSession: (appId: string) => void;
  stopSimulatedSession: () => void;
  consumeAppMinutes: (appId: string, minutes: number) => void;
  activateEmergencyUnlock: () => void;
  dismissLockedOverlay: () => void;
  resetDemoDay: () => void;
  getAppLockReason: (appId: string) => LockReason;
  getGroupRemaining: (groupId: string) => number;
}

const MinuteLockContext = createContext<MinuteLockContextValue | null>(null);

export function MinuteLockProvider({ children }: { children: React.ReactNode }) {
  const [apps, setApps] = useState<MonitoredApp[]>(DEFAULT_APPS);
  const [groups, setGroups] = useState<BudgetGroup[]>(DEFAULT_GROUPS);
  const [schedules, setSchedules] = useState<LockSchedule[]>(DEFAULT_SCHEDULES);
  const [strictConfig, setStrictConfig] = useState<StrictModeConfig>(
    DEFAULT_STRICT_CONFIG
  );
  const [weeklyInsights] = useState<DailyInsight[]>(SAMPLE_WEEKLY_INSIGHTS);
  const [permissions, setPermissions] = useState<BlockerPermissionStatus>({
    platform: 'android',
    usageAccessGranted: false,
    overlayGranted: false,
    accessibilityEnabled: false,
    screenTimeAuthorized: false,
    isNativeBridgeAvailable: false,
  });

  const [quickFocusEndsAt, setQuickFocusEndsAt] = useState<number | null>(null);
  const [emergencyUnlockEndsAt, setEmergencyUnlockEndsAt] = useState<number | null>(
    null
  );
  const [activeSimulatedAppId, setActiveSimulatedAppId] = useState<string | null>(
    null
  );
  const [lockedOverlayAppId, setLockedOverlayAppId] = useState<string | null>(
    null
  );
  const [nowMs, setNowMs] = useState<number>(Date.now());

  useEffect(() => {
    nativeBlockerBridge.getPermissionStatus().then(setPermissions);
  }, []);

  useEffect(() => {
    nativeBlockerBridge.syncBlockingRules({
      apps,
      groups,
      schedules,
      strictEnabled: strictConfig.enabled,
    });
  }, [apps, groups, schedules, strictConfig.enabled]);

  // Live ticker for simulated foreground usage + active timers
  useEffect(() => {
    const interval = setInterval(() => {
      const current = Date.now();
      setNowMs(current);

      if (quickFocusEndsAt && current >= quickFocusEndsAt) {
        setQuickFocusEndsAt(null);
      }
      if (emergencyUnlockEndsAt && current >= emergencyUnlockEndsAt) {
        setEmergencyUnlockEndsAt(null);
      }

      if (activeSimulatedAppId) {
        setApps((prev) =>
          prev.map((app) => {
            if (app.id !== activeSimulatedAppId) return app;
            const nextSecs = app.usedSecondsRemainder + 15; // Accelerated 15s/tick for easy testing
            const addedMins = Math.floor(nextSecs / 60);
            return {
              ...app,
              usedMinutesToday: app.usedMinutesToday + addedMins,
              usedSecondsRemainder: nextSecs % 60,
            };
          })
        );
      }
    }, 1000);

    return () => clearInterval(interval);
  }, [activeSimulatedAppId, quickFocusEndsAt, emergencyUnlockEndsAt]);

  // Trigger strict lock overlay automatically when simulated app hits lock condition
  useEffect(() => {
    if (!activeSimulatedAppId) return;
    const app = apps.find((a) => a.id === activeSimulatedAppId);
    if (!app) return;

    const reason = evaluateAppLockReason(
      app,
      groups,
      apps,
      schedules,
      quickFocusEndsAt,
      emergencyUnlockEndsAt,
      nowMs
    );

    if (reason.type !== 'unlocked') {
      setActiveSimulatedAppId(null);
      setLockedOverlayAppId(app.id);
    }
  }, [
    activeSimulatedAppId,
    apps,
    groups,
    schedules,
    quickFocusEndsAt,
    emergencyUnlockEndsAt,
    nowMs,
  ]);

  const budgetSummary = useMemo(
    () => getTotalBudgetSummary(groups, apps),
    [groups, apps]
  );

  const anyBudgetExhausted = useMemo(
    () => groups.some((g) => getGroupRemainingSeconds(g, apps) <= 0),
    [groups, apps]
  );

  const isEditingLocked =
    strictConfig.enabled &&
    strictConfig.preventEditWhenLocked &&
    (anyBudgetExhausted || Boolean(quickFocusEndsAt && nowMs < quickFocusEndsAt));

  const getAppLockReason = (appId: string): LockReason => {
    const app = apps.find((a) => a.id === appId);
    if (!app) return { type: 'unlocked' };
    return evaluateAppLockReason(
      app,
      groups,
      apps,
      schedules,
      quickFocusEndsAt,
      emergencyUnlockEndsAt,
      nowMs
    );
  };

  const getGroupRemaining = (groupId: string): number => {
    const group = groups.find((g) => g.id === groupId);
    if (!group) return 0;
    return getGroupRemainingSeconds(group, apps);
  };

  const toggleAppSelection = (appId: string) => {
    if (isEditingLocked) return;
    setApps((prev) =>
      prev.map((a) => (a.id === appId ? { ...a, isSelected: !a.isSelected } : a))
    );
  };

  const updateGroupBudget = (groupId: string, dailyLimitMinutes: number) => {
    if (isEditingLocked) return;
    const clamped = Math.max(5, Math.min(240, dailyLimitMinutes));
    setGroups((prev) =>
      prev.map((g) =>
        g.id === groupId ? { ...g, dailyLimitMinutes: clamped } : g
      )
    );
  };

  const toggleSchedule = (scheduleId: string) => {
    if (isEditingLocked) return;
    setSchedules((prev) =>
      prev.map((s) =>
        s.id === scheduleId ? { ...s, enabled: !s.enabled } : s
      )
    );
  };

  const toggleStrictSetting = (
    key: 'enabled' | 'preventEditWhenLocked' | 'emergencyUnlockAllowed'
  ) => {
    if (isEditingLocked && key !== 'emergencyUnlockAllowed') return;
    setStrictConfig((prev) => ({ ...prev, [key]: !prev[key] }));
  };

  const startQuickFocus = (minutes: number) => {
    setActiveSimulatedAppId(null);
    setQuickFocusEndsAt(Date.now() + minutes * 60 * 1000);
  };

  const stopQuickFocus = () => {
    if (strictConfig.enabled) return;
    setQuickFocusEndsAt(null);
  };

  const startSimulatedSession = (appId: string) => {
    const reason = getAppLockReason(appId);
    if (reason.type !== 'unlocked') {
      setLockedOverlayAppId(appId);
      return;
    }
    setApps((prev) =>
      prev.map((a) =>
        a.id === appId ? { ...a, opensToday: a.opensToday + 1 } : a
      )
    );
    setActiveSimulatedAppId(appId);
  };

  const stopSimulatedSession = () => {
    setActiveSimulatedAppId(null);
  };

  const consumeAppMinutes = (appId: string, minutes: number) => {
    setApps((prev) =>
      prev.map((a) =>
        a.id === appId
          ? { ...a, usedMinutesToday: a.usedMinutesToday + minutes }
          : a
      )
    );
  };

  const activateEmergencyUnlock = () => {
    if (!strictConfig.emergencyUnlockAllowed || strictConfig.emergencyUsedToday) {
      return;
    }
    setStrictConfig((prev) => ({ ...prev, emergencyUsedToday: true }));
    setEmergencyUnlockEndsAt(Date.now() + 3 * 60 * 1000); // 3-minute pass
    setLockedOverlayAppId(null);
  };

  const dismissLockedOverlay = () => {
    setLockedOverlayAppId(null);
  };

  const resetDemoDay = () => {
    setActiveSimulatedAppId(null);
    setLockedOverlayAppId(null);
    setQuickFocusEndsAt(null);
    setEmergencyUnlockEndsAt(null);
    setStrictConfig((prev) => ({ ...prev, emergencyUsedToday: false }));
    setApps((prev) =>
      prev.map((a) => ({
        ...a,
        usedMinutesToday: 0,
        usedSecondsRemainder: 0,
        opensToday: 0,
      }))
    );
  };

  const lockedOverlayApp =
    apps.find((a) => a.id === lockedOverlayAppId) ?? null;
  const lockedOverlayReason = lockedOverlayAppId
    ? getAppLockReason(lockedOverlayAppId)
    : null;

  const streakDays = useMemo(() => {
    let count = 0;
    for (let i = weeklyInsights.length - 1; i >= 0; i--) {
      if (weeklyInsights[i].withinBudget) count++;
      else break;
    }
    return count;
  }, [weeklyInsights]);

  return (
    <MinuteLockContext.Provider
      value={{
        apps,
        groups,
        schedules,
        strictConfig,
        weeklyInsights,
        permissions,
        quickFocusEndsAt,
        emergencyUnlockEndsAt,
        activeSimulatedAppId,
        lockedOverlayApp,
        lockedOverlayReason,
        budgetSummary,
        isEditingLocked,
        streakDays,
        toggleAppSelection,
        updateGroupBudget,
        toggleSchedule,
        toggleStrictSetting,
        startQuickFocus,
        stopQuickFocus,
        startSimulatedSession,
        stopSimulatedSession,
        consumeAppMinutes,
        activateEmergencyUnlock,
        dismissLockedOverlay,
        resetDemoDay,
        getAppLockReason,
        getGroupRemaining,
      }}
    >
      {children}
    </MinuteLockContext.Provider>
  );
}

export function useMinuteLock(): MinuteLockContextValue {
  const ctx = useContext(MinuteLockContext);
  if (!ctx) {
    throw new Error('useMinuteLock must be used inside MinuteLockProvider');
  }
  return ctx;
}
