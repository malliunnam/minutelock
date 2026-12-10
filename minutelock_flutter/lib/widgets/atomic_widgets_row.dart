import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// Combines genuine ColorOS/iOS 2x2 Large Glass Folder + OriginOS Focus Studio Widget.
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
        // Real 2x2 ColorOS / iOS Large Folder
        Expanded(
          child: LiquidGlassSurface(
            height: 132,
            borderRadius: 26,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            baseOpacity: 0.12,
            highlightOpacity: 0.42,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.55,
                    ),
                    itemCount: vaultApps.length,
                    itemBuilder: (ctx, i) {
                      final app = vaultApps[i];
                      return Center(
                        child: GestureDetector(
                          onTap: () => controller.launchFromLauncher(app),
                          child: Tooltip(
                            message: app.name,
                            child: AppBadge(
                              appName: app.name,
                              packageName: app.packageNameAndroid,
                              iconBytes: app.iconBytes,
                              size: 36,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onOpenDrawer,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Vault Folder',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.52),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // OriginOS Liquid Glass Focus Studio Bento Card
        Expanded(
          child: LiquidGlassSurface(
            height: 132,
            borderRadius: 26,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            baseOpacity: 0.12,
            highlightOpacity: 0.42,
            accentGlowColor: isAudio ? AppColors.emerald : const Color(0xFF38BDF8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: controller.toggleAmbientFocusAudio,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isAudio
                                ? [
                                    AppColors.emerald.withValues(alpha: 0.40),
                                    AppColors.emerald.withValues(alpha: 0.16),
                                  ]
                                : [
                                    Colors.white.withValues(alpha: 0.20),
                                    Colors.white.withValues(alpha: 0.08),
                                  ],
                          ),
                          border: Border.all(
                            color: isAudio
                                ? AppColors.emerald.withValues(alpha: 0.72)
                                : Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Icon(
                          isAudio
                              ? Icons.pause_rounded
                              : Icons.graphic_eq_rounded,
                          size: 16,
                          color: isAudio ? const Color(0xFF6EE7B7) : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.incrementFocusCheckIn,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FOCUS BLOCKS',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.58),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${controller.focusCheckIns} done (+1)',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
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
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.emerald.withValues(alpha: 0.34),
                          const Color(0xFF06B6D4).withValues(alpha: 0.22),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF6EE7B7).withValues(alpha: 0.55),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.spa_outlined,
                            size: 14, color: Color(0xFF6EE7B7)),
                        SizedBox(width: 6),
                        Text(
                          'Zen 25m',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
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
