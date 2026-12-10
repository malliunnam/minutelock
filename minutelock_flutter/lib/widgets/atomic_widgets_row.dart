import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// Combines ColorOS 2x2 Large Folder (direct-launch icons) + OriginOS Atomic Widgets
/// rendered with Apple Liquid Glass depth & specular rims.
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
        // ColorOS / iOS Liquid Glass Large Folder (direct-launch 4-up docklet)
        Expanded(
          child: LiquidGlassSurface(
            height: 112,
            borderRadius: 22,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            baseOpacity: 0.08,
            highlightOpacity: 0.36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onOpenDrawer,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Vault Folder',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            size: 32,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // OriginOS Liquid Glass Atomic Kit: Ambient Audio + Focus Blocks + Zen
        Expanded(
          child: LiquidGlassSurface(
            height: 112,
            borderRadius: 22,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            baseOpacity: 0.08,
            highlightOpacity: 0.36,
            accentGlowColor: isAudio ? AppColors.emerald : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: controller.toggleAmbientFocusAudio,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isAudio
                                ? [
                                    AppColors.emerald.withValues(alpha: 0.35),
                                    AppColors.emerald.withValues(alpha: 0.14),
                                  ]
                                : [
                                    Colors.white.withValues(alpha: 0.16),
                                    Colors.white.withValues(alpha: 0.06),
                                  ],
                          ),
                          border: Border.all(
                            color: isAudio
                                ? AppColors.emerald.withValues(alpha: 0.6)
                                : Colors.white.withValues(alpha: 0.22),
                          ),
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
                                color: Colors.white.withValues(alpha: 0.62),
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
                GestureDetector(
                  onTap: () => controller.startZenMode(25),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.emerald.withValues(alpha: 0.26),
                          const Color(0xFF06B6D4).withValues(alpha: 0.16),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.45),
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
                            color: Color(0xFFECFDF5),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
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
}
