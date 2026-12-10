import React from 'react';
import { ScrollView, StyleSheet, Switch, Text, View } from 'react-native';
import { COLORS, RADIUS, SPACING } from '../constants/theme';
import { useMinuteLock } from '../context/MinuteLockContext';
import { formatScheduleTime, isScheduleActiveAt } from '../services/budgetEngine';

export function SchedulesScreen() {
  const {
    schedules,
    strictConfig,
    isEditingLocked,
    toggleSchedule,
    toggleStrictSetting,
  } = useMinuteLock();

  return (
    <ScrollView
      style={styles.container}
      contentContainerStyle={styles.content}
      showsVerticalScrollIndicator={false}
    >
      <Text style={styles.title}>Schedules & Strict Rules</Text>
      <Text style={styles.subtitle}>
        Automate Bedtime Lock, Deep Work windows, and Anti-Bypass guards.
      </Text>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Scheduled Lock Windows</Text>
        {schedules.map((schedule) => {
          const activeNow = isScheduleActiveAt(schedule);
          return (
            <View key={schedule.id} style={styles.row}>
              <View style={styles.rowText}>
                <View style={styles.nameRow}>
                  <Text style={styles.itemTitle}>{schedule.name}</Text>
                  {activeNow && (
                    <Text style={styles.activeBadge}>ACTIVE NOW</Text>
                  )}
                </View>
                <Text style={styles.itemMeta}>
                  {formatScheduleTime(schedule.startHour, schedule.startMinute)} –{' '}
                  {formatScheduleTime(schedule.endHour, schedule.endMinute)}
                </Text>
              </View>
              <Switch
                value={schedule.enabled}
                onValueChange={() => toggleSchedule(schedule.id)}
                disabled={isEditingLocked}
                trackColor={{ false: COLORS.border, true: COLORS.primary }}
              />
            </View>
          );
        })}
      </View>

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Strict Anti-Bypass Protection</Text>

        <View style={styles.row}>
          <View style={styles.rowText}>
            <Text style={styles.itemTitle}>Strict Mode Enforcement</Text>
            <Text style={styles.itemMeta}>
              Hard-lock apps immediately when budget reaches 00:00.
            </Text>
          </View>
          <Switch
            value={strictConfig.enabled}
            onValueChange={() => toggleStrictSetting('enabled')}
            disabled={isEditingLocked}
            trackColor={{ false: COLORS.border, true: COLORS.emerald }}
          />
        </View>

        <View style={styles.row}>
          <View style={styles.rowText}>
            <Text style={styles.itemTitle}>Lock Budget Editing</Text>
            <Text style={styles.itemMeta}>
              Block raising limits or unchecking apps once budget runs out.
            </Text>
          </View>
          <Switch
            value={strictConfig.preventEditWhenLocked}
            onValueChange={() => toggleStrictSetting('preventEditWhenLocked')}
            disabled={isEditingLocked}
            trackColor={{ false: COLORS.border, true: COLORS.emerald }}
          />
        </View>

        <View style={styles.row}>
          <View style={styles.rowText}>
            <Text style={styles.itemTitle}>Allow 1 Emergency Pass / Day</Text>
            <Text style={styles.itemMeta}>
              Grants 3 minutes after a {strictConfig.emergencyHoldSeconds}s pause.
            </Text>
          </View>
          <Switch
            value={strictConfig.emergencyUnlockAllowed}
            onValueChange={() => toggleStrictSetting('emergencyUnlockAllowed')}
            trackColor={{ false: COLORS.border, true: COLORS.amber }}
          />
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
  card: {
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.lg,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.md,
    gap: SPACING.sm,
  },
  sectionTitle: { color: COLORS.textPrimary, fontSize: 16, fontWeight: '700' },
  row: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingTop: SPACING.sm,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  rowText: { flex: 1, paddingRight: SPACING.sm },
  nameRow: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  itemTitle: { color: COLORS.textPrimary, fontSize: 15, fontWeight: '600' },
  itemMeta: { color: COLORS.textSecondary, fontSize: 12, marginTop: 2 },
  activeBadge: {
    color: COLORS.crimson,
    fontSize: 10,
    fontWeight: '800',
    backgroundColor: 'rgba(239, 68, 68, 0.15)',
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 6,
  },
});
