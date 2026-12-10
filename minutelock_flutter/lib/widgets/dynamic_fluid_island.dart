import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';

/// iOS Dynamic Island + ColorOS Fluid Cloud expandable live capsule.
class DynamicFluidIsland extends StatefulWidget {
  const DynamicFluidIsland({
    super.key,
    required this.controller,
    required this.onOpenShelf,
    required this.onStartZen,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenShelf;
  final VoidCallback onStartZen;

  @override
  State<DynamicFluidIsland> createState() => _DynamicFluidIslandState();
}

class _DynamicFluidIslandState extends State<DynamicFluidIsland> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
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
            ? '${simApp.name} • ${BudgetEngine.formatMinutesSeconds(c.getGroupRemaining(simApp.groupId))} left'
            : isAudio
                ? 'Focus Audio • Playing'
                : 'MinuteLock • ${c.streakDays}d';

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: _expanded ? 14 : 12,
          vertical: _expanded ? 12 : 7,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0C12).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(_expanded ? 22 : 999),
          border: Border.all(
            color: isQuickFocus
                ? AppColors.crimson.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    compactText,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ],
            ),
            if (_expanded) ...[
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
                  if (simApp != null)
                    _IslandActionPill(
                      icon: Icons.stop_circle_outlined,
                      label: 'Stop ${simApp.name}',
                      onTap: c.stopSimulatedSession,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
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
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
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
