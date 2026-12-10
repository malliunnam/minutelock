import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Opens a crystal-clear, scannable guide explaining every launcher feature
/// with one-tap "Try" shortcuts so users understand gestures immediately.
void showLauncherGuideSheet(
  BuildContext context, {
  required VoidCallback onOpenShelf,
  required VoidCallback onOpenLibrary,
  required VoidCallback onOpenDrawer,
  required VoidCallback onOpenControlCenter,
  required VoidCallback onOpenZenStudio,
  required VoidCallback onStartRearrange,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.80,
        minChildSize: 0.50,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF141B2D).withValues(alpha: 0.88),
                      const Color(0xFF070A12).withValues(alpha: 0.97),
                    ],
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.28),
                      width: 1.1,
                    ),
                  ),
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Launcher Guide',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Every gesture & unbreakable lock feature explained.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(Icons.close_rounded,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GuideCard(
                      icon: Icons.swap_horiz_rounded,
                      accentColor: const Color(0xFF38BDF8),
                      title: '1. Three Swipeable Home Pages',
                      description:
                          'Swipe Right for OxygenOS Shelf (Scout search, time saved & notes). Swipe Left for iOS App Library folders.',
                      actionLabel: 'Open Shelf',
                      onAction: () {
                        Navigator.of(sheetCtx).pop();
                        onOpenShelf();
                      },
                      secondaryLabel: 'App Library',
                      onSecondary: () {
                        Navigator.of(sheetCtx).pop();
                        onOpenLibrary();
                      },
                    ),
                    const SizedBox(height: 10),
                    _GuideCard(
                      icon: Icons.apps_rounded,
                      accentColor: AppColors.emerald,
                      title: '2. Swipe Up for A–Z App Drawer',
                      description:
                          'Swipe up anywhere (or tap All Apps) to search all apps, scrub A–Z on the right, or long-press any app to strictly lock it.',
                      actionLabel: 'All Apps',
                      onAction: () {
                        Navigator.of(sheetCtx).pop();
                        onOpenDrawer();
                      },
                    ),
                    const SizedBox(height: 10),
                    _GuideCard(
                      icon: Icons.tune_rounded,
                      accentColor: const Color(0xFFA78BFA),
                      title: '3. iOS Control Center & OS Styles',
                      description:
                          'Tap "Control" (or top-right status icons) to toggle Ambient Soundscape, Focus Lock, or switch between iOS, OxygenOS, ColorOS, and OriginOS styles.',
                      actionLabel: 'Control Center',
                      onAction: () {
                        Navigator.of(sheetCtx).pop();
                        onOpenControlCenter();
                      },
                    ),
                    const SizedBox(height: 10),
                    _GuideCard(
                      icon: Icons.spa_outlined,
                      accentColor: AppColors.emerald,
                      title: '4. OxygenOS Zen Space & Deep Lock',
                      description:
                          'Tap the Focus Ring (right of the clock) to hard-lock distracting apps, or open Zen Studio for distraction-free focus timers.',
                      actionLabel: 'Zen Studio',
                      onAction: () {
                        Navigator.of(sheetCtx).pop();
                        onOpenZenStudio();
                      },
                    ),
                    const SizedBox(height: 10),
                    _GuideCard(
                      icon: Icons.open_with_rounded,
                      accentColor: AppColors.amber,
                      title: '5. Move Icons + Calls & SMS Safe',
                      description:
                          'Tap below to drag & drop Home icons into any slot. Even when locked or in Zen Space, Phone Calls and Text Messages always work.',
                      actionLabel: 'Move Icons',
                      onAction: () {
                        Navigator.of(sheetCtx).pop();
                        onStartRearrange();
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      borderRadius: 22,
      enableBlur: false,
      baseOpacity: 0.10,
      highlightOpacity: 0.34,
      accentGlowColor: accentColor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _TryPill(
                label: actionLabel,
                accentColor: accentColor,
                onTap: onAction,
              ),
              if (secondaryLabel != null && onSecondary != null)
                _TryPill(
                  label: secondaryLabel!,
                  accentColor: Colors.white,
                  onTap: onSecondary!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TryPill extends StatelessWidget {
  const _TryPill({
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.45),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
