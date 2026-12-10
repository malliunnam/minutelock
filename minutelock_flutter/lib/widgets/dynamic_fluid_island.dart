import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Authentic OS Top Status Bar + Dead-Center iOS Dynamic Island / ColorOS Fluid Cloud.
/// Tapping the Island pops a floating Live Activity overlay above the home screen.
class DynamicFluidIsland extends StatelessWidget {
  const DynamicFluidIsland({
    super.key,
    required this.controller,
    required this.onOpenShelf,
    required this.onStartZen,
    required this.onOpenSettings,
    this.onOpenControlCenter,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenShelf;
  final VoidCallback onStartZen;
  final VoidCallback onOpenSettings;
  final VoidCallback? onOpenControlCenter;

  @override
  Widget build(BuildContext context) {
    final now = controller.now;
    final statusTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final simId = controller.activeSimulatedAppId;
    final simApp = simId != null
        ? controller.apps.where((a) => a.id == simId).firstOrNull
        : null;
    final isQuickFocus = controller.isQuickFocusActive;
    final isAudio = controller.isAmbientFocusAudioOn;

    final dotColor = isQuickFocus
        ? AppColors.crimson
        : simApp != null
            ? AppColors.amber
            : AppColors.emerald;

    final compactText = isQuickFocus
        ? 'Iron Lock • ${BudgetEngine.formatDurationHms(controller.quickFocusRemainingSeconds)}'
        : simApp != null
            ? '${simApp.name} • ${BudgetEngine.formatMinutesSeconds(controller.getGroupRemaining(simApp.groupId))}'
            : isAudio
                ? '${controller.ambientTrack} • Live'
                : 'MinuteLock • ${controller.streakDays}d';

    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(
            statusTime,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: () => _openExpandedIslandOverlay(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF030407),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isQuickFocus
                        ? AppColors.crimson.withValues(alpha: 0.65)
                        : Colors.white.withValues(alpha: 0.18),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.65),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: dotColor.withValues(alpha: 0.22),
                      blurRadius: 12,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                        boxShadow: [
                          BoxShadow(
                            color: dotColor.withValues(alpha: 0.75),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        compactText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      isAudio
                          ? Icons.graphic_eq_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 14,
                      color: isAudio
                          ? AppColors.emerald
                          : Colors.white.withValues(alpha: 0.65),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 72,
          child: GestureDetector(
            onTap: onOpenControlCenter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.signal_cellular_alt_rounded,
                  size: 13,
                  color: Colors.white.withValues(alpha: 0.88),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.wifi_rounded,
                  size: 13,
                  color: Colors.white.withValues(alpha: 0.88),
                ),
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '88',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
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

  void _openExpandedIslandOverlay(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dynamic Island',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogCtx, _, _) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => Navigator.of(dialogCtx).pop(),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 376),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: () {},
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) {
                            final simId = controller.activeSimulatedAppId;
                            final simApp = simId != null
                                ? controller.apps
                                    .where((a) => a.id == simId)
                                    .firstOrNull
                                : null;
                            final isQuickFocus = controller.isQuickFocusActive;
                            final isAudio = controller.isAmbientFocusAudioOn;
                            final dotColor = isQuickFocus
                                ? AppColors.crimson
                                : simApp != null
                                    ? AppColors.amber
                                    : AppColors.emerald;

                            return LiquidGlassSurface(
                              borderRadius: 28,
                              enableBlur: false,
                              baseOpacity: 0.16,
                              highlightOpacity: 0.44,
                              accentGlowColor: dotColor,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color:
                                              dotColor.withValues(alpha: 0.22),
                                          border: Border.all(
                                              color: dotColor.withValues(
                                                  alpha: 0.65)),
                                        ),
                                        child: Icon(
                                          isQuickFocus
                                              ? Icons.lock_rounded
                                              : Icons.spa_outlined,
                                          size: 18,
                                          color: dotColor,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isQuickFocus
                                                  ? 'Deep Focus • ${BudgetEngine.formatDurationHms(controller.quickFocusRemainingSeconds)}'
                                                  : 'Fluid Live Activity',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              isAudio
                                                  ? 'Playing ${controller.ambientTrack} Soundscape'
                                                  : 'iOS Dynamic Island • ColorOS Fluid Cloud',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withValues(alpha: 0.68),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            Navigator.of(dialogCtx).pop(),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: Colors.white
                                              .withValues(alpha: 0.72),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _IslandActionPill(
                                        icon: isAudio
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        label: isAudio
                                            ? 'Pause Audio'
                                            : 'Focus Audio',
                                        onTap:
                                            controller.toggleAmbientFocusAudio,
                                      ),
                                      _IslandActionPill(
                                        icon: Icons.spa_outlined,
                                        label: 'Zen 25m',
                                        onTap: () {
                                          Navigator.of(dialogCtx).pop();
                                          onStartZen();
                                        },
                                      ),
                                      _IslandActionPill(
                                        icon: Icons.layers_outlined,
                                        label: 'Shelf',
                                        onTap: () {
                                          Navigator.of(dialogCtx).pop();
                                          onOpenShelf();
                                        },
                                      ),
                                      _IslandActionPill(
                                        icon: Icons.tune_rounded,
                                        label: 'Rules',
                                        onTap: () {
                                          Navigator.of(dialogCtx).pop();
                                          onOpenSettings();
                                        },
                                      ),
                                      if (onOpenControlCenter != null)
                                        _IslandActionPill(
                                          icon: Icons.toggle_on_outlined,
                                          label: 'Control Center',
                                          onTap: () {
                                            Navigator.of(dialogCtx).pop();
                                            onOpenControlCenter!();
                                          },
                                        ),
                                      if (simApp != null)
                                        _IslandActionPill(
                                          icon: Icons.stop_circle_outlined,
                                          label: 'Stop ${simApp.name}',
                                          onTap: controller.stopSimulatedSession,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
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
      transitionBuilder: (_, anim, _, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            ),
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
    );
  }
}

class _IslandActionPill extends StatelessWidget {
  const _IslandActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
