import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// ColorOS Smart Sidebar edge handle + floating quick-tool capsule.
class ColorOsSmartSidebar extends StatefulWidget {
  const ColorOsSmartSidebar({
    super.key,
    required this.onOpenScout,
    required this.onStartZen,
    required this.onOpenQuickNote,
    required this.onOpenWallpaper,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenScout;
  final VoidCallback onStartZen;
  final VoidCallback onOpenQuickNote;
  final VoidCallback onOpenWallpaper;
  final VoidCallback onOpenSettings;

  @override
  State<ColorOsSmartSidebar> createState() => _ColorOsSmartSidebarState();
}

class _ColorOsSmartSidebarState extends State<ColorOsSmartSidebar> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 0,
      top: 165,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_open)
            GestureDetector(
              onTap: () => setState(() => _open = true),
              onHorizontalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -100) {
                  setState(() => _open = true);
                }
              },
              child: Tooltip(
                message: 'Smart Sidebar',
                child: Container(
                  width: 14,
                  height: 54,
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10141E).withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SidebarTool(
                    icon: Icons.search_rounded,
                    label: 'Scout',
                    onTap: () {
                      setState(() => _open = false);
                      widget.onOpenScout();
                    },
                  ),
                  _SidebarTool(
                    icon: Icons.spa_outlined,
                    label: 'Zen',
                    color: AppColors.emerald,
                    onTap: () {
                      setState(() => _open = false);
                      widget.onStartZen();
                    },
                  ),
                  _SidebarTool(
                    icon: Icons.edit_note_rounded,
                    label: 'Note',
                    onTap: () {
                      setState(() => _open = false);
                      widget.onOpenQuickNote();
                    },
                  ),
                  _SidebarTool(
                    icon: Icons.wallpaper_rounded,
                    label: 'Style',
                    onTap: () {
                      setState(() => _open = false);
                      widget.onOpenWallpaper();
                    },
                  ),
                  _SidebarTool(
                    icon: Icons.tune_rounded,
                    label: 'Rules',
                    onTap: () {
                      setState(() => _open = false);
                      widget.onOpenSettings();
                    },
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => setState(() => _open = false),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarTool extends StatelessWidget {
  const _SidebarTool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
