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
    final now = controller.now;
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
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
        : AppColors.emerald;

    const dockPackages = MinuteLockController.dockPackages;

    final dockApps = [
      for (final pkg in dockPackages)
        controller.installedApps
                .where((a) => a.packageNameAndroid == pkg)
                .firstOrNull ??
            InstalledApp(
              name: pkg.split('.').last,
              packageNameAndroid: pkg,
              isSystemEssential: true,
            ),
    ];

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
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          LiquidGlassSurface(
                            borderRadius: 999,
                            blurSigma: 14,
                            baseOpacity: 0.08,
                            highlightOpacity: 0.30,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            child: Text(
                              '$dateStr  •  ${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isEditMode)
                            GestureDetector(
                              onTap: () => controller.setEditHomeMode(false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 4),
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
                          else if (onOpenControlCenter != null) ...[
                            GestureDetector(
                              onTap: onOpenControlCenter,
                              child: LiquidGlassSurface(
                                borderRadius: 999,
                                blurSigma: 14,
                                baseOpacity: 0.10,
                                highlightOpacity: 0.36,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.tune_rounded,
                                        size: 11, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Control',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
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
                                blurSigma: 14,
                                baseOpacity: 0.10,
                                highlightOpacity: 0.36,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.help_outline_rounded,
                                        size: 11, color: Color(0xFF6EE7B7)),
                                    SizedBox(width: 4),
                                    Text(
                                      'Guide',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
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
                          centerText: BudgetEngine.formatMinutesSeconds(
                              summary.totalRemainingSeconds),
                          subText: '${summary.percentRemaining}%',
                          accentColor: gaugeColor,
                          size: 62,
                          strokeWidth: 4.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isQuickFocusActive ? 'Locked' : 'Tap: Focus',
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
            AtomicWidgetsRow(
              controller: controller,
              onOpenDrawer: onOpenDrawer,
            ),

            const SizedBox(height: AppSpacing.sm),

            // Tactile 4-Column Home Screen Icon Grid (Never intercepts PageView vertical swipes)
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.90,
                  ),
                  itemCount: homeApps.length,
                  itemBuilder: (context, index) {
                    final app = homeApps[index];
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

                    final tile = TactileAppTile(
                      app: app,
                      iconSize: 52,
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
                      onLongPress: () => _showAppOptionsSheet(
                        context,
                        installed: app,
                        isMonitored: isMonitored,
                        isLocked: isLocked,
                      ),
                    );

                    return DragTarget<String>(
                      onWillAcceptWithDetails: (details) =>
                          details.data != app.packageNameAndroid,
                      onAcceptWithDetails: (details) =>
                          controller.reorderHomeApps(
                              details.data, app.packageNameAndroid),
                      builder: (ctx, candidateData, _) {
                        final isHoverTarget = candidateData.isNotEmpty;
                        final framedTile = AnimatedScale(
                          scale: isHoverTarget ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 120),
                          child: tile,
                        );
                        if (!isEditMode) {
                          return framedTile;
                        }
                        return Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Draggable<String>(
                              data: app.packageNameAndroid,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Transform.scale(
                                  scale: 1.12,
                                  child: AppBadge(
                                    appName: app.name,
                                    packageName: app.packageNameAndroid,
                                    iconBytes: app.iconBytes,
                                    size: 56,
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.25,
                                child: framedTile,
                              ),
                              child: AnimatedRotation(
                                turns: index.isEven ? -0.012 : 0.012,
                                duration: const Duration(milliseconds: 180),
                                child: framedTile,
                              ),
                            ),
                            if (!isMonitored &&
                                controller.isPackageEssential(
                                    app.packageNameAndroid))
                              Positioned(
                                top: -2,
                                right: 6,
                                child: GestureDetector(
                                  onTap: () => controller.toggleEssentialPin(
                                      app.packageNameAndroid),
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.remove_rounded,
                                        size: 13, color: Colors.black),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 6),

            // iOS Page Indicators (Shelf • Home • Library) + Search / All Apps Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => onJumpHorizontalPage?.call(0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 12,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '← Shelf',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onOpenDrawer,
                  child: LiquidGlassSurface(
                    borderRadius: 999,
                    blurSigma: 16,
                    baseOpacity: 0.10,
                    highlightOpacity: 0.36,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 13,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'All Apps',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => onJumpHorizontalPage?.call(2),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          'Library →',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.apps_rounded,
                          size: 12,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            // 3 Horizontal Desktop Dots (Shelf • Home • App Library)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var idx = 0; idx < 3; idx++)
                  GestureDetector(
                    onTap: () => onJumpHorizontalPage?.call(idx),
                    child: Container(
                      width: idx == 1 ? 16 : 6,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: idx == 1
                            ? Colors.white.withValues(alpha: 0.85)
                            : Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 6),

            // Floating iOS Liquid Glass Bottom Launcher Dock (4 Core Icons)
            LiquidGlassSurface(
              borderRadius: 28,
              blurSigma: 26,
              baseOpacity: 0.11,
              highlightOpacity: 0.44,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final app in dockApps)
                    TactileAppTile(
                      app: app,
                      iconSize: 46,
                      showLabel: false,
                      isLocked: controller
                          .getPackageLockReason(app.packageNameAndroid)
                          .isLocked,
                      onTap: () => controller.launchFromLauncher(app),
                      onLongPress: () => _showAppOptionsSheet(
                        context,
                        installed: app,
                        isMonitored:
                            controller.isPackageMonitored(app.packageNameAndroid),
                        isLocked: controller
                            .getPackageLockReason(app.packageNameAndroid)
                            .isLocked,
                      ),
                    ),
                ],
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Deep Focus Lock',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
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
            ),
          ),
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

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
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
                    leading: const Icon(Icons.lock_outline,
                        color: AppColors.crimson),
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
                if (!isMonitored)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      isEssential
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                      color: AppColors.textSecondary,
                    ),
                    title: Text(
                        isEssential ? 'Unpin from Home' : 'Pin to Home'),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      controller
                          .toggleEssentialPin(installed.packageNameAndroid);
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
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroOsClock extends StatelessWidget {
  const _HeroOsClock({
    required this.timeStr,
    required this.preset,
  });

  final String timeStr;
  final OsLauncherPreset preset;

  @override
  Widget build(BuildContext context) {
    final useOnePlusRedOne = preset == OsLauncherPreset.oxygenOs ||
        preset == OsLauncherPreset.hybrid;
    final useBoldOrigin = preset == OsLauncherPreset.originOs;

    final baseStyle = TextStyle(
      color: Colors.white,
      fontSize: 54,
      fontWeight: useBoldOrigin ? FontWeight.w600 : FontWeight.w200,
      letterSpacing: useBoldOrigin ? -1.8 : -2.4,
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
