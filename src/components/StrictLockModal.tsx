import React, { useEffect, useState } from 'react';
import {
  Modal,
  Pressable,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { COLORS, RADIUS, SPACING } from '../constants/theme';
import { LockReason, MonitoredApp, StrictModeConfig } from '../types/minutelock';
import { getTimeUntilDailyReset } from '../services/budgetEngine';

interface StrictLockModalProps {
  visible: boolean;
  app: MonitoredApp | null;
  reason: LockReason | null;
  strictConfig: StrictModeConfig;
  streakDays: number;
  onDismiss: () => void;
  onEmergencyUnlock: () => void;
}

export function StrictLockModal({
  visible,
  app,
  reason,
  strictConfig,
  streakDays,
  onDismiss,
  onEmergencyUnlock,
}: StrictLockModalProps) {
  const [holdSecondsLeft, setHoldSecondsLeft] = useState<number | null>(null);

  useEffect(() => {
    if (!visible) {
      setHoldSecondsLeft(null);
    }
  }, [visible]);

  useEffect(() => {
    if (holdSecondsLeft === null) return;
    if (holdSecondsLeft <= 0) {
      setHoldSecondsLeft(null);
      onEmergencyUnlock();
      return;
    }
    const timer = setTimeout(() => {
      setHoldSecondsLeft((prev) => (prev !== null ? prev - 1 : null));
    }, 1000);
    return () => clearTimeout(timer);
  }, [holdSecondsLeft, onEmergencyUnlock]);

  if (!visible || !app || !reason || reason.type === 'unlocked') {
    return null;
  }

  let headline = 'App Locked by MinuteLock';
  let detail = '';

  if (reason.type === 'budget_exhausted') {
    headline = `${reason.groupName} Budget Finished`;
    detail = `You hit your daily scroll cap for ${app.name}. Budget resets in ${getTimeUntilDailyReset(strictConfig.resetHour)}.`;
  } else if (reason.type === 'schedule_active') {
    headline = `${reason.scheduleName} Active`;
    detail = `${app.name} is strictly locked during this focus window.`;
  } else if (reason.type === 'quick_focus') {
    headline = 'Deep Focus Lock Active';
    detail = `${reason.remainingMinutes}m remaining before ${app.name} unlocks.`;
  }

  const canUseEmergency =
    strictConfig.emergencyUnlockAllowed &&
    !strictConfig.emergencyUsedToday &&
    reason.type === 'budget_exhausted';

  return (
    <Modal visible={visible} animationType="fade" transparent={false}>
      <View style={styles.container}>
        <View style={styles.pill}>
          <Text style={styles.pillText}>MINUTELOCK STRICT SHIELD</Text>
        </View>

        <Text style={styles.appName}>{app.name}</Text>
        <Text style={styles.headline}>{headline}</Text>
        <Text style={styles.detail}>{detail}</Text>

        <View style={styles.streakBox}>
          <Text style={styles.streakLabel}>Current Budget Streak</Text>
          <Text style={styles.streakValue}>{streakDays} Days</Text>
          <Text style={styles.streakHint}>
            Close the app now to protect your focus streak.
          </Text>
        </View>

        <Pressable style={styles.primaryBtn} onPress={onDismiss}>
          <Text style={styles.primaryBtnText}>Close & Return to Life</Text>
        </Pressable>

        {canUseEmergency && (
          <View style={styles.emergencyWrap}>
            {holdSecondsLeft === null ? (
              <Pressable
                style={styles.emergencyBtn}
                onPress={() => setHoldSecondsLeft(strictConfig.emergencyHoldSeconds)}
              >
                <Text style={styles.emergencyText}>
                  Emergency 3-Min Pass (Once/Day)
                </Text>
              </Pressable>
            ) : (
              <View style={styles.countdownBox}>
                <Text style={styles.countdownText}>
                  Pause and breathe... unlocking in {holdSecondsLeft}s
                </Text>
                <Pressable onPress={() => setHoldSecondsLeft(null)}>
                  <Text style={styles.cancelEmergency}>Cancel</Text>
                </Pressable>
              </View>
            )}
          </View>
        )}
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#070A10',
    padding: SPACING.xl,
    justifyContent: 'center',
    alignItems: 'center',
  },
  pill: {
    backgroundColor: 'rgba(239, 68, 68, 0.16)',
    borderColor: COLORS.crimson,
    borderWidth: 1,
    paddingHorizontal: 14,
    paddingVertical: 6,
    borderRadius: RADIUS.pill,
    marginBottom: SPACING.lg,
  },
  pillText: {
    color: COLORS.crimson,
    fontSize: 11,
    fontWeight: '800',
    letterSpacing: 1.2,
  },
  appName: {
    color: COLORS.textSecondary,
    fontSize: 16,
    fontWeight: '600',
    marginBottom: 6,
  },
  headline: {
    color: COLORS.textPrimary,
    fontSize: 26,
    fontWeight: '800',
    textAlign: 'center',
    marginBottom: SPACING.sm,
  },
  detail: {
    color: COLORS.textSecondary,
    fontSize: 15,
    lineHeight: 22,
    textAlign: 'center',
    marginBottom: SPACING.xl,
  },
  streakBox: {
    width: '100%',
    backgroundColor: COLORS.surface,
    borderRadius: RADIUS.md,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.lg,
    alignItems: 'center',
    marginBottom: SPACING.xl,
  },
  streakLabel: {
    color: COLORS.textSecondary,
    fontSize: 12,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  streakValue: {
    color: COLORS.emerald,
    fontSize: 28,
    fontWeight: '800',
    marginVertical: 4,
  },
  streakHint: {
    color: COLORS.textMuted,
    fontSize: 13,
    textAlign: 'center',
  },
  primaryBtn: {
    width: '100%',
    backgroundColor: COLORS.primary,
    paddingVertical: 16,
    borderRadius: RADIUS.md,
    alignItems: 'center',
  },
  primaryBtnText: {
    color: '#04121C',
    fontSize: 16,
    fontWeight: '800',
  },
  emergencyWrap: {
    marginTop: SPACING.lg,
    alignItems: 'center',
  },
  emergencyBtn: {
    paddingVertical: 10,
    paddingHorizontal: 16,
  },
  emergencyText: {
    color: COLORS.textMuted,
    fontSize: 13,
    textDecorationLine: 'underline',
  },
  countdownBox: {
    alignItems: 'center',
    gap: 8,
  },
  countdownText: {
    color: COLORS.amber,
    fontSize: 14,
    fontWeight: '700',
  },
  cancelEmergency: {
    color: COLORS.textSecondary,
    fontSize: 13,
    fontWeight: '600',
  },
});
