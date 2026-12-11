import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Opens an authentic iOS 18 / 26 Liquid Glass Control Center overlay.
void showIosControlCenter(
  BuildContext context, {
  required MinuteLockController controller,
  required VoidCallback onOpenZenStudio,
  required VoidCallback onOpenShelf,
  required VoidCallback onOpenSettings,
  required VoidCallback onOpenWallpaperPicker,
}) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Control Center',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogCtx, _, _) {
      return _IosControlCenterOverlay(
        controller: controller,
        onClose: () => Navigator.of(dialogCtx).pop(),
        onOpenZenStudio: () {
          Navigator.of(dialogCtx).pop();
          onOpenZenStudio();
        },
        onOpenShelf: () {
          Navigator.of(dialogCtx).pop();
          onOpenShelf();
        },
        onOpenSettings: () {
          Navigator.of(dialogCtx).pop();
          onOpenSettings();
        },
        onOpenWallpaperPicker: () {
          Navigator.of(dialogCtx).pop();
          onOpenWallpaperPicker();
        },
      );
    },
    transitionBuilder: (_, anim, _, child) {
      return FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.08),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      );
    },
  );
}

class _IosControlCenterOverlay extends StatefulWidget {
  const _IosControlCenterOverlay({
    required this.controller,
    required this.onClose,
    required this.onOpenZenStudio,
    required this.onOpenShelf,
    required this.onOpenSettings,
    required this.onOpenWallpaperPicker,
  });

  final MinuteLockController controller;
  final VoidCallback onClose;
  final VoidCallback onOpenZenStudio;
  final VoidCallback onOpenShelf;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenWallpaperPicker;

  @override
  State<_IosControlCenterOverlay> createState() =>
      _IosControlCenterOverlayState();
}

class _IosControlCenterOverlayState extends State<_IosControlCenterOverlay> {
  double _brightness = 0.84;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.onClose,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                child: Material(
                  color: Colors.transparent,
                  child: GestureDetector(
                    onTap: () {},
                    child: ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        final c = widget.controller;
                        final isAudio = c.isAmbientFocusAudioOn;
                        final isLock = c.isQuickFocusActive;
                        final summary = c.budgetSummary;

                        return SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Top Control Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Control Center • ${c.osPreset.label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.82),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: widget.onClose,
                                  child: LiquidGlassSurface(
                                    borderRadius: 999,
                                    enableBlur: false,
                                    baseOpacity: 0.14,
                                    highlightOpacity: 0.36,
                                    padding: const EdgeInsets.all(6),
                                    child: const Icon(Icons.close_rounded,
                                        size: 16, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Row 1: 2x2 Connectivity & Shield Quadrant + Media Now Playing Card
                            Row(
                              children: [
                                Expanded(
                                  child: LiquidGlassSurface(
                                    height: 148,
                                    borderRadius: 28,
                                    enableBlur: false,
                                    baseOpacity: 0.14,
                                    highlightOpacity: 0.42,
                                    padding: const EdgeInsets.all(14),
                                    child: GridView.count(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 10,
                                      crossAxisSpacing: 10,
                                      children: [
                                        _ControlOrb(
                                          icon: Icons.wifi_rounded,
                                          active: true,
                                          activeColor: const Color(0xFF38BDF8),
                                          onTap: () {},
                                        ),
                                        _ControlOrb(
                                          icon: Icons.signal_cellular_alt_rounded,
                                          active: true,
                                          activeColor: AppColors.emerald,
                                          onTap: () {},
                                        ),
                                        _ControlOrb(
                                          icon: Icons.shield_outlined,
                                          active: true,
                                          activeColor: isLock
                                              ? AppColors.crimson
                                              : AppColors.emerald,
                                          onTap: () => c.startQuickFocus(25),
                                        ),
                                        _ControlOrb(
                                          icon: Icons.call_rounded,
                                          active: true,
                                          activeColor: const Color(0xFF22C55E),
                                          onTap: () {
                                            widget.onClose();
                                            c.launchFromLauncher(
                                              c.resolveAlwaysAllowedApp(
                                                  isMessages: false),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: LiquidGlassSurface(
                                    height: 148,
                                    borderRadius: 28,
                                    enableBlur: false,
                                    baseOpacity: 0.14,
                                    highlightOpacity: 0.42,
                                    accentGlowColor: isAudio
                                        ? AppColors.emerald
                                        : const Color(0xFF38BDF8),
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Icon(Icons.graphic_eq_rounded,
                                                size: 18,
                                                color: isAudio
                                                    ? AppColors.emerald
                                                    : Colors.white),
                                            GestureDetector(
                                              onTap: c.cycleAmbientTrack,
                                              child: Text(
                                                'Switch',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.68),
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              c.ambientTrack,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              isAudio ? 'Playing' : 'Paused',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withValues(alpha: 0.62),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                        GestureDetector(
                                          onTap: c.toggleAmbientFocusAudio,
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isAudio
                                                  ? AppColors.emerald
                                                  : Colors.white
                                                      .withValues(alpha: 0.16),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              isAudio
                                                  ? Icons.pause_rounded
                                                  : Icons.play_arrow_rounded,
                                              size: 18,
                                              color: isAudio
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Row 2: Focus Slider + Zen & Deep Focus Tiles
                            Row(
                              children: [
                                Expanded(
                                  child: LiquidGlassSurface(
                                    borderRadius: 24,
                                    enableBlur: false,
                                    baseOpacity: 0.14,
                                    highlightOpacity: 0.38,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.wb_sunny_rounded,
                                            size: 18, color: Colors.white),
                                        Expanded(
                                          child: Slider(
                                            value: _brightness,
                                            onChanged: (v) =>
                                                setState(() => _brightness = v),
                                            activeColor: Colors.white,
                                            inactiveColor: Colors.white
                                                .withValues(alpha: 0.18),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Row 3: Quick OS Style Chips
                            LiquidGlassSurface(
                              borderRadius: 24,
                              enableBlur: false,
                              baseOpacity: 0.12,
                              highlightOpacity: 0.38,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Launcher Visual Style',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${BudgetEngine.formatMinutesSeconds(summary.totalRemainingSeconds)} left',
                                        style: const TextStyle(
                                          color: AppColors.emerald,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final preset
                                          in OsLauncherPreset.values)
                                        GestureDetector(
                                          onTap: () => c.setOsPreset(preset),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: c.osPreset == preset
                                                  ? Colors.white
                                                  : Colors.white
                                                      .withValues(alpha: 0.10),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              preset.label,
                                              style: TextStyle(
                                                color: c.osPreset == preset
                                                    ? Colors.black
                                                    : Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Row 4: Action Shortcuts
                            Row(
                              children: [
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.spa_outlined,
                                    label: 'Zen Studio',
                                    color: AppColors.emerald,
                                    onTap: widget.onOpenZenStudio,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.layers_outlined,
                                    label: 'Shelf',
                                    color: Colors.white,
                                    onTap: widget.onOpenShelf,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.palette_outlined,
                                    label: 'Customize',
                                    color: c.customization.accentTheme.color,
                                    onTap: widget.onOpenWallpaperPicker,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.tune_rounded,
                                    label: 'Rules',
                                    color: Colors.white,
                                    onTap: widget.onOpenSettings,
                                  ),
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
  }
}

class _ControlOrb extends StatelessWidget {
  const _ControlOrb({
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? activeColor : Colors.white.withValues(alpha: 0.14),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 18,
        enableBlur: false,
        baseOpacity: 0.12,
        highlightOpacity: 0.36,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
