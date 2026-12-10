import React from 'react';
import {
  Pressable,
  ScrollView,
  StyleSheet,
  Switch,
  Text,
  View,
} from 'react-native';
import { COLORS, RADIUS, SPACING } from '../constants/theme';
import { useMinuteLock } from '../context/MinuteLockContext';
import { formatMinutesSeconds } from '../services/budgetEngine';

export function BudgetsScreen() {
  const {
    apps,
    groups,
    isEditingLocked,
    toggleAppSelection,
    updateGroupBudget,
    getGroupRemaining,
  } = useMinuteLock();

  return (
    <ScrollView
      style={styles.container}
      contentContainerStyle={styles.content}
      showsVerticalScrollIndicator={false}
    >
      <Text style={styles.title}>Scroll Budgets</Text>
      <Text style={styles.subtitle}>
        Group distracting apps under shared daily minute caps.
      </Text>

      {isEditingLocked && (
        <View style={styles.lockBanner}>
          <Text style={styles.lockBannerTitle}>Anti-Bypass Protection Active</Text>
          <Text style={styles.lockBannerText}>
            Budget editing is locked while a quota is exhausted or Focus Lock is running.
          </Text>
        </View>
      )}

      {groups.map((group) => {
        const remaining = getGroupRemaining(group.id);
        return (
          <View key={group.id} style={styles.card}>
            <View style={styles.groupHeader}>
              <View>
                <Text style={styles.groupName}>{group.name}</Text>
                <Text style={styles.groupMeta}>
                  {formatMinutesSeconds(remaining)} remaining today • {group.perSessionCapMinutes}m/session cap
                </Text>
              </View>
              <Text style={[styles.limitBadge, { color: group.accentColor }]}>
                {group.dailyLimitMinutes}m
              </Text>
            </View>

            <View style={styles.stepperRow}>
              <Pressable
                style={[styles.stepBtn, isEditingLocked && styles.disabledBtn]}
                onPress={() =>
                  updateGroupBudget(group.id, group.dailyLimitMinutes - 5)
                }
                disabled={isEditingLocked}
              >
                <Text style={styles.stepBtnText}>-5 min</Text>
              </Pressable>
              <Pressable
                style={[styles.stepBtn, isEditingLocked && styles.disabledBtn]}
                onPress={() =>
                  updateGroupBudget(group.id, group.dailyLimitMinutes + 5)
                }
                disabled={isEditingLocked}
              >
                <Text style={styles.stepBtnText}>+5 min</Text>
              </Pressable>
            </View>
          </View>
        );
      })}

      <View style={styles.card}>
        <Text style={styles.sectionTitle}>Monitored Apps</Text>
        {apps.map((app) => {
          const group = groups.find((g) => g.id === app.groupId);
          return (
            <View key={app.id} style={styles.appRow}>
              <View>
                <Text style={styles.appName}>{app.name}</Text>
                <Text style={styles.appGroup}>
                  {group?.name ?? 'Default'} • {app.packageNameAndroid}
                </Text>
              </View>
              <Switch
                value={app.isSelected}
                onValueChange={() => toggleAppSelection(app.id)}
                disabled={isEditingLocked}
                trackColor={{ false: COLORS.border, true: COLORS.primary }}
              />
            </View>
          );
        })}
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  content: { padding: SPACING.md, gap: SPACING.md, paddingBottom: 36 },
  title: { color: COLORS.textPrimary, fontSize: 24, fontWeight: '800' },
  subtitle: { color: COLORS.textSecondary, fontSize: 13 },
  lockBanner: {
    backgroundColor: 'rgba(239, 68, 68, 0.14)',
    borderColor: COLORS.crimson,
    borderWidth: 1,
    borderRadius: RADIUS.md,
    padding: SPACING.md,
  },
  lockBannerTitle: { color: COLORS.crimson, fontWeight: '800', fontSize: 14 },
  lockBannerText: { color: COLORS.textSecondary, fontSize: 12, marginTop: 4 },
  card: {
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.lg,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.md,
    gap: SPACING.sm,
  },
  groupHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  groupName: { color: COLORS.textPrimary, fontSize: 16, fontWeight: '700' },
  groupMeta: { color: COLORS.textSecondary, fontSize: 12, marginTop: 2 },
  limitBadge: { fontSize: 22, fontWeight: '800' },
  stepperRow: { flexDirection: 'row', gap: SPACING.sm, marginTop: 4 },
  stepBtn: {
    flex: 1,
    backgroundColor: COLORS.surfaceElevated,
    borderWidth: 1,
    borderColor: COLORS.border,
    borderRadius: RADIUS.sm,
    paddingVertical: 10,
    alignItems: 'center',
  },
  disabledBtn: { opacity: 0.45 },
  stepBtnText: { color: COLORS.textPrimary, fontWeight: '700', fontSize: 13 },
  sectionTitle: { color: COLORS.textPrimary, fontSize: 16, fontWeight: '700' },
  appRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingTop: SPACING.sm,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  appName: { color: COLORS.textPrimary, fontSize: 15, fontWeight: '600' },
  appGroup: { color: COLORS.textMuted, fontSize: 11, marginTop: 2 },
});
