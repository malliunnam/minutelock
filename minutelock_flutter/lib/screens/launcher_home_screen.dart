import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/atomic_widgets_row.dart';
import '../widgets/dynamic_fluid_island.dart';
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
  });

  final MinuteLockController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenWallpaperPicker;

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

    const dockPackages = [
      'com.google.android.dialer',
      'com.google.android.apps.messaging',
      'com.android.chrome',
      'com.android.camera2',
    ];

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

    final homeApps = <InstalledApp>[
      for (final m in controller.apps.where((a) => a.isSelected))
        controller.installedApps
                .where((i) => i.packageNameAndroid == m.packageNameAndroid)
                .firstOrNull ??
            InstalledApp(
              name: m.name,
              packageNameAndroid: m.packageNameAndroid,
            ),
      for (final essential in controller.essentialApps)
        if (!dockPackages.contains(essential.packageNameAndroid)) essential,
      for (final pkg in const [
        'com.whatsapp',
        'com.spotify.music',
        'com.google.android.keep',
        'com.google.android.deskclock',
      ])
        if (!controller.apps
                .any((a) => a.isSelected && a.packageNameAndroid == pkg) &&
            !controller.essentialApps
                .any((e) => e.packageNameAndroid == pkg) &&
            !dockPackages.contains(pkg))
          ...controller.installedApps.where((i) => i.packageNameAndroid == pkg),
    ].take(8).toList();

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: onOpenWallpaperPicker,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: iOS Dynamic Island / ColorOS Fluid Cloud + Quick Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: DynamicFluidIsland(
                    controller: controller,
                    onOpenShelf: () => showOxygenShelfSheet(
                      context,
                      controller: controller,
                      onOpenSettings: onOpenSettings,
                    ),
                    onStartZen: () => controller.startZenMode(25),
                  ),
                ),
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.permissions.isNativeBridgeAvailable &&
                        !controller.permissions.isDefaultLauncher)
                      TextButton(
                        onPressed: () => controller.requestNativePermission(
                            BlockerPermissionKind.launcher),
                        child: const Text(
                          'Set Home',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    LiquidGlassSurface(
                      borderRadius: 999,
                      blurSigma: 18,
                      baseOpacity: 0.10,
                      highlightOpacity: 0.36,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TwinPillIcon(
                            tooltip: 'OxygenOS Shelf & Scout',
                            icon: Icons.layers_outlined,
                            onTap: () => showOxygenShelfSheet(
                              context,
                              controller: controller,
                              onOpenSettings: onOpenSettings,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          _TwinPillIcon(
                            tooltip: 'Settings & Budgets',
                            icon: Icons.tune_rounded,
                            onTap: onOpenSettings,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Sculptural Home Clock + Liquid Glass Focus Dial Card
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeStr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 60,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -2.6,
                          height: 0.92,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      LiquidGlassSurface(
                        borderRadius: 999,
                        blurSigma: 14,
                        baseOpacity: 0.07,
                        highlightOpacity: 0.28,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        child: Text(
                          '$dateStr  •  ${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showQuickFocusSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          gaugeColor.withValues(alpha: 0.16),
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
                      size: 72,
                      strokeWidth: 4.5,
                    ),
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

            // Tactile 4-Column Home Screen Icon Grid
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: GridView.builder(
                  shrinkWrap: true,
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

                    return TactileAppTile(
                      app: app,
                      iconSize: 52,
                      isLocked: isLocked,
                      isSimulating: isSimulating,
                      remainingSeconds: reason.remainingSeconds,
                      onTap: () => isSimulating
                          ? controller.stopSimulatedSession()
                          : controller.launchFromLauncher(app),
                      onLongPress: () => _showAppOptionsSheet(
                        context,
                        installed: app,
                        isMonitored: isMonitored,
                        isLocked: isLocked,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 6),

            // iOS-style Frosted Search / All Apps Pill Cue
            Center(
              child: GestureDetector(
                onTap: onOpenDrawer,
                child: LiquidGlassSurface(
                  borderRadius: 999,
                  blurSigma: 16,
                  baseOpacity: 0.08,
                  highlightOpacity: 0.30,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'All Apps',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Floating iOS Liquid Glass Bottom Launcher Dock (4 Core Icons)
            LiquidGlassSurface(
              borderRadius: 28,
              blurSigma: 26,
              baseOpacity: 0.11,
              highlightOpacity: 0.44,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final app in dockApps)
                    TactileAppTile(
                      app: app,
                      iconSize: 50,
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
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TwinPillIcon extends StatelessWidget {
  const _TwinPillIcon({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            icon,
            size: 16,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        ),
      ),
    );
  }
}
