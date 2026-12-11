import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/default_state.dart';
import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../services/native_blocker_bridge.dart';

/// Central state controller for MinuteLock Launcher, onboarding, and unbreakable locks.
class MinuteLockController extends ChangeNotifier {
  MinuteLockController({
    NativeBlockerBridge? bridge,
    bool startTicker = true,
    bool skipOnboarding = false,
  })  : _bridge = bridge ?? const NativeBlockerBridge(),
        _hasCompletedOnboarding = skipOnboarding {
    _initNativeState();
    _syncRules();
    if (startTicker) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    }
  }

  final NativeBlockerBridge _bridge;
  Timer? _ticker;
  int _tickCount = 0;
  bool _disposed = false;
  bool _hasCompletedOnboarding;
  WallpaperStyle _wallpaperStyle = WallpaperStyle.iosLiquidGlass;
  OsLauncherPreset _osPreset = OsLauncherPreset.hybrid;
  LauncherCustomization _customization = const LauncherCustomization();

  List<MonitoredApp> _apps = DefaultState.apps();
  List<InstalledApp> _installedApps = DefaultState.installedApps();
  Map<String, String> _systemRolePackages = {};
  final Set<String> _pinnedEssentialPackages =
      Set<String>.from(DefaultState.defaultPinnedEssentialPackages);
  final Set<String> _hiddenFromHomePackages = {};
  final List<String> _homeGridOrder = [];
  bool _isEditHomeMode = false;
  final List<BudgetGroup> _groups =
      List<BudgetGroup>.from(DefaultState.groups());
  List<LockSchedule> _schedules = DefaultState.schedules();
  StrictModeConfig _strictConfig = DefaultState.strictConfig;
  final List<DailyInsight> _weeklyInsights = DefaultState.weeklyInsights;

  BlockerPermissionStatus _permissions = const BlockerPermissionStatus(
    platform: 'android',
    usageAccessGranted: false,
    overlayGranted: false,
    accessibilityEnabled: false,
    screenTimeAuthorized: false,
    isDefaultLauncher: false,
    isNativeBridgeAvailable: false,
  );

  DateTime? _quickFocusEndsAt;
  DateTime? _zenEndsAt;
  DateTime? _emergencyUnlockEndsAt;
  final Map<String, DateTime> _appLockUntil = {};
  String? _activeSimulatedAppId;
  String? _lockedOverlayAppId;
  String? _lastLaunchNotice;
  Timer? _launchNoticeTimer;
  Timer? _noteSyncTimer;
  String _quickNote = 'Finish key task before checking social apps.';
  int _focusCheckIns = 2;
  bool _isAmbientFocusAudioOn = false;
  String _ambientTrack = 'Rain';
  DrawerViewMode _drawerViewMode = DrawerViewMode.grid;
  DateTime _now = DateTime.now();

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  WallpaperStyle get wallpaperStyle => _wallpaperStyle;
  OsLauncherPreset get osPreset => _osPreset;
  LauncherCustomization get customization => _customization;
  List<String> get activeDockPackages => _customization.dockPackages;
  bool get isEditHomeMode => _isEditHomeMode;
  List<MonitoredApp> get apps => List.unmodifiable(_apps);
  List<InstalledApp> get installedApps => List.unmodifiable(_installedApps);
  List<BudgetGroup> get groups => List.unmodifiable(_groups);
  List<LockSchedule> get schedules => List.unmodifiable(_schedules);
  StrictModeConfig get strictConfig => _strictConfig;
  List<DailyInsight> get weeklyInsights => List.unmodifiable(_weeklyInsights);
  BlockerPermissionStatus get permissions => _permissions;
  DateTime? get quickFocusEndsAt => _quickFocusEndsAt;
  DateTime? get zenEndsAt => _zenEndsAt;
  DateTime? get emergencyUnlockEndsAt => _emergencyUnlockEndsAt;
  String? get activeSimulatedAppId => _activeSimulatedAppId;
  String? get lastLaunchNotice => _lastLaunchNotice;
  String get quickNote => _quickNote;
  int get focusCheckIns => _focusCheckIns;
  bool get isAmbientFocusAudioOn => _isAmbientFocusAudioOn;
  String get ambientTrack => _ambientTrack;
  DrawerViewMode get drawerViewMode => _drawerViewMode;
  DateTime get now => _now;

  void completeOnboarding({
    required Set<String> selectedPackages,
    required int dailyLimitMinutes,
    required bool strictEnabled,
  }) {
    final clamped = dailyLimitMinutes.clamp(5, 240);
    final updatedApps = _apps
        .map((a) => a.copyWith(
              isSelected:
                  !BudgetEngine.isAlwaysAllowedEssentialPackage(
                          a.packageNameAndroid) &&
                      selectedPackages.contains(a.packageNameAndroid),
              usedMinutesToday: 0,
              usedSecondsRemainder: 0,
              opensToday: 0,
            ))
        .toList();

    for (final pkg in selectedPackages) {
      if (BudgetEngine.isAlwaysAllowedEssentialPackage(pkg)) continue;
      final alreadyTracked =
          updatedApps.any((a) => a.packageNameAndroid == pkg);
      if (!alreadyTracked) {
        final installed =
            _installedApps.where((i) => i.packageNameAndroid == pkg).firstOrNull;
        if (installed != null) {
          final isVideo =
              AppLibraryCategory.classify(installed) ==
                  AppLibraryCategory.socialAndVideo &&
              (pkg.contains('youtube') || pkg.contains('netflix'));
          updatedApps.add(
            MonitoredApp(
              id: pkg.replaceAll('.', '_'),
              name: installed.name,
              packageNameAndroid: installed.packageNameAndroid,
              bundleIdIos: installed.packageNameAndroid,
              category: isVideo ? AppCategory.video : AppCategory.social,
              groupId: isVideo ? 'video-binge' : 'social-scroll',
              usedMinutesToday: 0,
              usedSecondsRemainder: 0,
              opensToday: 0,
              isSelected: true,
            ),
          );
        }
      }
      _pinnedEssentialPackages.remove(pkg);
    }

    _apps = updatedApps;
    for (var i = 0; i < _groups.length; i++) {
      _groups[i] = _groups[i].copyWith(dailyLimitMinutes: clamped);
    }
    _strictConfig = _strictConfig.copyWith(enabled: strictEnabled);
    _hasCompletedOnboarding = true;
    _syncRules();
    notifyListeners();
  }

  void skipOnboardingDemo() {
    _hasCompletedOnboarding = true;
    _syncRules();
    notifyListeners();
  }

  void replayOnboarding() {
    if (isAnyLockActive) return;
    _hasCompletedOnboarding = false;
    _syncRules();
    notifyListeners();
  }

  void setWallpaperStyle(WallpaperStyle style) {
    _wallpaperStyle = style;
    _syncRules();
    notifyListeners();
  }

  void setOsPreset(OsLauncherPreset preset) {
    _osPreset = preset;
    _syncRules();
    notifyListeners();
  }

  void updateCustomization(LauncherCustomization next) {
    _customization = next;
    _syncRules();
    notifyListeners();
  }

  void mutateCustomization(
    LauncherCustomization Function(LauncherCustomization current) updater,
  ) {
    _customization = updater(_customization);
    _syncRules();
    notifyListeners();
  }

  void toggleDockApp(String packageName) {
    final current = List<String>.from(_customization.dockPackages);
    if (current.contains(packageName)) {
      if (current.length <= 2) return; // Keep at least 2 dock slots
      current.remove(packageName);
    } else {
      if (current.length >= 5) {
        current.removeAt(0);
      }
      current.add(packageName);
    }
    _customization = _customization.copyWith(dockPackages: current);
    _syncRules();
    notifyListeners();
  }

  void resetCustomizationToDefaults() {
    _wallpaperStyle = WallpaperStyle.iosLiquidGlass;
    _osPreset = OsLauncherPreset.hybrid;
    _customization = const LauncherCustomization();
    _syncRules();
    notifyListeners();
  }

  void setEditHomeMode(bool editing) {
    if (_isEditHomeMode == editing) return;
    _isEditHomeMode = editing;
    notifyListeners();
  }

  static const List<String> dockPackages =
      LauncherCustomization.defaultDockPackages;

  List<InstalledApp> get homeGridApps {
    final activeDock = _customization.dockPackages;
    final vaultExcluded = _customization.showWidgetsRow
        ? resolvedVaultFolderApps.map((a) => a.packageNameAndroid).toSet()
        : const <String>{};
    final installedByPkg = <String, InstalledApp>{
      for (final i in _installedApps) i.packageNameAndroid: i,
    };
    final restrictToInstalled = _permissions.isNativeBridgeAvailable;

    InstalledApp? resolvePkg(String pkg, {String? fallbackName}) {
      final found = installedByPkg[pkg];
      if (found != null) return found;
      if (restrictToInstalled || fallbackName == null) return null;
      return InstalledApp(name: fallbackName, packageNameAndroid: pkg);
    }

    final desired = <InstalledApp>[
      for (final m in _apps.where((a) => a.isSelected))
        if (!activeDock.contains(m.packageNameAndroid) &&
            !vaultExcluded.contains(m.packageNameAndroid) &&
            !_hiddenFromHomePackages.contains(m.packageNameAndroid))
          ?resolvePkg(m.packageNameAndroid, fallbackName: m.name),
      for (final pkg in _pinnedEssentialPackages)
        if (!activeDock.contains(pkg) && !vaultExcluded.contains(pkg))
          ?resolvePkg(pkg),
      if (!restrictToInstalled)
        for (final pkg in const [
          'com.whatsapp',
          'com.spotify.music',
          'com.android.settings',
        ])
          if (!activeDock.contains(pkg) &&
              !vaultExcluded.contains(pkg) &&
              !_hiddenFromHomePackages.contains(pkg))
            ?resolvePkg(pkg),
    ];

    final byPkg = <String, InstalledApp>{
      for (final app in desired) app.packageNameAndroid: app,
    };
    // Fill up to grid capacity with real installed apps on device if fewer than 6 pinned.
    final maxHomeCount = _customization.showWidgetsRow
        ? (_customization.gridColumns * 3).clamp(9, 15)
        : (_customization.gridColumns * 4).clamp(12, 20);
    if (restrictToInstalled && byPkg.length < maxHomeCount) {
      for (final app in _installedApps) {
        if (byPkg.length >= maxHomeCount) break;
        if (activeDock.contains(app.packageNameAndroid)) continue;
        byPkg.putIfAbsent(app.packageNameAndroid, () => app);
      }
    }

    _homeGridOrder.removeWhere((pkg) => !byPkg.containsKey(pkg));
    for (final app in byPkg.values) {
      if (!_homeGridOrder.contains(app.packageNameAndroid)) {
        _homeGridOrder.add(app.packageNameAndroid);
      }
    }
    return [
      for (final pkg in _homeGridOrder.take(maxHomeCount))
        if (byPkg[pkg] != null) byPkg[pkg]!,
    ];
  }

  /// Resolves a role ('phone', 'messages', 'browser', 'camera', 'clock', 'gallery', 'settings')
  /// to an actually installed app on the current device.
  InstalledApp? resolveInstalledByRole(String role) {
    final mappedPkg = _systemRolePackages[role];
    if (mappedPkg != null) {
      final hit = _installedApps
          .where((a) => a.packageNameAndroid == mappedPkg)
          .firstOrNull;
      if (hit != null) return hit;
    }

    final List<String> keywords = switch (role) {
      'phone' => const ['dialer', 'phone', 'incallui', 'contacts'],
      'messages' => const ['messaging', 'messages', 'mms'],
      'camera' => const ['camera', 'alphacamera'],
      'browser' => const ['chrome', 'browser'],
      'clock' => const ['deskclock', 'clock'],
      'gallery' => const ['gallery', 'photos'],
      'settings' => const ['settings'],
      'notes' => const ['keep', 'notes'],
      'pay' => const ['paisa', 'wallet', 'pay'],
      _ => [role],
    };

    for (final kw in keywords) {
      for (final app in _installedApps) {
        final p = app.packageNameAndroid.toLowerCase();
        final n = app.name.toLowerCase();
        if (p.contains(kw) || n == kw) {
          return app;
        }
      }
    }
    return null;
  }

  List<InstalledApp> get resolvedDockApps {
    final result = <InstalledApp>[];
    final seen = <String>{};
    for (final pkg in _customization.dockPackages) {
      final hit = _installedApps
          .where((a) => a.packageNameAndroid == pkg)
          .firstOrNull;
      if (hit != null && seen.add(hit.packageNameAndroid)) {
        result.add(hit);
      }
    }
    if (result.length < 4) {
      for (final role in const ['phone', 'messages', 'browser', 'camera']) {
        final app = resolveInstalledByRole(role);
        if (app != null && seen.add(app.packageNameAndroid)) {
          result.add(app);
        }
        if (result.length >= 4) break;
      }
    }
    if (result.isEmpty) {
      return [
        for (final pkg in _customization.dockPackages)
          InstalledApp(
            name: pkg.split('.').last,
            packageNameAndroid: pkg,
            isSystemEssential: true,
          ),
      ];
    }
    return result;
  }

  List<InstalledApp> get resolvedVaultFolderApps {
    final dockSet = resolvedDockApps.map((a) => a.packageNameAndroid).toSet();
    final result = <InstalledApp>[];
    final seen = <String>{};
    for (final role in const [
      'pay',
      'clock',
      'gallery',
      'settings',
      'notes',
      'maps',
      'phone',
      'messages',
      'camera',
      'browser',
    ]) {
      final app = resolveInstalledByRole(role);
      if (app != null &&
          !dockSet.contains(app.packageNameAndroid) &&
          seen.add(app.packageNameAndroid)) {
        result.add(app);
      }
      if (result.length >= 7) break;
    }
    if (result.length < 7) {
      for (final app in _installedApps) {
        if (!dockSet.contains(app.packageNameAndroid) &&
            !isPackageMonitored(app.packageNameAndroid) &&
            seen.add(app.packageNameAndroid)) {
          result.add(app);
        }
        if (result.length >= 7) break;
      }
    }
    return result;
  }

  void reorderHomeApps(String draggedPkg, String targetPkg) {
    if (draggedPkg == targetPkg) return;
    homeGridApps; // Ensure initialized
    final fromIdx = _homeGridOrder.indexOf(draggedPkg);
    final toIdx = _homeGridOrder.indexOf(targetPkg);
    if (fromIdx == -1 || toIdx == -1) return;
    final moved = _homeGridOrder.removeAt(fromIdx);
    _homeGridOrder.insert(toIdx, moved);
    _syncRules();
    notifyListeners();
  }

  void reorderDockApps(String draggedPkg, String targetPkg) {
    if (draggedPkg == targetPkg) return;
    final current = List<String>.from(
        resolvedDockApps.map((a) => a.packageNameAndroid));
    final fromIdx = current.indexOf(draggedPkg);
    final toIdx = current.indexOf(targetPkg);
    if (fromIdx == -1 || toIdx == -1) return;
    final moved = current.removeAt(fromIdx);
    current.insert(toIdx, moved);
    _customization = _customization.copyWith(dockPackages: current);
    _syncRules();
    notifyListeners();
  }

  void removeFromHomeGrid(String packageName) {
    _pinnedEssentialPackages.remove(packageName);
    _hiddenFromHomePackages.add(packageName);
    _syncRules();
    notifyListeners();
  }

  void setDrawerViewMode(DrawerViewMode mode) {
    _drawerViewMode = mode;
    notifyListeners();
  }

  void updateQuickNote(String text) {
    _quickNote = text;
    _noteSyncTimer?.cancel();
    _noteSyncTimer = Timer(const Duration(milliseconds: 350), () {
      if (!_disposed) _syncRules();
    });
  }

  void incrementFocusCheckIn() {
    _focusCheckIns++;
    _syncRules();
    notifyListeners();
  }

  void toggleAmbientFocusAudio() {
    _isAmbientFocusAudioOn = !_isAmbientFocusAudioOn;
    notifyListeners();
  }

  void cycleAmbientTrack() {
    const tracks = ['Rain', 'Lo-Fi', 'Brown'];
    final nextIdx = (tracks.indexOf(_ambientTrack) + 1) % tracks.length;
    _ambientTrack = tracks[nextIdx];
    notifyListeners();
  }

  void startZenMode(int minutes) {
    final clamped = minutes.clamp(1, 180);
    _activeSimulatedAppId = null;
    _now = DateTime.now();
    final candidate = _now.add(Duration(minutes: clamped));
    if (_zenEndsAt == null || candidate.isAfter(_zenEndsAt!)) {
      _zenEndsAt = candidate;
    }
    if (_quickFocusEndsAt == null || candidate.isAfter(_quickFocusEndsAt!)) {
      _quickFocusEndsAt = candidate;
    }
    _syncRules();
    notifyListeners();
  }

  List<InstalledApp> get essentialApps {
    final result = _installedApps
        .where((a) =>
            _pinnedEssentialPackages.contains(a.packageNameAndroid) &&
            !isPackageMonitored(a.packageNameAndroid))
        .toList();
    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return result;
  }

  bool isPackageEssential(String packageName) =>
      _pinnedEssentialPackages.contains(packageName);

  bool isPackageMonitored(String packageName) =>
      _apps.any((a) => a.isSelected && a.packageNameAndroid == packageName);

  MonitoredApp? findMonitoredByPackage(String packageName) =>
      _apps.where((a) => a.packageNameAndroid == packageName).firstOrNull;

  bool get isQuickFocusActive =>
      _quickFocusEndsAt != null && _now.isBefore(_quickFocusEndsAt!);

  int get quickFocusRemainingSeconds {
    if (!isQuickFocusActive) return 0;
    return math.max(1, _quickFocusEndsAt!.difference(_now).inSeconds);
  }

  bool get isZenActive => _zenEndsAt != null && _now.isBefore(_zenEndsAt!);

  int get zenRemainingSeconds {
    if (!isZenActive) return 0;
    return math.max(1, _zenEndsAt!.difference(_now).inSeconds);
  }

  bool get hasActiveTimedAppLock =>
      _appLockUntil.values.any((until) => _now.isBefore(until));

  bool get hasActiveSchedule =>
      _schedules.any((s) => BudgetEngine.isScheduleActiveAt(s, _now));

  bool get anyBudgetExhausted => _groups
      .any((g) => BudgetEngine.getGroupRemainingSeconds(g, _apps) <= 0);

  /// True whenever any lock/timer is active — prevents cheating or early unlock.
  bool get isAnyLockActive =>
      isZenActive ||
      hasActiveTimedAppLock ||
      isQuickFocusActive ||
      hasActiveSchedule ||
      anyBudgetExhausted;

  BudgetSummary get budgetSummary =>
      BudgetEngine.getTotalBudgetSummary(_groups, _apps);

  bool get isEditingLocked {
    if (isZenActive || hasActiveTimedAppLock || isQuickFocusActive) return true;
    return _strictConfig.enabled &&
        _strictConfig.preventEditWhenLocked &&
        (anyBudgetExhausted || hasActiveSchedule);
  }

  int get streakDays {
    var count = 0;
    for (var i = _weeklyInsights.length - 1; i >= 0; i--) {
      if (_weeklyInsights[i].withinBudget) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  MonitoredApp? get lockedOverlayApp {
    if (_lockedOverlayAppId == null) return null;
    for (final app in _apps) {
      if (app.id == _lockedOverlayAppId) return app;
    }
    return null;
  }

  LockReason? get lockedOverlayReason {
    if (_lockedOverlayAppId == null) return null;
    return getAppLockReason(_lockedOverlayAppId!);
  }

  LockReason getAppLockReason(String appId) {
    final app = _apps.where((a) => a.id == appId).firstOrNull;
    if (app == null) return const UnlockedReason();
    return BudgetEngine.evaluateAppLockReason(
      app: app,
      groups: _groups,
      apps: _apps,
      schedules: _schedules,
      quickFocusEndsAt: _quickFocusEndsAt,
      emergencyUnlockEndsAt: _emergencyUnlockEndsAt,
      appLockUntil: _appLockUntil,
      resetHour: _strictConfig.resetHour,
      now: _now,
    );
  }

  LockReason getPackageLockReason(String packageName) {
    final app = findMonitoredByPackage(packageName);
    if (app == null) return const UnlockedReason();
    return getAppLockReason(app.id);
  }

  int getGroupRemaining(String groupId) {
    final group = _groups.where((g) => g.id == groupId).firstOrNull;
    if (group == null) return 0;
    return BudgetEngine.getGroupRemainingSeconds(group, _apps);
  }

  void toggleEssentialPin(String packageName) {
    if (_pinnedEssentialPackages.contains(packageName)) {
      _pinnedEssentialPackages.remove(packageName);
      _hiddenFromHomePackages.add(packageName);
    } else {
      _pinnedEssentialPackages.add(packageName);
      _hiddenFromHomePackages.remove(packageName);
    }
    _syncRules();
    notifyListeners();
  }

  Future<void> openAppInfo(String packageName) =>
      _bridge.openAppInfo(packageName);

  Future<void> uninstallApp(String packageName) =>
      _bridge.uninstallApp(packageName);

  Future<bool> expandNotificationShade() => _bridge.expandNotifications();

  void registerHomePressedHandler(VoidCallback? callback) =>
      _bridge.setHomePressedHandler(callback);

  void toggleAppSelection(String appId) {
    if (isEditingLocked) return;
    _apps = _apps
        .map((a) => a.id == appId ? a.copyWith(isSelected: !a.isSelected) : a)
        .toList();
    _syncRules();
    notifyListeners();
  }

  void updateGroupBudget(String groupId, int dailyLimitMinutes) {
    if (isEditingLocked) return;
    final clamped = dailyLimitMinutes.clamp(5, 240);
    for (var i = 0; i < _groups.length; i++) {
      if (_groups[i].id == groupId) {
        _groups[i] = _groups[i].copyWith(dailyLimitMinutes: clamped);
      }
    }
    _syncRules();
    notifyListeners();
  }

  void toggleSchedule(String scheduleId) {
    if (isEditingLocked) return;
    _schedules = _schedules
        .map((s) => s.id == scheduleId ? s.copyWith(enabled: !s.enabled) : s)
        .toList();
    _syncRules();
    notifyListeners();
  }

  void toggleStrictSetting({
    bool? enabled,
    bool? preventEditWhenLocked,
    bool? emergencyUnlockAllowed,
  }) {
    if (isEditingLocked) return;

    _strictConfig = _strictConfig.copyWith(
      enabled: enabled,
      preventEditWhenLocked: preventEditWhenLocked,
      emergencyUnlockAllowed: emergencyUnlockAllowed,
    );
    _syncRules();
    notifyListeners();
  }

  /// Locks a specific app with an unbreakable timer until [minutes] elapse.
  void lockAppForMinutes(String appId, int minutes) {
    final clamped = minutes.clamp(1, 720);
    _apps = _apps
        .map((a) => a.id == appId ? a.copyWith(isSelected: true) : a)
        .toList();
    if (_activeSimulatedAppId == appId) {
      _activeSimulatedAppId = null;
    }
    _now = DateTime.now();
    final candidateEnd = _now.add(Duration(minutes: clamped));
    final existing = _appLockUntil[appId];
    if (existing == null || candidateEnd.isAfter(existing)) {
      _appLockUntil[appId] = candidateEnd;
    }
    _lockedOverlayAppId = appId;
    _syncRules();
    notifyListeners();
  }

  InstalledApp resolveAlwaysAllowedApp({required bool isMessages}) {
    final roleApp =
        resolveInstalledByRole(isMessages ? 'messages' : 'phone');
    if (roleApp != null) return roleApp;
    for (final app in _installedApps) {
      final p = app.packageNameAndroid.toLowerCase();
      if (!BudgetEngine.isAlwaysAllowedEssentialPackage(p)) continue;
      final isSmsPkg = p.contains('messaging') || p.endsWith('.mms');
      if (isMessages && isSmsPkg) return app;
      if (!isMessages && !isSmsPkg) return app;
    }
    return isMessages
        ? const InstalledApp(
            name: 'Messages',
            packageNameAndroid: 'com.google.android.apps.messaging',
            isSystemEssential: true,
          )
        : const InstalledApp(
            name: 'Phone',
            packageNameAndroid: 'com.google.android.dialer',
            isSystemEssential: true,
          );
  }

  /// Locks any app from the Launcher App Drawer, creating a monitored entry if needed.
  void lockInstalledAppForMinutes(InstalledApp installed, int minutes) {
    if (BudgetEngine.isAlwaysAllowedEssentialPackage(
        installed.packageNameAndroid)) {
      return;
    }
    var existing = findMonitoredByPackage(installed.packageNameAndroid);
    if (existing == null) {
      final createdId = installed.packageNameAndroid.replaceAll('.', '_');
      existing = MonitoredApp(
        id: createdId,
        name: installed.name,
        packageNameAndroid: installed.packageNameAndroid,
        bundleIdIos: installed.packageNameAndroid,
        category: AppCategory.social,
        groupId: 'social-scroll',
        usedMinutesToday: 0,
        usedSecondsRemainder: 0,
        opensToday: 0,
        isSelected: true,
      );
      _apps = [..._apps, existing];
    }
    _pinnedEssentialPackages.remove(installed.packageNameAndroid);
    lockAppForMinutes(existing.id, minutes);
  }

  /// Launches an installed app from the Launcher, blocking it if locked.
  Future<void> launchFromLauncher(InstalledApp installed) async {
    final monitored = findMonitoredByPackage(installed.packageNameAndroid);
    if (monitored != null) {
      final reason = getAppLockReason(monitored.id);
      if (reason.isLocked) {
        _lockedOverlayAppId = monitored.id;
        notifyListeners();
        return;
      }
      if (_permissions.isNativeBridgeAvailable) {
        _apps = _apps
            .map((a) =>
                a.id == monitored.id ? a.copyWith(opensToday: a.opensToday + 1) : a)
            .toList();
        await _bridge.launchApp(installed.packageNameAndroid);
        _syncRules();
        notifyListeners();
        return;
      }
      startSimulatedSession(monitored.id);
      return;
    }

    if (_permissions.isNativeBridgeAvailable) {
      await _bridge.launchApp(installed.packageNameAndroid);
    } else {
      _activeSimulatedAppId = null;
      _launchNoticeTimer?.cancel();
      _lastLaunchNotice =
          'Opened ${installed.name} (Essential app — always allowed)';
      _launchNoticeTimer = Timer(const Duration(milliseconds: 2600), () {
        if (_disposed) return;
        _lastLaunchNotice = null;
        notifyListeners();
      });
      notifyListeners();
    }
  }

  void clearLaunchNotice() {
    _launchNoticeTimer?.cancel();
    _lastLaunchNotice = null;
    notifyListeners();
  }

  void startQuickFocus(int minutes) {
    _activeSimulatedAppId = null;
    _now = DateTime.now();
    final candidateEnd = _now.add(Duration(minutes: minutes));
    if (_quickFocusEndsAt == null || candidateEnd.isAfter(_quickFocusEndsAt!)) {
      _quickFocusEndsAt = candidateEnd;
    }
    _syncRules();
    notifyListeners();
  }

  /// Unbreakable: once Quick Focus starts, it cannot be stopped until time expires.
  void stopQuickFocus() {
    if (isQuickFocusActive) return;
    _quickFocusEndsAt = null;
    _syncRules();
    notifyListeners();
  }

  void startSimulatedSession(String appId) {
    final reason = getAppLockReason(appId);
    if (reason.isLocked) {
      _lockedOverlayAppId = appId;
      notifyListeners();
      return;
    }
    _apps = _apps
        .map((a) => a.id == appId ? a.copyWith(opensToday: a.opensToday + 1) : a)
        .toList();
    _activeSimulatedAppId = appId;
    notifyListeners();
  }

  void stopSimulatedSession() {
    _activeSimulatedAppId = null;
    notifyListeners();
  }

  void consumeAppSeconds(String appId, int seconds) {
    _apps = _apps.map((app) {
      if (app.id != appId) return app;
      final nextSecs = app.usedSecondsRemainder + seconds;
      final addedMins = nextSecs ~/ 60;
      return app.copyWith(
        usedMinutesToday: app.usedMinutesToday + addedMins,
        usedSecondsRemainder: nextSecs % 60,
      );
    }).toList();

    if (_activeSimulatedAppId == appId && getAppLockReason(appId).isLocked) {
      _activeSimulatedAppId = null;
      _lockedOverlayAppId = appId;
    }
    _syncRules();
    notifyListeners();
  }

  void activateEmergencyUnlock() {
    if (!_strictConfig.emergencyUnlockAllowed ||
        _strictConfig.emergencyUsedToday ||
        hasActiveTimedAppLock ||
        isQuickFocusActive ||
        hasActiveSchedule) {
      return;
    }
    _strictConfig = _strictConfig.copyWith(emergencyUsedToday: true);
    _emergencyUnlockEndsAt = DateTime.now().add(const Duration(minutes: 3));
    _lockedOverlayAppId = null;
    _now = DateTime.now();
    notifyListeners();
  }

  void dismissLockedOverlay() {
    _lockedOverlayAppId = null;
    notifyListeners();
  }

  /// Blocked whenever any lock/timer is active so users cannot reset to bypass.
  void resetDemoDay() {
    if (isAnyLockActive) return;
    _activeSimulatedAppId = null;
    _lockedOverlayAppId = null;
    _quickFocusEndsAt = null;
    _emergencyUnlockEndsAt = null;
    _appLockUntil.clear();
    _strictConfig = _strictConfig.copyWith(emergencyUsedToday: false);
    _apps = _apps
        .map((a) => a.copyWith(
              usedMinutesToday: 0,
              usedSecondsRemainder: 0,
              opensToday: 0,
            ))
        .toList();
    _syncRules();
    notifyListeners();
  }

  Future<void> refreshPermissions() => _refreshPermissions();

  Future<bool> requestNativePermission(BlockerPermissionKind kind) async {
    final ok = await _bridge.requestPermission(kind);
    await _refreshPermissions();
    return ok;
  }

  Future<bool> openIosFamilyActivityPicker() =>
      _bridge.openIosFamilyActivityPicker();

  void _onTick() {
    final prevMinute = _now.minute;
    final prevHour = _now.hour;
    final hadLockCountdown = _quickFocusEndsAt != null ||
        _zenEndsAt != null ||
        _emergencyUnlockEndsAt != null ||
        _appLockUntil.isNotEmpty;

    _now = DateTime.now();
    _tickCount++;

    if (_quickFocusEndsAt != null && !_now.isBefore(_quickFocusEndsAt!)) {
      _quickFocusEndsAt = null;
    }
    if (_zenEndsAt != null && !_now.isBefore(_zenEndsAt!)) {
      _zenEndsAt = null;
    }
    if (_emergencyUnlockEndsAt != null &&
        !_now.isBefore(_emergencyUnlockEndsAt!)) {
      _emergencyUnlockEndsAt = null;
    }
    _appLockUntil.removeWhere((_, until) => !_now.isBefore(until));

    if (_permissions.usageAccessGranted && _tickCount % 15 == 0) {
      _syncNativeUsageStats();
    }

    if (_activeSimulatedAppId != null) {
      consumeAppSeconds(_activeSimulatedAppId!, 15);
      return;
    }

    final minuteChanged = _now.minute != prevMinute || _now.hour != prevHour;
    if (minuteChanged || hadLockCountdown) {
      notifyListeners();
    }
  }

  Future<void> _syncNativeUsageStats() async {
    final resetHour = _strictConfig.resetHour;
    var since = DateTime(_now.year, _now.month, _now.day, resetHour);
    if (since.isAfter(_now)) {
      since = since.subtract(const Duration(days: 1));
    }
    final pkgs = _apps.map((a) => a.packageNameAndroid).toList();
    final usageMap = await _bridge.getTodayUsageSeconds(
      packageNames: pkgs,
      sinceEpochMs: since.millisecondsSinceEpoch,
    );
    if (_disposed || usageMap == null || usageMap.isEmpty) return;

    var changed = false;
    _apps = _apps.map((app) {
      final totalSecs = usageMap[app.packageNameAndroid];
      if (totalSecs == null) return app;
      final currentSecs = BudgetEngine.getAppTotalUsedSeconds(app);
      if (totalSecs <= currentSecs) return app;
      changed = true;
      return app.copyWith(
        usedMinutesToday: totalSecs ~/ 60,
        usedSecondsRemainder: totalSecs % 60,
      );
    }).toList();

    if (changed) {
      _syncRules();
      notifyListeners();
    }
  }

  Future<void> _initNativeState() async {
    await _restorePersistedRules();
    await _refreshPermissions();
    final results = await Future.wait([
      _bridge.getInstalledApps(),
      _bridge.getSystemRolePackages(),
    ]);
    if (_disposed) return;
    final nativeApps = results[0] as List<InstalledApp>?;
    final roles = results[1] as Map<String, String>?;
    if (roles != null && roles.isNotEmpty) {
      _systemRolePackages = roles;
    }
    if (nativeApps != null && nativeApps.isNotEmpty) {
      _installedApps = nativeApps;
      _reconcileDockWithInstalledApps();
    }
    notifyListeners();
  }

  void _reconcileDockWithInstalledApps() {
    final installedSet =
        _installedApps.map((a) => a.packageNameAndroid).toSet();
    final currentDock = _customization.dockPackages;
    final validCount = currentDock.where(installedSet.contains).length;
    if (validCount == currentDock.length && validCount >= 2) return;

    final rebuilt = <String>[
      for (final pkg in currentDock)
        if (installedSet.contains(pkg)) pkg,
    ];
    for (final role in const ['phone', 'messages', 'browser', 'camera']) {
      if (rebuilt.length >= 4) break;
      final roleApp = resolveInstalledByRole(role);
      if (roleApp != null && !rebuilt.contains(roleApp.packageNameAndroid)) {
        rebuilt.add(roleApp.packageNameAndroid);
      }
    }
    if (rebuilt.isNotEmpty) {
      _customization = _customization.copyWith(dockPackages: rebuilt);
    }
  }

  Future<void> _restorePersistedRules() async {
    final raw = await _bridge.loadSavedRules();
    if (_disposed || raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['hasCompletedOnboarding'] == true) {
        _hasCompletedOnboarding = true;
      }
      final wp = decoded['wallpaperStyle']?.toString();
      if (wp != null) {
        for (final style in WallpaperStyle.values) {
          if (style.name == wp) {
            _wallpaperStyle = style;
            break;
          }
        }
      }
      final op = decoded['osPreset']?.toString();
      if (op != null) {
        for (final preset in OsLauncherPreset.values) {
          if (preset.name == op) {
            _osPreset = preset;
            break;
          }
        }
      }
      final customRaw = decoded['customization'];
      if (customRaw is Map) {
        _customization = LauncherCustomization.fromJson(customRaw);
      }
      final savedPins = decoded['pinnedEssentialPackages'];
      if (savedPins is List) {
        _pinnedEssentialPackages
          ..clear()
          ..addAll(savedPins.map((e) => e.toString()));
      }
      final savedOrder = decoded['homeGridOrder'];
      if (savedOrder is List) {
        _homeGridOrder
          ..clear()
          ..addAll(savedOrder.map((e) => e.toString()));
      }
      final qfMs = decoded['quickFocusEndsAtMs'];
      if (qfMs is int) {
        final qfEnd = DateTime.fromMillisecondsSinceEpoch(qfMs);
        if (_now.isBefore(qfEnd)) {
          _quickFocusEndsAt = qfEnd;
        }
      }
      final zenMs = decoded['zenEndsAtMs'];
      if (zenMs is int) {
        final zenEnd = DateTime.fromMillisecondsSinceEpoch(zenMs);
        if (_now.isBefore(zenEnd)) {
          _zenEndsAt = zenEnd;
        }
      }
      if (decoded['quickNote'] is String) {
        _quickNote = decoded['quickNote'] as String;
      }
      if (decoded['focusCheckIns'] is int) {
        _focusCheckIns = decoded['focusCheckIns'] as int;
      }
      final lockMap = decoded['appLockUntilMs'];
      if (lockMap is Map) {
        for (final entry in lockMap.entries) {
          final ms = entry.value;
          if (ms is int) {
            final dt = DateTime.fromMillisecondsSinceEpoch(ms);
            if (_now.isBefore(dt)) {
              _appLockUntil[entry.key.toString()] = dt;
            }
          }
        }
      }
      final savedGroups = decoded['groups'];
      if (savedGroups is List) {
        for (final g in savedGroups.whereType<Map>()) {
          final id = g['id']?.toString();
          final limit = g['dailyLimitMinutes'];
          if (id != null && limit is int) {
            for (var i = 0; i < _groups.length; i++) {
              if (_groups[i].id == id) {
                _groups[i] = _groups[i].copyWith(dailyLimitMinutes: limit);
              }
            }
          }
        }
      }
      final savedApps = decoded['apps'];
      if (savedApps is List) {
        final byId = <String, Map>{};
        for (final item in savedApps.whereType<Map>()) {
          final id = item['id']?.toString();
          if (id != null) byId[id] = item;
        }
        final restored = _apps.map((a) {
          final s = byId.remove(a.id);
          if (s == null) return a;
          return a.copyWith(
            isSelected:
                s['isSelected'] is bool ? s['isSelected'] as bool : a.isSelected,
            usedMinutesToday: s['usedMinutesToday'] is int
                ? s['usedMinutesToday'] as int
                : a.usedMinutesToday,
            usedSecondsRemainder: s['usedSecondsRemainder'] is int
                ? s['usedSecondsRemainder'] as int
                : a.usedSecondsRemainder,
            opensToday:
                s['opensToday'] is int ? s['opensToday'] as int : a.opensToday,
          );
        }).toList();
        for (final extra in byId.values) {
          final pkg = extra['packageNameAndroid']?.toString() ?? '';
          final name = extra['name']?.toString() ?? '';
          if (pkg.isEmpty || name.isEmpty) continue;
          restored.add(
            MonitoredApp(
              id: extra['id'].toString(),
              name: name,
              packageNameAndroid: pkg,
              bundleIdIos: pkg,
              category: AppCategory.social,
              groupId: extra['groupId']?.toString() ?? 'social-scroll',
              usedMinutesToday: extra['usedMinutesToday'] is int
                  ? extra['usedMinutesToday'] as int
                  : 0,
              usedSecondsRemainder: extra['usedSecondsRemainder'] is int
                  ? extra['usedSecondsRemainder'] as int
                  : 0,
              opensToday:
                  extra['opensToday'] is int ? extra['opensToday'] as int : 0,
              isSelected: extra['isSelected'] == true,
            ),
          );
        }
        _apps = restored;
      }
      notifyListeners();
    } catch (_) {
      // Ignore malformed persisted payload safely.
    }
  }

  Future<void> _refreshPermissions() async {
    final next = await _bridge.getPermissionStatus();
    if (_disposed) return;
    _permissions = next;
    notifyListeners();
  }

  Future<void> _syncRules() async {
    await _bridge.syncBlockingRules(
      apps: _apps,
      groups: _groups,
      schedules: _schedules,
      strictEnabled: _strictConfig.enabled,
      hasCompletedOnboarding: _hasCompletedOnboarding,
      wallpaperStyle: _wallpaperStyle.name,
      osPreset: _osPreset.name,
      pinnedEssentialPackages: _pinnedEssentialPackages.toList(),
      homeGridOrder: _homeGridOrder.toList(),
      quickNote: _quickNote,
      focusCheckIns: _focusCheckIns,
      appLockUntil: _appLockUntil,
      quickFocusEndsAt: _quickFocusEndsAt,
      zenEndsAt: _zenEndsAt,
      customization: _customization.toJson(),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _launchNoticeTimer?.cancel();
    _noteSyncTimer?.cancel();
    super.dispose();
  }
}
