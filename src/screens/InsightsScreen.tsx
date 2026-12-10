import React from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { COLORS, RADIUS, SPACING } from '../constants/theme';
import { useMinuteLock } from '../context/MinuteLockContext';

export function InsightsScreen() {
  const { weeklyInsights, permissions, streakDays } = useMinuteLock();
  const maxMinutes = Math.max(
    ...weeklyInsights.map((d) => Math.max(d.usedMinutes, d.budgetMinutes)),
    60
  );

  return (
    <ScrollView
      style={styles.container}
      contentContainerStyle={styles.content}
      showsVerticalScrollIndicator={false}
    >
      <Text style={styles.title}>Insights & Native Setup</Text>
      <Text style={styles.subtitle}>
        Weekly scroll discipline and OS-level blocker bridge status.
      </Text>

      <View style={styles.statsRow}>
        <View style={styles.statBox}>
          <Text style={styles.statLabel}>Current Streak</Text>
          <Text style={[styles.statValue, { color: COLORS.emerald }]}>
            {streakDays} Days
          </Text>
        </View>
        <View style={styles.statBox}>
          <Text style={styles.statLabel}>Saved This Week</Text>
          <Text style={[styles.statValue, { color: COLORS.primary }]}>
            4h 15m
          </Text>
        </View>
      </View>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Weekly Usage vs. Budget</Text>
        <View style={styles.chartRow}>
          {weeklyInsights.map((day) => {
            const heightPct = Math.round((day.usedMinutes / maxMinutes) * 100);
            return (
              <View key={day.dayLabel} style={styles.barCol}>
                <Text style={styles.barValue}>{day.usedMinutes}m</Text>
                <View style={styles.barTrack}>
                  <View
                    style={[
                      styles.barFill,
                      {
                        height: `${heightPct}%`,
                        backgroundColor: day.withinBudget
                          ? COLORS.emerald
                          : COLORS.crimson,
                      },
                    ]}
                  />
                </View>
                <Text style={styles.barLabel}>{day.dayLabel}</Text>
              </View>
            );
          })}
        </View>
      </View>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Native Blocker Bridge Status</Text>
        <Text style={styles.hint}>
          {permissions.isNativeBridgeAvailable
            ? 'Native blocker module connected.'
            : 'Running in JS/UI Simulation Mode. Run Expo Prebuild to compile Kotlin (Android) & Swift (iOS) blocker modules.'}
        </Text>

        <View style={styles.permRow}>
          <Text style={styles.permName}>Android UsageStatsManager</Text>
          <Text style={styles.permStatus}>
            {permissions.usageAccessGranted ? 'Granted' : 'Template Ready'}
          </Text>
        </View>
        <View style={styles.permRow}>
          <Text style={styles.permName}>Android Accessibility + Overlay</Text>
          <Text style={styles.permStatus}>
            {permissions.accessibilityEnabled && permissions.overlayGranted
              ? 'Active'
              : 'Template Ready'}
          </Text>
        </View>
        <View style={styles.permRow}>
          <Text style={styles.permName}>iOS FamilyControls / ManagedSettings</Text>
          <Text style={styles.permStatus}>
            {permissions.screenTimeAuthorized ? 'Authorized' : 'Template Ready'}
          </Text>
        </View>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  content: { padding: SPACING.md, gap: SPACING.md, paddingBottom: 36 },
  title: { color: COLORS.textPrimary, fontSize: 24, fontWeight: '800' },
  subtitle: { color: COLORS.textSecondary, fontSize: 13 },
  statsRow: { flexDirection: 'row', gap: SPACING.sm },
  statBox: {
    flex: 1,
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.md,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.md,
  },
  statLabel: { color: COLORS.textSecondary, fontSize: 12 },
  statValue: { fontSize: 22, fontWeight: '800', marginTop: 4 },
  card: {
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.lg,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.md,
    gap: SPACING.sm,
  },
  sectionTitle: { color: COLORS.textPrimary, fontSize: 16, fontWeight: '700' },
  chartRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-end',
    height: 150,
    paddingTop: SPACING.md,
  },
  barCol: { flex: 1, alignItems: 'center', gap: 6 },
  barValue: { color: COLORS.textMuted, fontSize: 10 },
  barTrack: {
    width: 18,
    height: 96,
    backgroundColor: COLORS.bg,
    borderRadius: 6,
    justifyContent: 'flex-end',
    overflow: 'hidden',
  },
  barFill: { width: '100%', borderRadius: 6 },
  barLabel: { color: COLORS.textSecondary, fontSize: 11, fontWeight: '600' },
  hint: { color: COLORS.textSecondary, fontSize: 12, lineHeight: 18 },
  permRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    paddingTop: SPACING.sm,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  permName: { color: COLORS.textPrimary, fontSize: 13, fontWeight: '600' },
  permStatus: { color: COLORS.amber, fontSize: 12, fontWeight: '700' },
});
