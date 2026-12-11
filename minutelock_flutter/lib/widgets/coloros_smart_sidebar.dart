import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// ColorOS Smart Sidebar edge handle + floating liquid glass quick-tool capsule.
class ColorOsSmartSidebar extends StatefulWidget {
  const ColorOsSmartSidebar({
    super.key,
    required this.onOpenScout,
    required this.onStartZen,
    required this.onOpenQuickNote,
    required this.onOpenWallpaper,
    required this.onOpenSettings,
    required this.onOpenPhone,
    required this.onOpenMessages,
  });

  final VoidCallback onOpenScout;
  final VoidCallback onStartZen;
  final VoidCallback onOpenQuickNote;
  final VoidCallback onOpenWallpaper;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenPhone;
  final VoidCallback onOpenMessages;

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
                message: 'Quick Focus Sidebar',
                child: Container(
                  width: 20,
                  height: 68,
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 6,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.58),
                          const Color(0xFF38BDF8).withValues(alpha: 0.65),
                          Colors.white.withValues(alpha: 0.45),
                        ],
                      ),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(999),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            LiquidGlassSurface(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              borderRadius: 26,
              enableBlur: false,
              baseOpacity: 0.14,
              highlightOpacity: 0.38,
              tintColor: const Color(0xFFE2E8F0),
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
                Container(
                  width: 22,
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                _SidebarTool(
                  icon: Icons.call_rounded,
                  label: 'Phone',
                  color: const Color(0xFF6EE7B7),
                  onTap: () {
                    setState(() => _open = false);
                    widget.onOpenPhone();
                  },
                ),
                _SidebarTool(
                  icon: Icons.chat_bubble_rounded,
                  label: 'SMS',
                  color: const Color(0xFF38BDF8),
                  onTap: () {
                    setState(() => _open = false);
                    widget.onOpenMessages();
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
