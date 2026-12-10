import React from 'react';
import {
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { BudgetRing } from '../components/BudgetRing';
import { COLORS, RADIUS, SPACING } from '../constants/theme';
import { useMinuteLock } from '../context/MinuteLockContext';
import {
  formatMinutesSeconds,
  getAppTotalUsedSeconds,
} from '../services/budgetEngine';

export function DashboardScreen() {
  const {
    apps,
    groups,
    strictConfig,
    budgetSummary,
    quickFocusEndsAt,
    activeSimulatedAppId,
    streakDays,
    startQuickFocus,
    stopQuickFocus,
    startSimulatedSession,
    stopSimulatedSession,
    getAppLockReason,
    getGroupRemaining,
    resetDemoDay,
  } = useMinuteLock();

  const selectedApps = apps.filter((a) => a.isSelected);
  const isQuickFocusActive = Boolean(quickFocusEndsAt && Date.now() < quickFocusEndsAt);

  return (
    <ScrollView
      style={styles.container}
      contentContainerStyle={styles.content}
      showsVerticalScrollIndicator={false}
    >
      <View style={styles.headerRow}>
        <View>
          <Text style={styles.brand}>MinuteLock</Text>
          <Text style={styles.subtitle}>Daily Scroll Budget & Strict Blocker</Text>
        </View>
        <View style={styles.streakChip}>
          <Text style={styles.streakChipText}>{streakDays}d Streak</Text>
        </View>
      </View>

      <BudgetRing
        remainingSeconds={budgetSummary.totalRemainingSeconds}
        totalSeconds={budgetSummary.totalLimitSeconds}
        percentRemaining={budgetSummary.percentRemaining}
        strictEnabled={strictConfig.enabled}
      />

      <View style={styles.sectionCard}>
        <View style={styles.sectionHeader}>
          <Text style={styles.sectionTitle}>Quick Deep Focus</Text>
          {isQuickFocusActive && !strictConfig.enabled && (
            <Pressable onPress={stopQuickFocus}>
              <Text style={styles.linkAction}>End</Text>
            </Pressable>
          )}
        </View>
        <Text style={styles.sectionDesc}>
          {isQuickFocusActive
            ? 'All monitored apps are locked right now.'
            : 'Lock all distracting apps immediately for a focused sprint.'}
        </Text>
        <View style={styles.focusRow}>
          {[25, 45, 90].map((mins) => (
            <Pressable
              key={mins}
              style={styles.focusPill}
              onPress={() => startQuickFocus(mins)}
            >
              <Text style={styles.focusPillText}>{mins}m Lock</Text>
            </Pressable>
          ))}
        </View>
      </View>

      <View style={styles.sectionCard}>
        <View style={styles.sectionHeader}>
          <Text style={styles.sectionTitle}>Monitored Apps (Interactive Sim)</Text>
          <Pressable onPress={resetDemoDay}>
            <Text style={styles.linkAction}>Reset Day</Text>
          </Pressable>
        </View>
        <Text style={styles.sectionDesc}>
          Tap "Open App" to simulate live scrolling (15s/tick) and watch Strict Lock trigger automatically when the budget hits 00:00.
        </Text>

        {selectedApps.map((app) => {
          const group = groups.find((g) => g.id === app.groupId);
          const groupRemaining = group ? getGroupRemaining(group.id) : 0;
          const reason = getAppLockReason(app.id);
          const isLocked = reason.type !== 'unlocked';
          const isSimulating = activeSimulatedAppId === app.id;
          const usedSeconds = getAppTotalUsedSeconds(app);

          return (
            <View key={app.id} style={styles.appRow}>
              <View style={styles.appInfo}>
                <View style={styles.appNameRow}>
                  <Text style={styles.appName}>{app.name}</Text>
                  <View
                    style={[
                      styles.statusDot,
                      {
                        backgroundColor: isLocked
                          ? COLORS.crimson
                          : isSimulating
                            ? COLORS.amber
                            : COLORS.emerald,
                      },
                    ]}
                  />
                </View>
                <Text style={styles.appMeta}>
                  {group?.name ?? 'General'} • Used {formatMinutesSeconds(usedSeconds)} • Group left{' '}
                  {formatMinutesSeconds(groupRemaining)}
                </Text>
              </View>

              <Pressable
                style={[
                  styles.simBtn,
                  isLocked
                    ? styles.simBtnLocked
                    : isSimulating
                      ? styles.simBtnActive
                      : styles.simBtnDefault,
                ]}
                onPress={() =>
                  isSimulating
                    ? stopSimulatedSession()
                    : startSimulatedSession(app.id)
                }
              >
                <Text style={styles.simBtnText}>
                  {isLocked ? 'Locked' : isSimulating ? 'Stop' : 'Open App'}
                </Text>
              </Pressable>
            </View>
          );
        })}
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: COLORS.bg,
  },
  content: {
    padding: SPACING.md,
    gap: SPACING.md,
    paddingBottom: 36,
  },
  headerRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  brand: {
    color: COLORS.textPrimary,
    fontSize: 26,
    fontWeight: '800',
  },
  subtitle: {
    color: COLORS.textSecondary,
    fontSize: 13,
    marginTop: 2,
  },
  streakChip: {
    backgroundColor: 'rgba(16, 185, 129, 0.14)',
    borderColor: COLORS.emerald,
    borderWidth: 1,
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: RADIUS.pill,
  },
  streakChipText: {
    color: COLORS.emerald,
    fontSize: 12,
    fontWeight: '800',
  },
  sectionCard: {
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.lg,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.md,
    gap: SPACING.sm,
  },
  sectionHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  sectionTitle: {
    color: COLORS.textPrimary,
    fontSize: 16,
    fontWeight: '700',
  },
  sectionDesc: {
    color: COLORS.textSecondary,
    fontSize: 13,
    lineHeight: 18,
  },
  linkAction: {
    color: COLORS.primary,
    fontSize: 13,
    fontWeight: '700',
  },
  focusRow: {
    flexDirection: 'row',
    gap: SPACING.sm,
    marginTop: 4,
  },
  focusPill: {
    flex: 1,
    backgroundColor: COLORS.surfaceElevated,
    borderWidth: 1,
    borderColor: COLORS.border,
    paddingVertical: 12,
    borderRadius: RADIUS.sm,
    alignItems: 'center',
  },
  focusPillText: {
    color: COLORS.textPrimary,
    fontSize: 13,
    fontWeight: '700',
  },
  appRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingTop: SPACING.sm,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  appInfo: {
    flex: 1,
    paddingRight: SPACING.sm,
  },
  appNameRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  appName: {
    color: COLORS.textPrimary,
    fontSize: 15,
    fontWeight: '700',
  },
  statusDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
  },
  appMeta: {
    color: COLORS.textSecondary,
    fontSize: 12,
    marginTop: 3,
  },
  simBtn: {
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: RADIUS.sm,
    minWidth: 88,
    alignItems: 'center',
  },
  simBtnDefault: {
    backgroundColor: COLORS.primary,
  },
  simBtnActive: {
    backgroundColor: COLORS.amber,
  },
  simBtnLocked: {
    backgroundColor: 'rgba(239, 68, 68, 0.2)',
    borderWidth: 1,
    borderColor: COLORS.crimson,
  },
  simBtnText: {
    color: COLORS.white,
    fontSize: 12,
    fontWeight: '800',
  },
});
