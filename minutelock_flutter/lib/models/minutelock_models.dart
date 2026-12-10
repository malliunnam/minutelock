import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

enum AppCategory { social, video, gaming, news }

enum DrawerViewMode { grid, library }

enum AppLibraryCategory {
  socialAndVideo('Social & Video'),
  essentials('Communication & Essentials'),
  productivity('Productivity & Finance'),
  mediaAndWeb('Media & Utilities');

  const AppLibraryCategory(this.title);
  final String title;

  static AppLibraryCategory classify(InstalledApp app) {
    final p = app.packageNameAndroid.toLowerCase();
    final n = app.name.toLowerCase();
    if (p.contains('instagram') ||
        p.contains('youtube') ||
        p.contains('twitter') ||
        p.contains('reddit') ||
        p.contains('netflix') ||
        n.contains('instagram') ||
        n.contains('youtube')) {
      return AppLibraryCategory.socialAndVideo;
    }
    if (p.contains('dialer') ||
        p.contains('messaging') ||
        p.contains('whatsapp') ||
        p.contains('camera') ||
        n == 'phone' ||
        n == 'messages') {
      return AppLibraryCategory.essentials;
    }
    if (p.contains('paisa') ||
        p.contains('maps') ||
        p.contains('keep') ||
        p.contains('deskclock') ||
        n.contains('pay') ||
        n == 'notes') {
      return AppLibraryCategory.productivity;
    }
    return AppLibraryCategory.mediaAndWeb;
  }
}

enum WallpaperStyle {
  iosLiquidGlass('iOS Liquid Glass'),
  midnightAurora('Midnight Aurora'),
  nothingMatrix('Studio Titanium'),
  emeraldDusk('Emerald Mist'),
  pureOled('Pure OLED');

  const WallpaperStyle(this.label);
  final String label;
}

enum OsLauncherPreset {
  hybrid('Hybrid Flagship'),
  iosGlass('iOS 26 Glass'),
  oxygenOs('OxygenOS 15'),
  colorOs('ColorOS 15'),
  originOs('OriginOS 5');

  const OsLauncherPreset(this.label);
  final String label;
}

class InstalledApp {
  const InstalledApp({
    required this.name,
    required this.packageNameAndroid,
    this.isSystemEssential = false,
    this.iconBytes,
  });

  final String name;
  final String packageNameAndroid;
  final bool isSystemEssential;
  final Uint8List? iconBytes;

  factory InstalledApp.fromMap(Map<dynamic, dynamic> map) {
    final rawIcon = map['iconBytes'];
    return InstalledApp(
      name: (map['name'] ?? '').toString(),
      packageNameAndroid: (map['packageName'] ?? '').toString(),
      iconBytes: rawIcon is Uint8List ? rawIcon : null,
    );
  }
}

class MonitoredApp {
  const MonitoredApp({
    required this.id,
    required this.name,
    required this.packageNameAndroid,
    required this.bundleIdIos,
    required this.category,
    required this.groupId,
    required this.usedMinutesToday,
    required this.usedSecondsRemainder,
    required this.opensToday,
    required this.isSelected,
  });

  final String id;
  final String name;
  final String packageNameAndroid;
  final String bundleIdIos;
  final AppCategory category;
  final String groupId;
  final int usedMinutesToday;
  final int usedSecondsRemainder;
  final int opensToday;
  final bool isSelected;

  MonitoredApp copyWith({
    int? usedMinutesToday,
    int? usedSecondsRemainder,
    int? opensToday,
    bool? isSelected,
  }) {
    return MonitoredApp(
      id: id,
      name: name,
      packageNameAndroid: packageNameAndroid,
      bundleIdIos: bundleIdIos,
      category: category,
      groupId: groupId,
      usedMinutesToday: usedMinutesToday ?? this.usedMinutesToday,
      usedSecondsRemainder: usedSecondsRemainder ?? this.usedSecondsRemainder,
      opensToday: opensToday ?? this.opensToday,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'packageNameAndroid': packageNameAndroid,
        'bundleIdIos': bundleIdIos,
        'category': category.name,
        'groupId': groupId,
        'usedMinutesToday': usedMinutesToday,
        'usedSecondsRemainder': usedSecondsRemainder,
        'opensToday': opensToday,
        'isSelected': isSelected,
      };
}

class BudgetGroup {
  const BudgetGroup({
    required this.id,
    required this.name,
    required this.dailyLimitMinutes,
    required this.perSessionCapMinutes,
    required this.accentColor,
  });

  final String id;
  final String name;
  final int dailyLimitMinutes;
  final int perSessionCapMinutes;
  final Color accentColor;

  BudgetGroup copyWith({
    int? dailyLimitMinutes,
    int? perSessionCapMinutes,
  }) {
    return BudgetGroup(
      id: id,
      name: name,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      perSessionCapMinutes: perSessionCapMinutes ?? this.perSessionCapMinutes,
      accentColor: accentColor,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dailyLimitMinutes': dailyLimitMinutes,
        'perSessionCapMinutes': perSessionCapMinutes,
      };
}

class LockSchedule {
  const LockSchedule({
    required this.id,
    required this.name,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.daysOfWeek,
    required this.enabled,
  });

  final String id;
  final String name;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;

  /// Day indices matching JS getDay() convention: 0 = Sun .. 6 = Sat.
  final List<int> daysOfWeek;
  final bool enabled;

  LockSchedule copyWith({bool? enabled}) {
    return LockSchedule(
      id: id,
      name: name,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
      daysOfWeek: daysOfWeek,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        'daysOfWeek': daysOfWeek,
        'enabled': enabled,
      };
}

class StrictModeConfig {
  const StrictModeConfig({
    required this.enabled,
    required this.preventEditWhenLocked,
    required this.emergencyUnlockAllowed,
    required this.emergencyHoldSeconds,
    required this.emergencyUsedToday,
    required this.resetHour,
  });

  final bool enabled;
  final bool preventEditWhenLocked;
  final bool emergencyUnlockAllowed;
  final int emergencyHoldSeconds;
  final bool emergencyUsedToday;
  final int resetHour;

  StrictModeConfig copyWith({
    bool? enabled,
    bool? preventEditWhenLocked,
    bool? emergencyUnlockAllowed,
    bool? emergencyUsedToday,
  }) {
    return StrictModeConfig(
      enabled: enabled ?? this.enabled,
      preventEditWhenLocked:
          preventEditWhenLocked ?? this.preventEditWhenLocked,
      emergencyUnlockAllowed:
          emergencyUnlockAllowed ?? this.emergencyUnlockAllowed,
      emergencyHoldSeconds: emergencyHoldSeconds,
      emergencyUsedToday: emergencyUsedToday ?? this.emergencyUsedToday,
      resetHour: resetHour,
    );
  }
}

class DailyInsight {
  const DailyInsight({
    required this.dayLabel,
    required this.usedMinutes,
    required this.budgetMinutes,
    required this.withinBudget,
  });

  final String dayLabel;
  final int usedMinutes;
  final int budgetMinutes;
  final bool withinBudget;
}

class BlockerPermissionStatus {
  const BlockerPermissionStatus({
    required this.platform,
    required this.usageAccessGranted,
    required this.overlayGranted,
    required this.accessibilityEnabled,
    required this.screenTimeAuthorized,
    required this.isDefaultLauncher,
    required this.isNativeBridgeAvailable,
  });

  final String platform;
  final bool usageAccessGranted;
  final bool overlayGranted;
  final bool accessibilityEnabled;
  final bool screenTimeAuthorized;
  final bool isDefaultLauncher;
  final bool isNativeBridgeAvailable;
}

class BudgetSummary {
  const BudgetSummary({
    required this.totalLimitSeconds,
    required this.totalUsedSeconds,
    required this.totalRemainingSeconds,
    required this.percentRemaining,
  });

  final int totalLimitSeconds;
  final int totalUsedSeconds;
  final int totalRemainingSeconds;
  final int percentRemaining;
}

sealed class LockReason {
  const LockReason();

  bool get isLocked => this is! UnlockedReason;

  int get remainingSeconds => switch (this) {
        UnlockedReason() => 0,
        AppTimedLockReason(:final remainingSeconds) => remainingSeconds,
        QuickFocusReason(:final remainingSeconds) => remainingSeconds,
        ScheduleActiveReason(:final remainingSeconds) => remainingSeconds,
        BudgetExhaustedReason(:final remainingSeconds) => remainingSeconds,
      };
}

class UnlockedReason extends LockReason {
  const UnlockedReason();
}

class AppTimedLockReason extends LockReason {
  const AppTimedLockReason({
    required this.unlocksAt,
    required this.remainingSeconds,
  });

  final DateTime unlocksAt;
  @override
  final int remainingSeconds;
}

class BudgetExhaustedReason extends LockReason {
  const BudgetExhaustedReason(
    this.groupName, {
    this.remainingSeconds = 0,
  });

  final String groupName;
  @override
  final int remainingSeconds;
}

class ScheduleActiveReason extends LockReason {
  const ScheduleActiveReason(
    this.scheduleName, {
    this.remainingSeconds = 0,
  });

  final String scheduleName;
  @override
  final int remainingSeconds;
}

class QuickFocusReason extends LockReason {
  const QuickFocusReason({
    required this.remainingMinutes,
    required this.remainingSeconds,
  });

  final int remainingMinutes;
  @override
  final int remainingSeconds;
}

enum BlockerPermissionKind {
  usage,
  overlay,
  accessibility,
  screentime,
  launcher,
}
