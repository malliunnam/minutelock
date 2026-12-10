import React, { useState } from 'react';
import {
  Pressable,
  SafeAreaView,
  StatusBar,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { StrictLockModal } from './src/components/StrictLockModal';
import { COLORS, SPACING } from './src/constants/theme';
import {
  MinuteLockProvider,
  useMinuteLock,
} from './src/context/MinuteLockContext';
import { BudgetsScreen } from './src/screens/BudgetsScreen';
import { DashboardScreen } from './src/screens/DashboardScreen';
import { InsightsScreen } from './src/screens/InsightsScreen';
import { SchedulesScreen } from './src/screens/SchedulesScreen';

type TabKey = 'dashboard' | 'budgets' | 'schedules' | 'insights';

const TABS: { key: TabKey; label: string }[] = [
  { key: 'dashboard', label: 'Home' },
  { key: 'budgets', label: 'Budgets' },
  { key: 'schedules', label: 'Strict' },
  { key: 'insights', label: 'Insights' },
];

function MinuteLockShell() {
  const [activeTab, setActiveTab] = useState<TabKey>('dashboard');
  const {
    lockedOverlayApp,
    lockedOverlayReason,
    strictConfig,
    streakDays,
    dismissLockedOverlay,
    activateEmergencyUnlock,
  } = useMinuteLock();

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar barStyle="light-content" backgroundColor={COLORS.bg} />

      <View style={styles.body}>
        {activeTab === 'dashboard' && <DashboardScreen />}
        {activeTab === 'budgets' && <BudgetsScreen />}
        {activeTab === 'schedules' && <SchedulesScreen />}
        {activeTab === 'insights' && <InsightsScreen />}
      </View>

      <View style={styles.tabBar}>
        {TABS.map((tab) => {
          const isActive = activeTab === tab.key;
          return (
            <Pressable
              key={tab.key}
              style={styles.tabItem}
              onPress={() => setActiveTab(tab.key)}
            >
              <Text
                style={[
                  styles.tabLabel,
                  { color: isActive ? COLORS.primary : COLORS.textMuted },
                ]}
              >
                {tab.label}
              </Text>
              {isActive && <View style={styles.tabIndicator} />}
            </Pressable>
          );
        })}
      </View>

      <StrictLockModal
        visible={Boolean(lockedOverlayApp)}
        app={lockedOverlayApp}
        reason={lockedOverlayReason}
        strictConfig={strictConfig}
        streakDays={streakDays}
        onDismiss={dismissLockedOverlay}
        onEmergencyUnlock={activateEmergencyUnlock}
      />
    </SafeAreaView>
  );
}

export default function App() {
  return (
    <MinuteLockProvider>
      <MinuteLockShell />
    </MinuteLockProvider>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: COLORS.bg,
  },
  body: {
    flex: 1,
  },
  tabBar: {
    flexDirection: 'row',
    backgroundColor: COLORS.surface,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
    paddingVertical: SPACING.sm,
  },
  tabItem: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 4,
  },
  tabLabel: {
    fontSize: 13,
    fontWeight: '700',
  },
  tabIndicator: {
    width: 20,
    height: 3,
    borderRadius: 999,
    backgroundColor: COLORS.primary,
  },
});
