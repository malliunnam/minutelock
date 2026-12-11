import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/atomic_widgets_row.dart';
import '../widgets/dynamic_fluid_island.dart';
import '../widgets/launcher_guide_sheet.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/lock_duration_sheet.dart';
import '../widgets/oxygen_shelf_sheet.dart';
import '../widgets/tactile_app_tile.dart';

/// Flagship Hybrid Launcher Home inspired by OxygenOS, iOS, ColorOS, and OriginOS.
class LauncherHomeScreen extends StatelessWidget {
  const LauncherHomeScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    required this.onOpenSettings,
    required this.onOpenWallpaperPicker,
    this.onJumpHorizontalPage,
    this.onOpenControlCenter,
    this.onOpenZenStudio,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenWallpaperPicker;
  final ValueChanged<int>? onJumpHorizontalPage;
  final VoidCallback? onOpenControlCenter;
  final VoidCallback? onOpenZenStudio;

  @override
  Widget build(BuildContext context) {
    final cfg = controller.customization;
    final accent = cfg.accentTheme.color;
    final now = controller.now;
    final displayHour = cfg.use24HourClock
        ? now.hour
        : (now.hour % 12 == 0 ? 12 : now.hour % 12);
    final timeStr =
        '${displayHour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dateStr =
        '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    final summary = controller.budgetSummary;
    final isQuickFocusActive = controller.isQuickFocusActive;
    final isExhausted = summary.totalRemainingSeconds <= 0;
    final gaugeColor = (isQuickFocusActive || isExhausted)
        ? AppColors.crimson
        : accent;

    final dockApps = controller.resolvedDockApps;

    final homeApps = controller.homeGridApps;
    final isEditMode = controller.isEditHomeMode;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: onOpenWallpaperPicker,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Real OS Top Status Bar + Dead-Center iOS Dynamic Island / Fluid Cloud
            DynamicFluidIsland(
              controller: controller,
              onOpenShelf: () => showOxygenShelfSheet(
                context,
                controller: controller,
                onOpenSettings: onOpenSettings,
              ),
              onStartZen: () => onOpenZenStudio != null
                  ? onOpenZenStudio!()
                  : controller.startZenMode(25),
              onOpenSettings: onOpenSettings,
              onOpenControlCenter: onOpenControlCenter,
              onDropPackage: (pkg) {
                final app = controller.installedApps
                    .where((a) => a.packageNameAndroid == pkg)
                    .firstOrNull;
                if (app == null) return;
                final isMonitored = controller.isPackageMonitored(pkg);
                final isLocked =
                    controller.getPackageLockReason(pkg).isLocked;
                _showAppOptionsSheet(
                  context,
                  installed: app,
                  isMonitored: isMonitored,
                  isLocked: isLocked,
                );
              },
            ),

            if (controller.permissions.isNativeBridgeAvailable &&
                !controller.permissions.isDefaultLauncher)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => controller.requestNativePermission(
                      BlockerPermissionKind.launcher),
                  child: const Text(
                    'Set Default Launcher',
                    style: TextStyle(
                      color: AppColors.emerald,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: AppSpacing.sm),

            // Sculptural Hero Clock (OxygenOS Red-1 / OriginOS / iOS Glass) + Focus Dial
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeroOsClock(
                        timeStr: timeStr,
                        preset: controller.osPreset,
                        clockStyle: cfg.clockStyle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cfg.use24HourClock
                            ? '$dateStr  •  ${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left'
                            : '$dateStr • ${now.hour >= 12 ? 'PM' : 'AM'} • ${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isEditMode)
                        GestureDetector(
                          onTap: () => controller.setEditHomeMode(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Done Editing',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else if (onOpenControlCenter != null)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            GestureDetector(
                              onTap: onOpenControlCenter,
                              child: LiquidGlassSurface(
                                borderRadius: 999,
                                enableBlur: false,
                                baseOpacity: (0.11 * cfg.glassIntensity)
                                    .clamp(0.06, 0.22),
                                highlightOpacity: 0.36,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.tune_rounded,
                                        size: 11.5, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Control',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: onOpenWallpaperPicker,
                              child: Tooltip(
                                message: 'Customize Launcher',
                                child: LiquidGlassSurface(
                                  borderRadius: 999,
                                  enableBlur: false,
                                  baseOpacity: (0.11 * cfg.glassIntensity)
                                      .clamp(0.06, 0.22),
                                  highlightOpacity: 0.36,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 5),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.palette_outlined,
                                          size: 11.5, color: accent),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'Theme',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => showLauncherGuideSheet(
                                context,
                                onOpenShelf: () =>
                                    onJumpHorizontalPage?.call(0),
                                onOpenLibrary: () =>
                                    onJumpHorizontalPage?.call(2),
                                onOpenDrawer: onOpenDrawer,
                                onOpenControlCenter: onOpenControlCenter!,
                                onOpenZenStudio: onOpenZenStudio ??
                                    () => controller.startZenMode(25),
                                onStartRearrange: () =>
                                    controller.setEditHomeMode(true),
                              ),
                              child: LiquidGlassSurface(
                                borderRadius: 999,
                                enableBlur: false,
                                baseOpacity: (0.11 * cfg.glassIntensity)
                                    .clamp(0.06, 0.22),
                                highlightOpacity: 0.36,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.help_outline_rounded,
                                        size: 11.5, color: accent),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Guide',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (cfg.showBudgetGauge)
                  GestureDetector(
                  onTap: () => _showQuickFocusSheet(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              gaugeColor.withValues(alpha: 0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: MiniBudgetGauge(
                          percentRemaining: summary.percentRemaining,
                          centerText: summary.totalRemainingSeconds >= 60
                              ? '${(summary.totalRemainingSeconds / 60).ceil()}m'
                              : '${summary.totalRemainingSeconds}s',
                          subText: '${summary.percentRemaining}%',
                          accentColor: gaugeColor,
                          size: 62,
                          strokeWidth: 4.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isQuickFocusActive ? 'Locked' : 'Focus',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.68),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            // ColorOS 2x2 Large Vault Folder + OriginOS Atomic Focus/Zen Widget
            if (cfg.showWidgetsRow) ...[
              AtomicWidgetsRow(
                controller: controller,
                onOpenDrawer: onOpenDrawer,
                onOpenZenStudio: onOpenZenStudio,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],

            // Tactile Customizable Home Screen Icon Grid (auto-fits phone screen height)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final rowHeight =
                      (cfg.showHomeLabels ? cfg.iconSize.px + 34 : cfg.iconSize.px + 18)
                          .clamp(56.0, 120.0);
                  final fittingRows =
                      (constraints.maxHeight / rowHeight).floor().clamp(2, 4);
                  final visibleApps = homeApps
                      .take(cfg.gridColumns * fittingRows)
                      .toList();

                  return Align(
                    alignment: Alignment.topCenter,
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cfg.gridColumns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: cfg.gridColumns >= 5 ? 8 : 12,
                        childAspectRatio: cfg.gridColumns >= 5
                            ? 0.78
                            : cfg.showHomeLabels
                                ? 0.90
                                : 1.05,
                      ),
                      itemCount: visibleApps.length,
                      itemBuilder: (context, index) {
                        final app = visibleApps[index];
                    final reason =
                        controller.getPackageLockReason(app.packageNameAndroid);
                    final isLocked = reason.isLocked;
                    final isMonitored =
                        controller.isPackageMonitored(app.packageNameAndroid);
                    final isSimulating = isMonitored &&
                        controller.activeSimulatedAppId ==
                            controller
                                .findMonitoredByPackage(app.packageNameAndroid)
                                ?.id;

                    final effectiveIconSize = cfg.gridColumns >= 5 &&
                            cfg.iconSize == LauncherIconSize.large
                        ? 50.0
                        : cfg.iconSize.px;

                    final tile = TactileAppTile(
                      app: app,
                      iconSize: effectiveIconSize,
                      showLabel: cfg.showHomeLabels,
                      iconShape: cfg.iconShape,
                      isLocked: isLocked,
                      isSimulating: isSimulating,
                      remainingSeconds: reason.remainingSeconds,
                      onTap: () {
                        if (isEditMode) {
                          controller.setEditHomeMode(false);
                          return;
                        }
                        if (isSimulating) {
                          controller.stopSimulatedSession();
                        } else {
                          controller.launchFromLauncher(app);
                        }
                      },
                    );

                    return _ReorderableLauncherTile(
                      key: ValueKey('home-${app.packageNameAndroid}'),
                      packageName: app.packageNameAndroid,
                      app: app,
                      iconShape: cfg.iconShape,
                      iconSize: effectiveIconSize,
                      isEditMode: isEditMode,
                      jiggleEven: index.isEven,
                      onAcceptDrop: (draggedPkg) => controller.reorderHomeApps(
                          draggedPkg, app.packageNameAndroid),
                      onLongPressMenu: () => _showAppOptionsSheet(
                        context,
                        installed: app,
                        isMonitored: isMonitored,
                        isLocked: isLocked,
                      ),
                      onRemoveInEdit: () =>
                          controller.removeFromHomeGrid(app.packageNameAndroid),
                      child: tile,
                    );
                  },
                ),
                  );
                },
              ),
            ),

            const SizedBox(height: 6),

            // Clean Flagship Page Indicator Dots + Search Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => onJumpHorizontalPage?.call(0),
                  child: Tooltip(
                    message: 'Focus Shelf',
                    child: Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.42),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 18,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                GestureDetector(
                  onTap: () => onJumpHorizontalPage?.call(2),
                  child: Tooltip(
                    message: 'App Library',
                    child: Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.42),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Center(
              child: GestureDetector(
                onTap: onOpenDrawer,
                child: LiquidGlassSurface(
                  borderRadius: 999,
                  enableBlur: false,
                  baseOpacity: (0.11 * cfg.glassIntensity).clamp(0.06, 0.24),
                  highlightOpacity: 0.38,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'All Apps',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 15,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Signature Deep-Blur Floating iOS Liquid Glass Dock (Customizable Apps)
            if (cfg.showDockBar)
              RepaintBoundary(
                child: LiquidGlassSurface(
                  borderRadius: 30,
                  enableBlur: false,
                  baseOpacity: (0.12 * cfg.glassIntensity).clamp(0.06, 0.24),
                highlightOpacity: 0.48,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < dockApps.length; i++)
                      _ReorderableLauncherTile(
                        key: ValueKey('dock-${dockApps[i].packageNameAndroid}'),
                        packageName: dockApps[i].packageNameAndroid,
                        app: dockApps[i],
                        iconShape: cfg.iconShape,
                        iconSize: dockApps.length >= 5 ? 42 : 48,
                        isEditMode: isEditMode,
                        jiggleEven: i.isEven,
                        onAcceptDrop: (draggedPkg) => controller.reorderDockApps(
                            draggedPkg, dockApps[i].packageNameAndroid),
                        onLongPressMenu: () => _showAppOptionsSheet(
                          context,
                          installed: dockApps[i],
                          isMonitored: controller
                              .isPackageMonitored(dockApps[i].packageNameAndroid),
                          isLocked: controller
                              .getPackageLockReason(
                                  dockApps[i].packageNameAndroid)
                              .isLocked,
                        ),
                        child: TactileAppTile(
                          app: dockApps[i],
                          iconSize: dockApps.length >= 5 ? 42 : 48,
                          showLabel: false,
                          iconShape: cfg.iconShape,
                          isLocked: controller
                              .getPackageLockReason(
                                  dockApps[i].packageNameAndroid)
                              .isLocked,
                          onTap: () {
                            if (isEditMode) {
                              controller.setEditHomeMode(false);
                              return;
                            }
                            controller.launchFromLauncher(dockApps[i]);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // System Home Pill Indicator
            Center(
              child: Container(
                width: 96,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.32),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickFocusSheet(BuildContext context) {
    showFrostedGlassBottomSheet<void>(
      context,
      accentColor: AppColors.crimson,
      builder: (sheetCtx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Deep Focus Lock',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              controller.isQuickFocusActive
                  ? 'Active (${BudgetEngine.formatDurationHms(controller.quickFocusRemainingSeconds)} left). Cannot be cancelled early.'
                  : 'Lock all guarded apps immediately. Once started, cannot be unlocked until timer ends.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final mins in const [25, 45, 90])
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.crimson,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      controller.startQuickFocus(mins);
                    },
                    child: Text(
                      controller.isQuickFocusActive
                          ? '+${mins}m'
                          : '${mins}m Lock',
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showAppOptionsSheet(
    BuildContext context, {
    required InstalledApp installed,
    required bool isMonitored,
    required bool isLocked,
  }) {
    final isEssential =
        controller.isPackageEssential(installed.packageNameAndroid);
    final isAlwaysAllowed = BudgetEngine.isAlwaysAllowedEssentialPackage(
        installed.packageNameAndroid);

    showFrostedGlassBottomSheet<void>(
      context,
      accentColor: isAlwaysAllowed ? AppColors.emerald : Colors.white,
      builder: (sheetCtx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppBadge(
                  appName: installed.name,
                  packageName: installed.packageNameAndroid,
                  iconBytes: installed.iconBytes,
                  isLocked: isLocked,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Text(
                  installed.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isAlwaysAllowed)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.verified_user_outlined,
                    color: AppColors.emerald),
                title: Text('Always Allowed in Every Mode'),
                subtitle: Text(
                    'Phone calls & text messages can never be blocked.'),
              )
            else if (!isLocked)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.lock_outline, color: AppColors.crimson),
                title: const Text('Lock App Strictly (Zero Bypass)'),
                subtitle: const Text('Cannot unlock until timer ends'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  showLockDurationSheet(
                    context,
                    appName: installed.name,
                    onLockMinutes: (mins) =>
                        controller.lockInstalledAppForMinutes(
                      installed,
                      mins,
                    ),
                  );
                },
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                isEssential ? Icons.push_pin : Icons.push_pin_outlined,
                color: AppColors.textSecondary,
              ),
              title: Text(isEssential ? 'Unpin from Home' : 'Pin to Home'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                controller.toggleEssentialPin(installed.packageNameAndroid);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                controller.activeDockPackages
                        .contains(installed.packageNameAndroid)
                    ? Icons.dock_rounded
                    : Icons.add_to_home_screen_rounded,
                color: AppColors.emerald,
              ),
              title: Text(
                controller.activeDockPackages
                        .contains(installed.packageNameAndroid)
                    ? 'Remove from Bottom Dock'
                    : 'Pin to Bottom Dock',
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                controller.toggleDockApp(installed.packageNameAndroid);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.open_with_rounded,
                  color: AppColors.textSecondary),
              title: const Text('Move / Rearrange Home Icons'),
              subtitle: const Text('Drag & drop icons anywhere on Home'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                controller.setEditHomeMode(true);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.palette_outlined,
                  color: AppColors.textSecondary),
              title: const Text('Customize Launcher Style & Grid'),
              subtitle: const Text('Clock, icon size/shape, grid, dock & glass'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                onOpenWallpaperPicker();
              },
            ),
            if (controller.permissions.isNativeBridgeAvailable) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline_rounded,
                    color: AppColors.textSecondary),
                title: const Text('App Info'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  controller.openAppInfo(installed.packageNameAndroid);
                },
              ),
              if (!isAlwaysAllowed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.crimson),
                  title: const Text('Uninstall App'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    controller.uninstallApp(installed.packageNameAndroid);
                  },
                ),
            ],
          ],
        );
      },
    );
  }
}

class _HeroOsClock extends StatelessWidget {
  const _HeroOsClock({
    required this.timeStr,
    required this.preset,
    required this.clockStyle,
  });

  final String timeStr;
  final OsLauncherPreset preset;
  final LauncherClockStyle clockStyle;

  @override
  Widget build(BuildContext context) {
    final useOnePlusRedOne = switch (clockStyle) {
      LauncherClockStyle.osAuto =>
        preset == OsLauncherPreset.oxygenOs || preset == OsLauncherPreset.hybrid,
      LauncherClockStyle.redAccent => true,
      LauncherClockStyle.editorial || LauncherClockStyle.boldSans => false,
    };
    final useBold = switch (clockStyle) {
      LauncherClockStyle.osAuto => preset == OsLauncherPreset.originOs,
      LauncherClockStyle.boldSans => true,
      LauncherClockStyle.redAccent || LauncherClockStyle.editorial => false,
    };

    final baseStyle = TextStyle(
      color: Colors.white,
      fontSize: 54,
      fontWeight: useBold ? FontWeight.w600 : FontWeight.w200,
      letterSpacing: useBold ? -1.8 : -2.4,
      height: 0.92,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.45),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );

    if (!useOnePlusRedOne) {
      return Text(timeStr, style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          for (final ch in timeStr.split(''))
            TextSpan(
              text: ch,
              style: ch == '1'
                  ? baseStyle.copyWith(color: const Color(0xFFEB0028))
                  : null,
            ),
        ],
      ),
    );
  }
}

/// Supports both anytime Hold-to-Drag reordering and 0ms Edit Mode dragging.
class _ReorderableLauncherTile extends StatefulWidget {
  const _ReorderableLauncherTile({
    super.key,
    required this.packageName,
    required this.app,
    required this.iconShape,
    required this.iconSize,
    required this.isEditMode,
    required this.jiggleEven,
    required this.onAcceptDrop,
    required this.onLongPressMenu,
    required this.child,
    this.onRemoveInEdit,
  });

  final String packageName;
  final InstalledApp app;
  final LauncherIconShape iconShape;
  final double iconSize;
  final bool isEditMode;
  final bool jiggleEven;
  final ValueChanged<String> onAcceptDrop;
  final VoidCallback onLongPressMenu;
  final VoidCallback? onRemoveInEdit;
  final Widget child;

  @override
  State<_ReorderableLauncherTile> createState() =>
      _ReorderableLauncherTileState();
}

class _ReorderableLauncherTileState extends State<_ReorderableLauncherTile> {
  Offset? _downPos;
  double _maxDragDelta = 0.0;

  @override
  Widget build(BuildContext context) {
    final feedbackWidget = Material(
      color: Colors.transparent,
      child: Transform.translate(
        offset: Offset(-widget.iconSize / 2, -widget.iconSize / 2),
        child: Transform.scale(
          scale: 1.15,
          child: AppBadge(
            appName: widget.app.name,
            packageName: widget.app.packageNameAndroid,
            iconBytes: widget.app.iconBytes,
            size: widget.iconSize,
            iconShape: widget.iconShape,
          ),
        ),
      ),
    );

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => details.data != widget.packageName,
      onAcceptWithDetails: (details) => widget.onAcceptDrop(details.data),
      builder: (ctx, candidateData, _) {
        final isHoverTarget = candidateData.isNotEmpty;
        final framed = AnimatedScale(
          scale: isHoverTarget ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: DecoratedBox(
            decoration: isHoverTarget
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.emerald.withValues(alpha: 0.75),
                      width: 1.5,
                    ),
                  )
                : const BoxDecoration(),
            child: widget.child,
          ),
        );

        final draggableChild = widget.isEditMode
            ? Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Draggable<String>(
                    data: widget.packageName,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: feedbackWidget,
                    childWhenDragging: Opacity(opacity: 0.25, child: framed),
                    child: AnimatedRotation(
                      turns: widget.jiggleEven ? -0.012 : 0.012,
                      duration: const Duration(milliseconds: 180),
                      child: framed,
                    ),
                  ),
                  if (widget.onRemoveInEdit != null)
                    Positioned(
                      top: -2,
                      right: 6,
                      child: GestureDetector(
                        onTap: widget.onRemoveInEdit,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.remove_rounded,
                              size: 13, color: Colors.black),
                        ),
                      ),
                    ),
                ],
              )
            : Listener(
                onPointerDown: (e) {
                  _downPos = e.position;
                  _maxDragDelta = 0.0;
                },
                child: LongPressDraggable<String>(
                  data: widget.packageName,
                  delay: const Duration(milliseconds: 240),
                  dragAnchorStrategy: pointerDragAnchorStrategy,
                  onDragStarted: () => _maxDragDelta = 0.0,
                  onDragUpdate: (details) {
                    if (_downPos != null) {
                      _maxDragDelta = math.max(
                        _maxDragDelta,
                        (details.globalPosition - _downPos!).distance,
                      );
                    }
                  },
                  onDragEnd: (details) {
                    if (!details.wasAccepted && _maxDragDelta < 14.0) {
                      widget.onLongPressMenu();
                    }
                  },
                  feedback: feedbackWidget,
                  childWhenDragging: Opacity(opacity: 0.25, child: framed),
                  child: framed,
                ),
              );

        return draggableChild;
      },
    );
  }
}
