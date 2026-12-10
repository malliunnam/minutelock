import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { COLORS, SPACING } from '../constants/theme';
import { formatMinutesSeconds } from '../services/budgetEngine';

interface BudgetRingProps {
  remainingSeconds: number;
  totalSeconds: number;
  percentRemaining: number;
  strictEnabled: boolean;
}

export function BudgetRing({
  remainingSeconds,
  totalSeconds,
  percentRemaining,
  strictEnabled,
}: BudgetRingProps) {
  const isExhausted = remainingSeconds <= 0;
  const isLow = !isExhausted && percentRemaining <= 25;
  const accentColor = isExhausted
    ? COLORS.crimson
    : isLow
      ? COLORS.amber
      : COLORS.emerald;

  return (
    <View style={styles.card}>
      <View style={[styles.ringOuter, { borderColor: accentColor }]}>
        <View style={styles.ringInner}>
          <Text style={styles.caption}>SCROLL BUDGET LEFT</Text>
          <Text style={[styles.timeText, { color: accentColor }]}>
            {formatMinutesSeconds(remainingSeconds)}
          </Text>
          <Text style={styles.subText}>
            of {Math.round(totalSeconds / 60)}m daily cap
          </Text>
        </View>
      </View>

      <View style={styles.progressTrack}>
        <View
          style={[
            styles.progressFill,
            {
              width: `${Math.max(0, Math.min(100, percentRemaining))}%`,
              backgroundColor: accentColor,
            },
          ]}
        />
      </View>

      <View style={styles.footerRow}>
        <Text style={styles.footerText}>{percentRemaining}% remaining today</Text>
        <View
          style={[
            styles.badge,
            {
              backgroundColor: strictEnabled
                ? 'rgba(16, 185, 129, 0.14)'
                : 'rgba(148, 163, 184, 0.14)',
            },
          ]}
        >
          <Text
            style={[
              styles.badgeText,
              { color: strictEnabled ? COLORS.emerald : COLORS.textSecondary },
            ]}
          >
            {strictEnabled ? 'Strict Mode ON' : 'Strict Mode OFF'}
          </Text>
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: COLORS.surface,
    borderRadius: 22,
    borderWidth: 1,
    borderColor: COLORS.border,
    padding: SPACING.lg,
    alignItems: 'center',
  },
  ringOuter: {
    width: 196,
    height: 196,
    borderRadius: 98,
    borderWidth: 8,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: COLORS.bg,
    marginBottom: SPACING.md,
  },
  ringInner: {
    alignItems: 'center',
    justifyContent: 'center',
  },
  caption: {
    color: COLORS.textSecondary,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.2,
    marginBottom: 4,
  },
  timeText: {
    fontSize: 40,
    fontWeight: '800',
    fontVariant: ['tabular-nums'],
  },
  subText: {
    color: COLORS.textMuted,
    fontSize: 13,
    marginTop: 2,
  },
  progressTrack: {
    width: '100%',
    height: 8,
    borderRadius: 999,
    backgroundColor: COLORS.bg,
    overflow: 'hidden',
    marginBottom: SPACING.sm,
  },
  progressFill: {
    height: '100%',
    borderRadius: 999,
  },
  footerRow: {
    width: '100%',
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  footerText: {
    color: COLORS.textSecondary,
    fontSize: 13,
  },
  badge: {
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
  },
  badgeText: {
    fontSize: 12,
    fontWeight: '700',
  },
});
