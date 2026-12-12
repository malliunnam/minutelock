import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/native_blocker_bridge.dart';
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
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 420) {
          NativeBlockerBridge().expandNotifications();
        }
      },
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

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final spacing = cfg.gridColumns >= 5 ? 8.0 : 12.0;
                      final cellW = (constraints.maxWidth -
                              spacing * (cfg.gridColumns - 1)) /
                          cfg.gridColumns;
                      final baseCellH = cfg.gridColumns >= 5
                          ? cellW / 0.78
                          : cfg.showHomeLabels
                              ? cellW / 0.90
                              : cellW / 1.05;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: 12,
                        children: [
                          for (var index = 0;
                              index < visibleApps.length;
                              index++)
                            Builder(
                              builder: (context) {
                                final app = visibleApps[index];
                                final span = cfg
                                    .klotskiSpanFor(app.packageNameAndroid);
                                final isWide = span == '2x1' || span == '2x2';
                                final isTall = span == '2x2';
                                final tileW =
                                    isWide ? (cellW * 2 + spacing) : cellW;
                                final tileH = isTall
                                    ? (baseCellH * 2 + 12)
                                    : baseCellH;

                                final reason = controller.getPackageLockReason(
                                    app.packageNameAndroid);
                                final isLocked = reason.isLocked;
                                final isMonitored = controller
                                    .isPackageMonitored(app.packageNameAndroid);
                                final isSimulating = isMonitored &&
                                    controller.activeSimulatedAppId ==
                                        controller
                                            .findMonitoredByPackage(
                                                app.packageNameAndroid)
                                            ?.id;

                                final effectiveIconSize = cfg.gridColumns >= 5 &&
                                        cfg.iconSize == LauncherIconSize.large
                                    ? 50.0
                                    : cfg.iconSize.px;

                                void handleTap() {
                                  if (isEditMode) {
                                    controller.setEditHomeMode(false);
                                    return;
                                  }
                                  if (isSimulating) {
                                    controller.stopSimulatedSession();
                                  } else {
                                    controller.launchFromLauncher(app);
                                  }
                                }

                                final Widget tile = isWide
                                    ? GestureDetector(
                                        onTap: handleTap,
                                        child: LiquidGlassSurface(
                                          borderRadius: 22,
                                          enableBlur: false,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                          baseOpacity: 0.14,
                                          highlightOpacity: 0.42,
                                          accentGlowColor: isLocked
                                              ? AppColors.crimson
                                              : AppColors.emerald,
                                          child: isTall
                                              ? Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    AppBadge(
                                                      appName: app.name,
                                                      packageName: app
                                                          .packageNameAndroid,
                                                      iconBytes: app.iconBytes,
                                                      isLocked: isLocked,
                                                      size: effectiveIconSize +
                                                          10,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      app.name,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 6,
                                                          height: 6,
                                                          decoration:
                                                              BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: isLocked
                                                                ? AppColors
                                                                    .crimson
                                                                : isMonitored
                                                                    ? AppColors
                                                                        .emerald
                                                                    : Colors
                                                                        .white
                                                                        .withValues(
                                                                            alpha:
                                                                                0.45),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 5),
                                                        Text(
                                                          isLocked
                                                              ? 'Locked'
                                                              : isMonitored
                                                                  ? 'Guarded'
                                                                  : 'Ready',
                                                          style: TextStyle(
                                                            color: isLocked
                                                                ? AppColors
                                                                    .crimson
                                                                : isMonitored
                                                                    ? AppColors
                                                                        .emerald
                                                                    : Colors
                                                                        .white
                                                                        .withValues(
                                                                            alpha:
                                                                                0.68),
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                )
                                              : Row(
                                                  children: [
                                                    AppBadge(
                                                      appName: app.name,
                                                      packageName: app
                                                          .packageNameAndroid,
                                                      iconBytes: app.iconBytes,
                                                      isLocked: isLocked,
                                                      size: effectiveIconSize *
                                                          0.82,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            app.name,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 12.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
                                                          Text(
                                                            isLocked
                                                                ? 'Locked'
                                                                : isMonitored
                                                                    ? 'Guarded'
                                                                    : '2x1 Tile',
                                                            style: TextStyle(
                                                              color: isLocked
                                                                  ? AppColors
                                                                      .crimson
                                                                  : Colors.white
                                                                      .withValues(
                                                                          alpha:
                                                                              0.62),
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      )
                                    : TactileAppTile(
                                        app: app,
                                        iconSize: effectiveIconSize,
                                        showLabel: cfg.showHomeLabels,
                                        iconShape: cfg.iconShape,
                                        isLocked: isLocked,
                                        isSimulating: isSimulating,
                                        remainingSeconds:
                                            reason.remainingSeconds,
                                        onTap: handleTap,
                                      );

                                return SizedBox(
                                  width: tileW,
                                  height: tileH,
                                  child: _ReorderableLauncherTile(
                                    key: ValueKey(
                                        'home-${app.packageNameAndroid}'),
                                    packageName: app.packageNameAndroid,
                                    app: app,
                                    iconShape: cfg.iconShape,
                                    iconSize: effectiveIconSize,
                                    isEditMode: isEditMode,
                                    jiggleEven: index.isEven,
                                    onAcceptDrop: (draggedPkg) {
                                      if (draggedPkg == app.packageNameAndroid) {
                                        return;
                                      }
                                      if (!isEditMode) {
                                        controller.reorderHomeApps(draggedPkg,
                                            app.packageNameAndroid);
                                        return;
                                      }
                                      controller.mutateCustomization((cur) {
                                        final nextFolders =
                                            Map<String, List<String>>.from(
                                                cur.homeFolders);
                                        final folderId =
                                            'folder_${DateTime.now().millisecondsSinceEpoch}';
                                        nextFolders[folderId] = [
                                          app.packageNameAndroid,
                                          draggedPkg,
                                        ];
                                        return cur.copyWith(
                                            homeFolders: nextFolders);
                                      });
                                    },
                                    onLongPressMenu: () =>
                                        _showAppOptionsSheet(
                                      context,
                                      installed: app,
                                      isMonitored: isMonitored,
                                      isLocked: isLocked,
                                    ),
                                    onRemoveInEdit: () =>
                                        controller.removeFromHomeGrid(
                                            app.packageNameAndroid),
                                    child: tile,
                                  ),
                                );
                              },
                            ),
                          for (final entry in cfg.homeFolders.entries)
                            SizedBox(
                              width: cellW,
                              height: baseCellH,
                              child: DragTarget<String>(
                                onWillAcceptWithDetails: (d) =>
                                    !entry.value.contains(d.data),
                                onAcceptWithDetails: (d) {
                                  controller.mutateCustomization((cur) {
                                    final nextFolders =
                                        Map<String, List<String>>.from(
                                            cur.homeFolders);
                                    final list = List<String>.from(
                                        nextFolders[entry.key] ?? const []);
                                    if (!list.contains(d.data)) {
                                      list.add(d.data);
                                    }
                                    nextFolders[entry.key] = list;
                                    return cur.copyWith(
                                        homeFolders: nextFolders);
                                  });
                                },
                                builder: (ctx, cand, _) => GestureDetector(
                                  onTap: () => _showHomeFolderDialog(
                                    context,
                                    folderId: entry.key,
                                    packages: entry.value,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      LiquidGlassSurface(
                                        width: cfg.iconSize.px,
                                        height: cfg.iconSize.px,
                                        borderRadius: 16,
                                        enableBlur: false,
                                        padding: const EdgeInsets.all(6),
                                        baseOpacity:
                                            cand.isNotEmpty ? 0.28 : 0.14,
                                        highlightOpacity: 0.44,
                                        accentGlowColor: AppColors.emerald,
                                        child: Wrap(
                                          spacing: 3,
                                          runSpacing: 3,
                                          children: [
                                            for (final pkg
                                                in entry.value.take(4))
                                              Container(
                                                width:
                                                    (cfg.iconSize.px - 18) / 2,
                                                height:
                                                    (cfg.iconSize.px - 18) / 2,
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.22),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  (controller.installedApps
                                                              .where((a) =>
                                                                  a.packageNameAndroid ==
                                                                  pkg)
                                                              .map((a) => a.name)
                                                              .firstOrNull ??
                                                          'A')
                                                      .substring(0, 1)
                                                      .toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (cfg.showHomeLabels) ...[
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Folder',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          SizedBox(
                            width: cellW,
                            height: baseCellH,
                            child: DragTarget<String>(
                              onWillAcceptWithDetails: (_) => true,
                              onAcceptWithDetails: (d) {
                                if (visibleApps.isNotEmpty) {
                                  controller.reorderHomeApps(
                                    d.data,
                                    visibleApps.last.packageNameAndroid,
                                  );
                                }
                              },
                              builder: (ctx, cand, _) => cand.isEmpty
                                  ? const SizedBox.shrink()
                                  : Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppColors.emerald
                                              .withValues(alpha: 0.7),
                                        ),
                                        color: AppColors.emerald
                                            .withValues(alpha: 0.12),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.add_rounded,
                                        color: AppColors.emerald,
                                        size: 20,
                                      ),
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

  void _showHomeFolderDialog(
    BuildContext context, {
    required String folderId,
    required List<String> packages,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0E1424),
        title: const Text(
          'Folder',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final pkg in packages)
              Builder(builder: (context) {
                final app = controller.installedApps
                    .where((a) => a.packageNameAndroid == pkg)
                    .firstOrNull;
                if (app == null) return const SizedBox.shrink();
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    controller.launchFromLauncher(app);
                  },
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppBadge(
                          appName: app.name,
                          packageName: app.packageNameAndroid,
                          iconBytes: app.iconBytes,
                          size: 44,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          app.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.mutateCustomization((cur) {
                final nextFolders =
                    Map<String, List<String>>.from(cur.homeFolders);
                nextFolders.remove(folderId);
                return cur.copyWith(homeFolders: nextFolders);
              });
              Navigator.pop(ctx);
            },
            child: const Text('Ungroup'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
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
            Row(
              children: [
                Text(
                  'Klotski Size',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                for (final span in const ['1x1', '2x1', '2x2'])
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(span),
                      selected: controller.customization
                              .klotskiSpanFor(installed.packageNameAndroid) ==
                          span,
                      onSelected: (_) {
                        controller.mutateCustomization((cur) {
                          final next =
                              Map<String, String>.from(cur.klotskiSpans);
                          next[installed.packageNameAndroid] = span;
                          return cur.copyWith(klotskiSpans: next);
                        });
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_rounded, color: AppColors.emerald),
              title: const Text('Edit Home Layout (Drag / Folder)'),
              subtitle: const Text('Drag icons to create folders or rearrange'),
              onTap: () {
                Navigator.pop(sheetCtx);
                controller.setEditHomeMode(true);
              },
            ),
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
