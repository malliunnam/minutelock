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
  });

  final MinuteLockController controller;
  final VoidCallback onOpenShelf;
  final VoidCallback onStartZen;
  final VoidCallback onOpenSettings;
  final VoidCallback? onOpenControlCenter;

  @override
  Widget build(BuildContext context) {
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
  }
}
