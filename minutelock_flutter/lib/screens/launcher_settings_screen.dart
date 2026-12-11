import 'package:material_ui/material_ui.dart';

import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/launcher_wallpaper.dart';
import '../widgets/liquid_glass.dart';
import 'budgets_screen.dart';
import 'insights_screen.dart';
import 'schedules_screen.dart';

/// Refined Settings screen matching the Obsidian monochrome design system.
class LauncherSettingsScreen extends StatefulWidget {
  const LauncherSettingsScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  State<LauncherSettingsScreen> createState() => _LauncherSettingsScreenState();
}

class _LauncherSettingsScreenState extends State<LauncherSettingsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWideViewport = width > 560;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isAnyLockActive = widget.controller.isAnyLockActive;
        return LauncherWallpaper(
          style: widget.controller.wallpaperStyle,
          isLockAccent: isAnyLockActive,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWideViewport ? 420 : double.infinity,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xs, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_rounded,
                                size: 20, color: AppColors.textSecondary),
                          ),
                          const Expanded(
                            child: Text(
                              'Settings',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: isAnyLockActive
                                ? null
                                : widget.controller.resetDemoDay,
                            icon: Icon(
                              isAnyLockActive ? Icons.lock : Icons.refresh,
                              size: 15,
                              color: isAnyLockActive
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                            label: Text(
                              isAnyLockActive ? 'Locked' : 'Reset Day',
                              style: TextStyle(
                                color: isAnyLockActive
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      child: LiquidGlassSurface(
                        borderRadius: 999,
                        enableBlur: false,
                        baseOpacity: 0.10,
                        highlightOpacity: 0.34,
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            for (final entry in const [
                              (0, 'Budgets'),
                              (1, 'Strict Rules'),
                              (2, 'Insights'),
                            ])
                              Expanded(
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                  onTap: () => setState(() => _tab = entry.$1),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _tab == entry.$1
                                          ? AppColors.textPrimary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.pill),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      entry.$2,
                                      style: TextStyle(
                                        color: _tab == entry.$1
                                            ? AppColors.bg
                                            : AppColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: IndexedStack(
                        index: _tab,
                        children: [
                          BudgetsScreen(controller: widget.controller),
                          SchedulesScreen(controller: widget.controller),
                          InsightsScreen(controller: widget.controller),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        );
      },
    );
  }
}
