import { NativeModules, Platform } from 'react-native';
import {
  BlockerPermissionStatus,
  BudgetGroup,
  LockSchedule,
  MonitoredApp,
} from '../types/minutelock';

interface NativeMinuteLockSpec {
  getPermissionStatus(): Promise<Partial<BlockerPermissionStatus>>;
  openUsageAccessSettings(): Promise<void>;
  openOverlaySettings(): Promise<void>;
  openAccessibilitySettings(): Promise<void>;
  requestScreenTimeAuthorization(): Promise<boolean>;
  syncRules(payloadJson: string): Promise<void>;
}

const NativeMinuteLock: NativeMinuteLockSpec | undefined =
  NativeModules.MinuteLockModule;

export const nativeBlockerBridge = {
  isNativeAvailable(): boolean {
    return Boolean(NativeMinuteLock);
  },

  async getPermissionStatus(): Promise<BlockerPermissionStatus> {
    const platform =
      Platform.OS === 'android'
        ? 'android'
        : Platform.OS === 'ios'
          ? 'ios'
          : 'web';

    if (!NativeMinuteLock) {
      return {
        platform,
        usageAccessGranted: false,
        overlayGranted: false,
        accessibilityEnabled: false,
        screenTimeAuthorized: false,
        isNativeBridgeAvailable: false,
      };
    }

    const status = await NativeMinuteLock.getPermissionStatus();
    return {
      platform,
      usageAccessGranted: Boolean(status.usageAccessGranted),
      overlayGranted: Boolean(status.overlayGranted),
      accessibilityEnabled: Boolean(status.accessibilityEnabled),
      screenTimeAuthorized: Boolean(status.screenTimeAuthorized),
      isNativeBridgeAvailable: true,
    };
  },

  async requestPermission(
    kind: 'usage' | 'overlay' | 'accessibility' | 'screentime'
  ): Promise<boolean> {
    if (!NativeMinuteLock) {
      return false;
    }

    switch (kind) {
      case 'usage':
        await NativeMinuteLock.openUsageAccessSettings();
        return true;
      case 'overlay':
        await NativeMinuteLock.openOverlaySettings();
        return true;
      case 'accessibility':
        await NativeMinuteLock.openAccessibilitySettings();
        return true;
      case 'screentime':
        return NativeMinuteLock.requestScreenTimeAuthorization();
    }
  },

  async syncBlockingRules(params: {
    apps: MonitoredApp[];
    groups: BudgetGroup[];
    schedules: LockSchedule[];
    strictEnabled: boolean;
  }): Promise<void> {
    if (!NativeMinuteLock) {
      return;
    }
    await NativeMinuteLock.syncRules(JSON.stringify(params));
  },
};
