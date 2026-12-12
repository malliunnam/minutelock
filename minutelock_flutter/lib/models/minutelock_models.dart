import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

enum AppCategory { social, video, gaming, news }

enum DrawerViewMode { grid, library }

enum AppLibraryCategory {
  socialAndVideo('Social & Video'),
  essentials('Essentials'),
  productivity('Productivity'),
  mediaAndWeb('Utilities');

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
        p.contains('mms') ||
        p.contains('contacts') ||
        p.contains('whatsapp') ||
        n == 'phone' ||
        n == 'messages') {
      return AppLibraryCategory.essentials;
    }
    if (p.contains('paisa') ||
        p.contains('maps') ||
        p.contains('keep') ||
        p.contains('clock') ||
        p.contains('calendar') ||
        p.contains('settings') ||
        p.contains('notes') ||
        n.contains('pay') ||
        n == 'notes') {
      return AppLibraryCategory.productivity;
    }
    return AppLibraryCategory.mediaAndWeb;
  }
}

enum WallpaperStyle {
  iosLiquidGlass('Crystal Liquid Glass'),
  midnightAurora('Midnight Aurora'),
  nothingMatrix('Studio Titanium'),
  emeraldDusk('Emerald Mist'),
  pureOled('Pure OLED'),
  systemWallpaper('Phone Wallpaper');

  const WallpaperStyle(this.label);
  final String label;
}

enum OsLauncherPreset {
  hybrid('Signature Flagship'),
  iosGlass('Frosted Glass'),
  oxygenOs('Velocity Crimson'),
  colorOs('Luminous Aura'),
  originOs('Atomic Studio');

  const OsLauncherPreset(this.label);
  final String label;
}

enum LauncherIconShape {
  squircle('Squircle'),
  circle('Circle'),
  rounded('Soft Square');

  const LauncherIconShape(this.label);
  final String label;
}

enum LauncherIconSize {
  compact('Compact', 44),
  balanced('Balanced', 52),
  large('Large', 58);

  const LauncherIconSize(this.label, this.px);
  final String label;
  final double px;
}

enum LauncherClockStyle {
  osAuto('Theme Auto'),
  redAccent('Crimson Digit'),
  editorial('Editorial Light'),
  boldSans('Bold Compact');

  const LauncherClockStyle(this.label);
  final String label;
}

enum LauncherAccentTheme {
  emerald('Emerald', Color(0xFF10B981)),
  sky('Sky Ice', Color(0xFF38BDF8)),
  crimson('Crimson', Color(0xFFEB0028)),
  violet('Violet', Color(0xFFA78BFA)),
  amber('Amber', Color(0xFFF59E0B));

  const LauncherAccentTheme(this.label, this.color);
  final String label;
  final Color color;
}

enum LauncherFolderSize {
  compact('Small', 112),
  standard('Standard', 132),
  expanded('Tall', 152);

  const LauncherFolderSize(this.label, this.height);
  final String label;
  final double height;
}

enum LauncherGlassTexture {
  real('Real', 1.35),
  natural('Natural', 1.0),
  soft('Soft', 0.68);

  const LauncherGlassTexture(this.label, this.intensity);
  final String label;
  final double intensity;
}

/// Full user customization settings for Home, Clock, Icons, Dock, and Glass.
class LauncherCustomization {
  const LauncherCustomization({
    this.gridColumns = 4,
    this.iconSize = LauncherIconSize.balanced,
    this.iconShape = LauncherIconShape.squircle,
    this.folderSize = LauncherFolderSize.standard,
    this.glassTexture = LauncherGlassTexture.natural,
    this.showHomeLabels = true,
    this.use24HourClock = true,
    this.clockStyle = LauncherClockStyle.osAuto,
    this.showWidgetsRow = true,
    this.showBudgetGauge = true,
    this.showDockBar = true,
    this.accentTheme = LauncherAccentTheme.emerald,
    this.glassIntensity = 1.0,
    this.dockPackages = defaultDockPackages,
    this.klotskiSpans = const {},
    this.homeSlots = const {},
    this.homeFolders = const {},
  });

  static const List<String> defaultDockPackages = [
    'com.google.android.dialer',
    'com.google.android.apps.messaging',
    'com.android.chrome',
    'com.android.camera2',
  ];

  final int gridColumns;
  final LauncherIconSize iconSize;
  final LauncherIconShape iconShape;
  final LauncherFolderSize folderSize;
  final LauncherGlassTexture glassTexture;
  final bool showHomeLabels;
  final bool use24HourClock;
  final LauncherClockStyle clockStyle;
  final bool showWidgetsRow;
  final bool showBudgetGauge;
  final bool showDockBar;
  final LauncherAccentTheme accentTheme;
  final double glassIntensity;
  final List<String> dockPackages;
  final Map<String, String> klotskiSpans;
  final Map<String, int> homeSlots;
  final Map<String, List<String>> homeFolders;

  String klotskiSpanFor(String pkg) => klotskiSpans[pkg] ?? '1x1';

  LauncherCustomization copyWith({
    int? gridColumns,
    LauncherIconSize? iconSize,
    LauncherIconShape? iconShape,
    LauncherFolderSize? folderSize,
    LauncherGlassTexture? glassTexture,
    bool? showHomeLabels,
    bool? use24HourClock,
    LauncherClockStyle? clockStyle,
    bool? showWidgetsRow,
    bool? showBudgetGauge,
    bool? showDockBar,
    LauncherAccentTheme? accentTheme,
    double? glassIntensity,
    List<String>? dockPackages,
    Map<String, String>? klotskiSpans,
    Map<String, int>? homeSlots,
    Map<String, List<String>>? homeFolders,
  }) {
    return LauncherCustomization(
      gridColumns: (gridColumns ?? this.gridColumns).clamp(3, 5),
      iconSize: iconSize ?? this.iconSize,
      iconShape: iconShape ?? this.iconShape,
      folderSize: folderSize ?? this.folderSize,
      glassTexture: glassTexture ?? this.glassTexture,
      showHomeLabels: showHomeLabels ?? this.showHomeLabels,
      use24HourClock: use24HourClock ?? this.use24HourClock,
      clockStyle: clockStyle ?? this.clockStyle,
      showWidgetsRow: showWidgetsRow ?? this.showWidgetsRow,
      showBudgetGauge: showBudgetGauge ?? this.showBudgetGauge,
      showDockBar: showDockBar ?? this.showDockBar,
      accentTheme: accentTheme ?? this.accentTheme,
      glassIntensity: (glassIntensity ?? this.glassIntensity).clamp(0.6, 1.5),
      dockPackages: dockPackages ?? this.dockPackages,
      klotskiSpans: klotskiSpans ?? this.klotskiSpans,
      homeSlots: homeSlots ?? this.homeSlots,
      homeFolders: homeFolders ?? this.homeFolders,
    );
  }

  Map<String, dynamic> toJson() => {
        'gridColumns': gridColumns,
        'iconSize': iconSize.name,
        'iconShape': iconShape.name,
        'folderSize': folderSize.name,
        'glassTexture': glassTexture.name,
        'showHomeLabels': showHomeLabels,
        'use24HourClock': use24HourClock,
        'clockStyle': clockStyle.name,
        'showWidgetsRow': showWidgetsRow,
        'showBudgetGauge': showBudgetGauge,
        'showDockBar': showDockBar,
        'accentTheme': accentTheme.name,
        'glassIntensity': glassIntensity,
        'dockPackages': dockPackages,
        'klotskiSpans': klotskiSpans,
        'homeSlots': homeSlots,
        'homeFolders': homeFolders,
      };

  factory LauncherCustomization.fromJson(Map<dynamic, dynamic> json) {
    final cols = json['gridColumns'];
    final iconSizeName = json['iconSize']?.toString();
    final iconShapeName = json['iconShape']?.toString();
    final folderSizeName = json['folderSize']?.toString();
    final glassTextureName = json['glassTexture']?.toString();
    final clockStyleName = json['clockStyle']?.toString();
    final accentName = json['accentTheme']?.toString();
    final glassRaw = json['glassIntensity'];
    final dockRaw = json['dockPackages'];

    return LauncherCustomization(
      gridColumns: cols is int ? cols.clamp(3, 5) : 4,
      iconSize: LauncherIconSize.values.firstWhere(
        (v) => v.name == iconSizeName,
        orElse: () => LauncherIconSize.balanced,
      ),
      iconShape: LauncherIconShape.values.firstWhere(
        (v) => v.name == iconShapeName,
        orElse: () => LauncherIconShape.squircle,
      ),
      folderSize: LauncherFolderSize.values.firstWhere(
        (v) => v.name == folderSizeName,
        orElse: () => LauncherFolderSize.standard,
      ),
      glassTexture: LauncherGlassTexture.values.firstWhere(
        (v) => v.name == glassTextureName,
        orElse: () => LauncherGlassTexture.natural,
      ),
      showHomeLabels:
          json['showHomeLabels'] is bool ? json['showHomeLabels'] as bool : true,
      use24HourClock:
          json['use24HourClock'] is bool ? json['use24HourClock'] as bool : true,
      clockStyle: LauncherClockStyle.values.firstWhere(
        (v) => v.name == clockStyleName,
        orElse: () => LauncherClockStyle.osAuto,
      ),
      showWidgetsRow:
          json['showWidgetsRow'] is bool ? json['showWidgetsRow'] as bool : true,
      showBudgetGauge: json['showBudgetGauge'] is bool
          ? json['showBudgetGauge'] as bool
          : true,
      showDockBar:
          json['showDockBar'] is bool ? json['showDockBar'] as bool : true,
      accentTheme: LauncherAccentTheme.values.firstWhere(
        (v) => v.name == accentName,
        orElse: () => LauncherAccentTheme.emerald,
      ),
      glassIntensity:
          glassRaw is num ? glassRaw.toDouble().clamp(0.6, 1.5) : 1.0,
      dockPackages: dockRaw is List && dockRaw.isNotEmpty
          ? dockRaw.map((e) => e.toString()).take(5).toList()
          : defaultDockPackages,
      klotskiSpans: json['klotskiSpans'] is Map
          ? (json['klotskiSpans'] as Map).map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            )
          : const {},
      homeSlots: json['homeSlots'] is Map
          ? (json['homeSlots'] as Map).map(
              (k, v) => MapEntry(k.toString(), (v as num).toInt()),
            )
          : const {},
      homeFolders: json['homeFolders'] is Map
          ? (json['homeFolders'] as Map).map(
              (k, v) => MapEntry(
                k.toString(),
                (v as List).map((e) => e.toString()).toList(),
              ),
            )
          : const {},
    );
  }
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
