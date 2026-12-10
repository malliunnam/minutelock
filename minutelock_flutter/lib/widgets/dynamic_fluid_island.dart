import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Authentic OS Top Status Bar + Dead-Center iOS Dynamic Island / ColorOS Fluid Cloud.
class DynamicFluidIsland extends StatefulWidget {
  const DynamicFluidIsland({
    super.key,
    required this.controller,
    required this.onOpenShelf,
    required this.onStartZen,
    required this.onOpenSettings,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenShelf;
  final VoidCallback onStartZen;
  final VoidCallback onOpenSettings;

  @override
  State<DynamicFluidIsland> createState() => _DynamicFluidIslandState();
}

class _DynamicFluidIslandState extends State<DynamicFluidIsland> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final now = c.now;
    final statusTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final simId = c.activeSimulatedAppId;
    final simApp = simId != null
        ? c.apps.where((a) => a.id == simId).firstOrNull
        : null;
    final isQuickFocus = c.isQuickFocusActive;
    final isAudio = c.isAmbientFocusAudioOn;

    final dotColor = isQuickFocus
        ? AppColors.crimson
        : simApp != null
            ? AppColors.amber
            : AppColors.emerald;

    final compactText = isQuickFocus
        ? 'Iron Lock • ${BudgetEngine.formatDurationHms(c.quickFocusRemainingSeconds)}'
        : simApp != null
            ? '${simApp.name} • ${BudgetEngine.formatMinutesSeconds(c.getGroupRemaining(simApp.groupId))}'
            : isAudio
                ? '${c.ambientTrack} • Live'
                : 'MinuteLock • ${c.streakDays}d';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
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
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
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
                              : (_expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded),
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
              width: 66,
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
          ],
        ),
        if (_expanded) ...[
          const SizedBox(height: 8),
          LiquidGlassSurface(
            borderRadius: 24,
            blurSigma: 26,
            baseOpacity: 0.14,
            highlightOpacity: 0.42,
            accentGlowColor: dotColor,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor.withValues(alpha: 0.22),
                        border:
                            Border.all(color: dotColor.withValues(alpha: 0.6)),
                      ),
                      child: Icon(
                        isQuickFocus
                            ? Icons.lock_rounded
                            : Icons.spa_outlined,
                        size: 17,
                        color: dotColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isQuickFocus
                                ? 'Deep Focus Iron Lock'
                                : 'Fluid Live Activity',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            isAudio
                                ? 'Playing ${c.ambientTrack} Focus Soundscape'
                                : 'Tap any action below to control',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = false),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _IslandActionPill(
                      icon: isAudio
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      label: isAudio ? 'Pause Audio' : 'Focus Audio',
                      onTap: c.toggleAmbientFocusAudio,
                    ),
                    _IslandActionPill(
                      icon: Icons.spa_outlined,
                      label: 'Zen 25m',
                      onTap: () {
                        setState(() => _expanded = false);
                        widget.onStartZen();
                      },
                    ),
                    _IslandActionPill(
                      icon: Icons.layers_outlined,
                      label: 'Shelf',
                      onTap: () {
                        setState(() => _expanded = false);
                        widget.onOpenShelf();
                      },
                    ),
                    _IslandActionPill(
                      icon: Icons.tune_rounded,
                      label: 'Rules',
                      onTap: () {
                        setState(() => _expanded = false);
                        widget.onOpenSettings();
                      },
                    ),
                    if (simApp != null)
                      _IslandActionPill(
                        icon: Icons.stop_circle_outlined,
                        label: 'Stop ${simApp.name}',
                        onTap: c.stopSimulatedSession,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.16),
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
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
