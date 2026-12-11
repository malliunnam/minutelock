import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';

/// Top status bar for desktop/web preview; transparent breather on real Android
/// (so it never duplicates the phone's real OS status bar).
class DynamicFluidIsland extends StatelessWidget {
  const DynamicFluidIsland({
    super.key,
    required this.controller,
    required this.onOpenShelf,
    required this.onStartZen,
    required this.onOpenSettings,
    this.onOpenControlCenter,
    this.onDropPackage,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenShelf;
  final VoidCallback onStartZen;
  final VoidCallback onOpenSettings;
  final VoidCallback? onOpenControlCenter;
  final ValueChanged<String>? onDropPackage;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: DragTarget<String>(
      onWillAcceptWithDetails: (details) => onDropPackage != null,
      onAcceptWithDetails: (details) => onDropPackage?.call(details.data),
      builder: (context, candidateData, rejectedData) {
        final hoveredPkg =
            candidateData.isNotEmpty ? candidateData.first : null;
        if (hoveredPkg != null) {
          final appName = controller.installedApps
                  .where((a) => a.packageNameAndroid == hoveredPkg)
                  .map((a) => a.name)
                  .firstOrNull ??
              'App';
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0F1E),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.emerald.withValues(alpha: 0.75),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.emerald.withValues(alpha: 0.35),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shield_rounded,
                  size: 15,
                  color: AppColors.emerald,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Drop $appName to Guard / Lock',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (!kIsWeb && controller.permissions.isNativeBridgeAvailable) {
          return const SizedBox(height: 4);
        }

        final isLocked = controller.isAnyLockActive;
        return Row(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isLocked ? AppColors.crimson : AppColors.emerald,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              isLocked ? 'Guard Active' : 'MinuteLock',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Spacer(),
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
      },
      ),
    );
  }
}
