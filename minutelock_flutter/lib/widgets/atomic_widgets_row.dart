import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';

/// Combines ColorOS 2x2 Large Folder (direct-launch icons) + OriginOS Atomic Widgets.
class AtomicWidgetsRow extends StatelessWidget {
  const AtomicWidgetsRow({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    const vaultPkgs = [
      'com.google.android.dialer',
      'com.google.android.apps.nbu.paisa.user',
      'com.google.android.apps.maps',
      'com.google.android.keep',
    ];
    final vaultApps = [
      for (final pkg in vaultPkgs)
        controller.installedApps
                .where((a) => a.packageNameAndroid == pkg)
                .firstOrNull ??
            InstalledApp(
              name: pkg.split('.').last,
              packageNameAndroid: pkg,
              isSystemEssential: true,
            ),
    ];

    final isAudio = controller.isAmbientFocusAudioOn;

    return Row(
      children: [
        // ColorOS / OriginOS 2x2 Large Folder (directly tappable icons!)
        Expanded(
          child: Container(
            height: 116,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.11),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Vault Folder',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    GestureDetector(
                      onTap: onOpenDrawer,
                      child: Icon(
                        Icons.open_in_full_rounded,
                        size: 11,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final app in vaultApps)
                        GestureDetector(
                          onTap: () => controller.launchFromLauncher(app),
                          child: Tooltip(
                            message: app.name,
                            child: AppBadge(
                              appName: app.name,
                              packageName: app.packageNameAndroid,
                              iconBytes: app.iconBytes,
                              size: 34,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // OriginOS Atomic Kit: Ambient Audio + Focus Habit Check-in + 1-Tap Zen
        Expanded(
          child: Container(
            height: 116,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.11),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: controller.toggleAmbientFocusAudio,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isAudio
                              ? AppColors.emerald.withValues(alpha: 0.22)
                              : Colors.white.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isAudio
                              ? Icons.pause_rounded
                              : Icons.graphic_eq_rounded,
                          size: 15,
                          color: isAudio ? AppColors.emerald : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.incrementFocusCheckIn,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Focus Blocks',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${controller.focusCheckIns} done (+1)',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => controller.startZenMode(25),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.emerald.withValues(alpha: 0.35),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.spa_outlined,
                              size: 13, color: AppColors.emerald),
                          SizedBox(width: 5),
                          Text(
                            'Zen 25m',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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
