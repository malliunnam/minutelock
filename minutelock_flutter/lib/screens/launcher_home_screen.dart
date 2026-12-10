import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/atomic_widgets_row.dart';
import '../widgets/dynamic_fluid_island.dart';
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
                    IconButton(
                      tooltip: 'OxygenOS Shelf & Scout',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showOxygenShelfSheet(
                        context,
                        controller: controller,
                        onOpenSettings: onOpenSettings,
                      ),
                      icon: Icon(
                        Icons.layers_outlined,
                        size: 19,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Settings & Budgets',
                      visualDensity: VisualDensity.compact,
                      onPressed: onOpenSettings,
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 19,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            // Floating Clock + Focus Gauge Widget directly on Wallpaper
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -2.2,
                          height: 0.95,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$dateStr  •  ${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showQuickFocusSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: MiniBudgetGauge(
                      percentRemaining: summary.percentRemaining,
                      centerText: BudgetEngine.formatMinutesSeconds(
                          summary.totalRemainingSeconds),
                      subText: '${summary.percentRemaining}%',
                      accentColor: gaugeColor,
                      size: 64,
                      strokeWidth: 4,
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
                      iconSize: 48,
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

            // Swipe-Up Search / All Apps Cue
            Center(
              child: GestureDetector(
                onTap: onOpenDrawer,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                      Text(
                        'All Apps',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Frosted Glass Bottom Launcher Dock (4 Core Icons)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final app in dockApps)
                    TactileAppTile(
                      app: app,
                      iconSize: 44,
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
                width: 92,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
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
