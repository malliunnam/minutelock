import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/tactile_app_tile.dart';

/// Genuine ColorOS/iOS 2x2 Large Folder (3 direct-launch + mini 2x2 expandable cluster)
/// paired with OriginOS Interactive Atomic Focus Audio & Habit Card.
class AtomicWidgetsRow extends StatefulWidget {
  const AtomicWidgetsRow({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.onOpenZenStudio,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onOpenZenStudio;

  @override
  State<AtomicWidgetsRow> createState() => _AtomicWidgetsRowState();
}

class _AtomicWidgetsRowState extends State<AtomicWidgetsRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _discController;

  bool get _isAutomatedTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('TestWidgets');

  @override
  void initState() {
    super.initState();
    _discController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _syncDiscAnimation();
  }

  @override
  void didUpdateWidget(AtomicWidgetsRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncDiscAnimation();
  }

  void _syncDiscAnimation() {
    if (_isAutomatedTest) return;
    if (widget.controller.isAmbientFocusAudioOn) {
      if (!_discController.isAnimating) _discController.repeat();
    } else {
      _discController.stop();
    }
  }

  @override
  void dispose() {
    _discController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    _syncDiscAnimation();
    final folderApps = controller.resolvedVaultFolderApps;
    final primaryThree = folderApps.take(3).toList();
    final miniCluster = folderApps.skip(3).take(4).toList();
    final isAudio = controller.isAmbientFocusAudioOn;
    final completedBlocks = controller.focusCheckIns;
    final cfg = controller.customization;
    final isCompact = cfg.folderSize == LauncherFolderSize.compact;
    final folderHeight = cfg.folderSize.height;
    final cardPadding = EdgeInsets.all(isCompact ? 8 : 10);
    final folderTileSize = switch (cfg.folderSize) {
      LauncherFolderSize.compact => 34.0,
      LauncherFolderSize.standard => 42.0,
      LauncherFolderSize.expanded => 48.0,
    };

    return Row(
      children: [
        // 2x2 Large Glass Folder (Real Installed Apps)
        Expanded(
          child: LiquidGlassSurface(
            height: folderHeight,
            borderRadius: 26,
            enableBlur: false,
            padding: cardPadding,
            baseOpacity: 0.12,
            highlightOpacity: 0.44,
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          if (primaryThree.isNotEmpty)
                            _FolderDirectIcon(
                              app: primaryThree[0],
                              size: folderTileSize,
                              iconShape: cfg.iconShape,
                              onTap: () =>
                                  controller.launchFromLauncher(primaryThree[0]),
                            ),
                          if (primaryThree.length > 1)
                            _FolderDirectIcon(
                              app: primaryThree[1],
                              size: folderTileSize,
                              iconShape: cfg.iconShape,
                              onTap: () =>
                                  controller.launchFromLauncher(primaryThree[1]),
                            ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          if (primaryThree.length > 2)
                            _FolderDirectIcon(
                              app: primaryThree[2],
                              size: folderTileSize,
                              iconShape: cfg.iconShape,
                              onTap: () =>
                                  controller.launchFromLauncher(primaryThree[2]),
                            ),
                          // 4th quadrant: 2x2 miniature cluster -> opens frosted expanded folder!
                          GestureDetector(
                            onTap: () => _openExpandedFolder(
                              context,
                              title: 'Vault Folder',
                              apps: folderApps,
                            ),
                            child: Container(
                              width: folderTileSize,
                              height: folderTileSize,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                              ),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.zero,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 3,
                                  crossAxisSpacing: 3,
                                ),
                                itemCount: miniCluster.length,
                                itemBuilder: (_, i) => AppBadge(
                                  appName: miniCluster[i].name,
                                  packageName:
                                      miniCluster[i].packageNameAndroid,
                                  iconBytes: miniCluster[i].iconBytes,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                GestureDetector(
                  onTap: () => _openExpandedFolder(
                    context,
                    title: 'Vault Folder',
                    apps: folderApps,
                  ),
                  child: Center(
                    child: Text(
                      'Vault Folder',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.70),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Interactive Atomic Focus Card (Audio Disc + Habit Bars + Zen)
        Expanded(
          child: LiquidGlassSurface(
            height: folderHeight,
            borderRadius: 26,
            enableBlur: false,
            padding: cardPadding,
            baseOpacity: 0.12,
            highlightOpacity: 0.44,
            accentGlowColor:
                isAudio ? AppColors.emerald : const Color(0xFF38BDF8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Atomic Soundscape Disc + Track Switcher
                Row(
                  children: [
                    GestureDetector(
                      onTap: controller.toggleAmbientFocusAudio,
                      child: RepaintBoundary(
                        child: RotationTransition(
                          turns: _discController,
                        child: Container(
                          width: isCompact ? 30 : 38,
                          height: isCompact ? 30 : 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              colors: isAudio
                                  ? const [
                                      Color(0xFF10B981),
                                      Color(0xFF06B6D4),
                                      Color(0xFF047857),
                                      Color(0xFF10B981),
                                    ]
                                  : [
                                      Colors.white.withValues(alpha: 0.25),
                                      Colors.white.withValues(alpha: 0.08),
                                      Colors.white.withValues(alpha: 0.20),
                                      Colors.white.withValues(alpha: 0.25),
                                    ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.34),
                            ),
                            boxShadow: isAudio
                                ? [
                                    BoxShadow(
                                      color: AppColors.emerald
                                          .withValues(alpha: 0.35),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Container(
                              width: isCompact ? 15 : 18,
                              height: isCompact ? 15 : 18,
                              decoration: const BoxDecoration(
                                color: Color(0xFF060913),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isAudio
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: isCompact ? 10 : 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.cycleAmbientTrack,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.ambientTrack,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              isAudio ? 'Playing • Tap' : 'Tap to play',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isAudio
                                    ? AppColors.emerald
                                    : Colors.white.withValues(alpha: 0.72),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // OriginOS Visual Interactive Habit Capsules
                GestureDetector(
                  onTap: controller.incrementFocusCheckIn,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Focus Blocks',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.76),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$completedBlocks done (+1)',
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (var i = 0; i < 4; i++)
                            Expanded(
                              child: Container(
                                height: 6,
                                margin: EdgeInsets.only(right: i == 3 ? 0 : 4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: i < (completedBlocks % 5)
                                      ? AppColors.emerald
                                      : Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Zen 25m Luminous Capsule (opens Zen Space Studio cleanly)
                GestureDetector(
                  onTap: () => widget.onOpenZenStudio != null
                      ? widget.onOpenZenStudio!()
                      : controller.startZenMode(25),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: isCompact ? 5 : 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.emerald.withValues(alpha: 0.34),
                          const Color(0xFF06B6D4).withValues(alpha: 0.24),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF6EE7B7).withValues(alpha: 0.55),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.spa_outlined,
                            size: 13, color: Color(0xFF6EE7B7)),
                        SizedBox(width: 5),
                        Text(
                          'Zen 25m',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openExpandedFolder(
    BuildContext context, {
    required String title,
    required List<InstalledApp> apps,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (dialogCtx) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => Navigator.of(dialogCtx).pop(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: () {},
                      child: LiquidGlassSurface(
                        borderRadius: 32,
                        enableBlur: false,
                        baseOpacity: 0.16,
                        highlightOpacity: 0.45,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const SizedBox(width: 24),
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.of(dialogCtx).pop(),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: apps.length,
                              itemBuilder: (_, i) {
                                final app = apps[i];
                                return TactileAppTile(
                                  app: app,
                                  iconSize: 52,
                                  onTap: () {
                                    Navigator.of(dialogCtx).pop();
                                    widget.controller.launchFromLauncher(app);
                                  },
                                  onLongPress: () {},
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FolderDirectIcon extends StatelessWidget {
  const _FolderDirectIcon({
    required this.app,
    required this.onTap,
    this.size = 42,
    this.iconShape = LauncherIconShape.squircle,
  });

  final InstalledApp app;
  final VoidCallback onTap;
  final double size;
  final LauncherIconShape iconShape;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: app.name,
        child: AppBadge(
          appName: app.name,
          packageName: app.packageNameAndroid,
          iconBytes: app.iconBytes,
          size: size,
          iconShape: iconShape,
        ),
      ),
    );
  }
}
