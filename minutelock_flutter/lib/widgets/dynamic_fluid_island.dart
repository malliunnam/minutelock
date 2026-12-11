import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../state/minutelock_controller.dart';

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

    final now = controller.now;
    final statusTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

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
