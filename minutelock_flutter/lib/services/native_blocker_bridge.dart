import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/minutelock_models.dart';
import 'web_storage_stub.dart' if (dart.library.js_interop) 'web_storage_web.dart'
    as web_storage;

/// Platform channel bridge to Android/iOS launcher & OS-level app blocker modules.
class NativeBlockerBridge {
  const NativeBlockerBridge([this._channel]);

  static const MethodChannel _defaultChannel =
      MethodChannel('com.minutelock/blocker');

  final MethodChannel? _channel;

  MethodChannel get channel => _channel ?? _defaultChannel;

  String get _platformName {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'web',
    };
  }

  Future<BlockerPermissionStatus> getPermissionStatus() async {
    final platform = _platformName;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return BlockerPermissionStatus(
        platform: platform,
        usageAccessGranted: false,
        overlayGranted: false,
        accessibilityEnabled: false,
        screenTimeAuthorized: false,
        isDefaultLauncher: false,
        isNativeBridgeAvailable: false,
      );
    }

    try {
      final result =
          await channel.invokeMapMethod<String, dynamic>('getPermissionStatus');
      if (result == null) {
        return BlockerPermissionStatus(
          platform: platform,
          usageAccessGranted: false,
          overlayGranted: false,
          accessibilityEnabled: false,
          screenTimeAuthorized: false,
          isDefaultLauncher: false,
          isNativeBridgeAvailable: false,
        );
      }
      return BlockerPermissionStatus(
        platform: platform,
        usageAccessGranted: result['usageAccessGranted'] == true,
        overlayGranted: result['overlayGranted'] == true,
        accessibilityEnabled: result['accessibilityEnabled'] == true,
        screenTimeAuthorized: result['screenTimeAuthorized'] == true,
        isDefaultLauncher: result['isDefaultLauncher'] == true,
        isNativeBridgeAvailable: true,
      );
    } on MissingPluginException {
      return BlockerPermissionStatus(
        platform: platform,
        usageAccessGranted: false,
        overlayGranted: false,
        accessibilityEnabled: false,
        screenTimeAuthorized: false,
        isDefaultLauncher: false,
        isNativeBridgeAvailable: false,
      );
    }
  }

  Future<List<InstalledApp>?> getInstalledApps() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final raw = await channel.invokeListMethod<dynamic>('getInstalledApps');
      if (raw == null) return null;
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map(InstalledApp.fromMap)
          .where((a) => a.name.isNotEmpty && a.packageNameAndroid.isNotEmpty)
          .toList();
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> launchApp(String packageName) async {
    try {
      final launched = await channel
          .invokeMethod<bool>('launchApp', {'packageName': packageName});
      return launched ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<Map<String, String>?> getSystemRolePackages() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final raw = await channel
          .invokeMapMethod<String, dynamic>('getSystemRolePackages');
      if (raw == null) return null;
      return {
        for (final entry in raw.entries)
          if (entry.value != null) entry.key: entry.value.toString(),
      };
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> openAppInfo(String packageName) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final ok = await channel
          .invokeMethod<bool>('openAppInfo', {'packageName': packageName});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> uninstallApp(String packageName) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final ok = await channel
          .invokeMethod<bool>('uninstallApp', {'packageName': packageName});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> expandNotifications() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final ok = await channel.invokeMethod<bool>('expandNotifications');
      return ok ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> openIosFamilyActivityPicker() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    try {
      final ok =
          await channel.invokeMethod<bool>('openIosFamilyActivityPicker');
      return ok ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  void setHomePressedHandler(VoidCallback? onHomePressed) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (onHomePressed == null) {
      channel.setMethodCallHandler(null);
      return;
    }
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onHomePressed') {
        onHomePressed();
      }
    });
  }

  Future<bool> requestPermission(BlockerPermissionKind kind) async {
    try {
      switch (kind) {
        case BlockerPermissionKind.usage:
          await channel.invokeMethod<void>('openUsageAccessSettings');
          return true;
        case BlockerPermissionKind.overlay:
          await channel.invokeMethod<void>('openOverlaySettings');
          return true;
        case BlockerPermissionKind.accessibility:
          await channel.invokeMethod<void>('openAccessibilitySettings');
          return true;
        case BlockerPermissionKind.screentime:
          final granted = await channel
              .invokeMethod<bool>('requestScreenTimeAuthorization');
          return granted ?? false;
        case BlockerPermissionKind.launcher:
          await channel.invokeMethod<void>('openDefaultLauncherSettings');
          return true;
      }
    } on MissingPluginException {
      return false;
    }
  }

  Future<Map<String, int>?> getTodayUsageSeconds({
    required List<String> packageNames,
    required int sinceEpochMs,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final raw = await channel.invokeMapMethod<String, dynamic>(
        'getTodayUsageSeconds',
        {
          'packageNames': packageNames,
          'sinceEpochMs': sinceEpochMs,
        },
      );
      if (raw == null) return null;
      return {
        for (final entry in raw.entries)
          if (entry.value is int) entry.key: entry.value as int,
      };
    } on MissingPluginException {
      return null;
    }
  }

  Future<String?> loadSavedRules() async {
    if (kIsWeb) {
      return web_storage.loadWebPersistedRules();
    }
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return null;
    }
    try {
      return await channel.invokeMethod<String>('loadRules');
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> syncBlockingRules({
    required List<MonitoredApp> apps,
    required List<BudgetGroup> groups,
    required List<LockSchedule> schedules,
    required bool strictEnabled,
    required bool hasCompletedOnboarding,
    String wallpaperStyle = 'iosLiquidGlass',
    String osPreset = 'hybrid',
    List<String> pinnedEssentialPackages = const [],
    List<String> homeGridOrder = const [],
    String quickNote = '',
    int focusCheckIns = 0,
    Map<String, DateTime> appLockUntil = const {},
    DateTime? quickFocusEndsAt,
    DateTime? zenEndsAt,
    Map<String, dynamic>? customization,
  }) async {
    final lockedUntilMs = <String, int>{
      for (final entry in appLockUntil.entries)
        entry.key: entry.value.millisecondsSinceEpoch,
    };
    final payload = jsonEncode({
      'apps': apps.map((a) => a.toJson()).toList(),
      'groups': groups.map((g) => g.toJson()).toList(),
      'schedules': schedules.map((s) => s.toJson()).toList(),
      'strictEnabled': strictEnabled,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'wallpaperStyle': wallpaperStyle,
      'osPreset': osPreset,
      'pinnedEssentialPackages': pinnedEssentialPackages,
      'homeGridOrder': homeGridOrder,
      'quickNote': quickNote,
      'focusCheckIns': focusCheckIns,
      'appLockUntilMs': lockedUntilMs,
      'quickFocusEndsAtMs': quickFocusEndsAt?.millisecondsSinceEpoch,
      'zenEndsAtMs': zenEndsAt?.millisecondsSinceEpoch,
      'customization': ?customization,
    });
    if (kIsWeb) {
      web_storage.saveWebPersistedRules(payload);
      return;
    }
    try {
      await channel.invokeMethod<void>('syncRules', {'payloadJson': payload});
    } on MissingPluginException {
      // Safe no-op on Web/Desktop/test environments without native channel.
    }
  }
}
