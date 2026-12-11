import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// Opens the flagship Full Customization Studio sheet (Look, Clock, Icons, Dock & Order).
void showCustomizeLauncherSheet(
  BuildContext context, {
  required MinuteLockController controller,
  int initialTab = 0,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return _CustomizeLauncherSheet(
        controller: controller,
        initialTab: initialTab,
      );
    },
  );
}

class _CustomizeLauncherSheet extends StatefulWidget {
  const _CustomizeLauncherSheet({
    required this.controller,
    required this.initialTab,
  });

  final MinuteLockController controller;
  final int initialTab;

  @override
  State<_CustomizeLauncherSheet> createState() =>
      _CustomizeLauncherSheetState();
}

class _CustomizeLauncherSheetState extends State<_CustomizeLauncherSheet> {
  late int _tab = widget.initialTab.clamp(0, 3);

  static const _tabs = [
    ('Look', Icons.palette_outlined),
    ('Clock', Icons.schedule_rounded),
    ('Icons', Icons.grid_view_rounded),
    ('Dock', Icons.apps_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.50,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final c = widget.controller;
            final cfg = c.customization;
            final accent = cfg.accentTheme.color;

            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF141B2D).withValues(alpha: 0.90),
                        const Color(0xFF070A12).withValues(alpha: 0.97),
                      ],
                    ),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(30)),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.24),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.26),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent.withValues(alpha: 0.18),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                size: 17,
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 11),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Customize Launcher',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  Text(
                                    'Theme, clock, widgets, grid, icons & dock',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: c.resetCustomizationToDefaults,
                              child: Text(
                                'Reset',
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4-Tab Studio Switcher
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: LiquidGlassSurface(
                          borderRadius: 999,
                          enableBlur: false,
                          baseOpacity: 0.08,
                          highlightOpacity: 0.32,
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              for (var i = 0; i < _tabs.length; i++)
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _tab = i),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _tab == i
                                            ? Colors.white
                                            : Colors.transparent,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            _tabs[i].$2,
                                            size: 13.5,
                                            color: _tab == i
                                                ? Colors.black
                                                : AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              _tabs[i].$1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: _tab == i
                                                    ? Colors.black
                                                    : AppColors.textSecondary,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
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

                      const SizedBox(height: 10),

                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 32),
                          children: [
                            if (_tab == 0) _buildLookTab(c, cfg, accent),
                            if (_tab == 1) _buildClockTab(c, cfg, accent),
                            if (_tab == 2) _buildIconsTab(c, cfg, accent),
                            if (_tab == 3)
                              _buildDockTab(context, c, cfg, accent),
                          ],
                        ),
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

  Widget _buildLookTab(
    MinuteLockController c,
    LauncherCustomization cfg,
    Color accent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionCard(
          title: 'WALLPAPER ATMOSPHERE',
          accent: accent,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final style in WallpaperStyle.values)
                _ChoicePill(
                  label: style.label,
                  selected: c.wallpaperStyle == style,
                  accent: accent,
                  leadingDot: _wallpaperSwatch(style),
                  onTap: () => c.setWallpaperStyle(style),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'LAUNCHER OS STYLE',
          accent: accent,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in OsLauncherPreset.values)
                _ChoicePill(
                  label: preset.label,
                  selected: c.osPreset == preset,
                  accent: accent,
                  onTap: () => c.setOsPreset(preset),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'ACCENT THEME COLOR',
          accent: accent,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final theme in LauncherAccentTheme.values)
                _ChoicePill(
                  label: theme.label,
                  selected: cfg.accentTheme == theme,
                  accent: theme.color,
                  leadingDot: theme.color,
                  onTap: () => c.mutateCustomization(
                      (cur) => cur.copyWith(accentTheme: theme)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'LIQUID GLASS FROST INTENSITY',
          accent: accent,
          child: Row(
            children: [
              for (final level in const [
                ('Clear', 0.7),
                ('Balanced', 1.0),
                ('Rich Frost', 1.4),
              ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: level.$1 == 'Rich Frost' ? 0 : 8),
                    child: _SegmentTile(
                      label: level.$1,
                      selected: (cfg.glassIntensity - level.$2).abs() < 0.12,
                      accent: accent,
                      onTap: () => c.mutateCustomization(
                          (cur) => cur.copyWith(glassIntensity: level.$2)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClockTab(
    MinuteLockController c,
    LauncherCustomization cfg,
    Color accent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionCard(
          title: 'HERO CLOCK TYPOGRAPHY',
          accent: accent,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final style in LauncherClockStyle.values)
                _ChoicePill(
                  label: style.label,
                  selected: cfg.clockStyle == style,
                  accent: accent,
                  onTap: () => c.mutateCustomization(
                      (cur) => cur.copyWith(clockStyle: style)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'HOME SCREEN MODULES',
          accent: accent,
          child: Column(
            children: [
              _ToggleRow(
                icon: Icons.access_time_rounded,
                title: '24-Hour Clock',
                subtitle: 'Off uses 12-hour AM/PM clock',
                value: cfg.use24HourClock,
                accent: accent,
                onChanged: (v) => c.mutateCustomization(
                    (cur) => cur.copyWith(use24HourClock: v)),
              ),
              const SizedBox(height: 8),
              _ToggleRow(
                icon: Icons.donut_large_rounded,
                title: 'Focus Budget Ring',
                subtitle: 'Circular daily screen-time gauge beside clock',
                value: cfg.showBudgetGauge,
                accent: accent,
                onChanged: (v) => c.mutateCustomization(
                    (cur) => cur.copyWith(showBudgetGauge: v)),
              ),
              const SizedBox(height: 8),
              _ToggleRow(
                icon: Icons.widgets_outlined,
                title: 'Vault & Atomic Widgets',
                subtitle: 'ColorOS 2x2 Vault folder & OriginOS habit cards',
                value: cfg.showWidgetsRow,
                accent: accent,
                onChanged: (v) => c.mutateCustomization(
                    (cur) => cur.copyWith(showWidgetsRow: v)),
              ),
              const SizedBox(height: 8),
              _ToggleRow(
                icon: Icons.dock_rounded,
                title: 'Floating Bottom Dock',
                subtitle: 'Frosted quick-launch glass dock at bottom',
                value: cfg.showDockBar,
                accent: accent,
                onChanged: (v) => c.mutateCustomization(
                    (cur) => cur.copyWith(showDockBar: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIconsTab(
    MinuteLockController c,
    LauncherCustomization cfg,
    Color accent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionCard(
          title: 'HOME GRID COLUMNS',
          accent: accent,
          child: Row(
            children: [
              for (final cols in const [3, 4, 5])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: cols == 5 ? 0 : 8),
                    child: _SegmentTile(
                      label: '$cols × Grid',
                      selected: cfg.gridColumns == cols,
                      accent: accent,
                      onTap: () => c.mutateCustomization(
                          (cur) => cur.copyWith(gridColumns: cols)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'ICON SIZE',
          accent: accent,
          child: Row(
            children: [
              for (final sz in LauncherIconSize.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: sz == LauncherIconSize.large ? 0 : 8),
                    child: _SegmentTile(
                      label: sz.label,
                      selected: cfg.iconSize == sz,
                      accent: accent,
                      onTap: () => c.mutateCustomization(
                          (cur) => cur.copyWith(iconSize: sz)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'ICON SHAPE',
          accent: accent,
          child: Row(
            children: [
              for (final shape in LauncherIconShape.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: shape == LauncherIconShape.rounded ? 0 : 8),
                    child: _SegmentTile(
                      label: shape.label,
                      selected: cfg.iconShape == shape,
                      accent: accent,
                      onTap: () => c.mutateCustomization(
                          (cur) => cur.copyWith(iconShape: shape)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'ICON LABELS & ARRANGEMENT',
          accent: accent,
          child: Column(
            children: [
              _ToggleRow(
                icon: Icons.label_outline_rounded,
                title: 'Show App Labels on Home',
                subtitle: 'Hide labels for a ultra-minimal icon canvas',
                value: cfg.showHomeLabels,
                accent: accent,
                onChanged: (v) => c.mutateCustomization(
                    (cur) => cur.copyWith(showHomeLabels: v)),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    c.setEditHomeMode(true);
                  },
                  icon: const Icon(Icons.open_with_rounded, size: 17),
                  label: const Text(
                    'Rearrange Home Icons (Drag & Drop)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDockTab(
    BuildContext context,
    MinuteLockController c,
    LauncherCustomization cfg,
    Color accent,
  ) {
    final sortedApps = List<InstalledApp>.from(c.installedApps)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final dockSet = cfg.dockPackages.toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionCard(
          title: 'CUSTOMIZE DOCK APPS (${dockSet.length}/5 PINNED)',
          accent: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tap any app below to pin or remove it from your bottom frosted dock (minimum 2, max 5 apps).',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              for (final app in sortedApps) ...[
                Builder(
                  builder: (context) {
                    final inDock = dockSet.contains(app.packageNameAndroid);
                    return GestureDetector(
                      onTap: () => c.toggleDockApp(app.packageNameAndroid),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: inDock
                              ? accent.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: inDock
                                ? accent.withValues(alpha: 0.55)
                                : Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Row(
                          children: [
                            AppBadge(
                              appName: app.name,
                              packageName: app.packageNameAndroid,
                              iconBytes: app.iconBytes,
                              size: 36,
                              iconShape: cfg.iconShape,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    inDock
                                        ? 'Pinned to Bottom Dock'
                                        : 'Tap to add to Dock',
                                    style: TextStyle(
                                      color: inDock
                                          ? accent
                                          : AppColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              inDock
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                              size: 20,
                              color: inDock ? accent : AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static Color _wallpaperSwatch(WallpaperStyle style) => switch (style) {
        WallpaperStyle.iosLiquidGlass => const Color(0xFF38BDF8),
        WallpaperStyle.midnightAurora => const Color(0xFF818CF8),
        WallpaperStyle.nothingMatrix => const Color(0xFFEB0028),
        WallpaperStyle.emeraldDusk => const Color(0xFF10B981),
        WallpaperStyle.pureOled => const Color(0xFF1F2937),
      };
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.accent,
    required this.child,
  });

  final String title;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      borderRadius: 24,
      enableBlur: false,
      baseOpacity: 0.09,
      highlightOpacity: 0.34,
      accentGlowColor: accent,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.62),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
    this.leadingDot,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final Color? leadingDot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingDot != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: leadingDot,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                selected ? Colors.white : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: (value ? accent : Colors.white).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: (value ? accent : Colors.white).withValues(alpha: 0.25),
            ),
          ),
          child: Icon(
            icon,
            size: 16,
            color: value ? accent : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.58),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: accent,
        ),
      ],
    );
  }
}
