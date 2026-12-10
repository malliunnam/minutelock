import 'package:material_ui/material_ui.dart';

import 'screens/app_drawer_screen.dart';
import 'screens/launcher_home_screen.dart';
import 'screens/launcher_settings_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/minutelock_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/launcher_wallpaper.dart';
import 'widgets/strict_lock_shield.dart';

void main() {
  runApp(const MinuteLockApp());
}

class MinuteLockApp extends StatefulWidget {
  const MinuteLockApp({super.key, this.controller});

  final MinuteLockController? controller;

  @override
  State<MinuteLockApp> createState() => _MinuteLockAppState();
}

class _MinuteLockAppState extends State<MinuteLockApp> {
  late final MinuteLockController _controller;
  late final bool _ownsController;
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? MinuteLockController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MinuteLock Launcher',
      debugShowCheckedModeBanner: false,
      theme: buildMinuteLockTheme(),
      home: Builder(
        builder: (navContext) {
          return ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              if (!_controller.hasCompletedOnboarding) {
                return LauncherWallpaper(
                  style: _controller.wallpaperStyle,
                  child: OnboardingScreen(controller: _controller),
                );
              }

              final lockedApp = _controller.lockedOverlayApp;
              final lockedReason = _controller.lockedOverlayReason;
              final launchNotice = _controller.lastLaunchNotice;
              final isLockAccent =
                  _controller.isQuickFocusActive || _controller.hasActiveTimedAppLock;
              final width = MediaQuery.sizeOf(context).width;
              final isWideViewport = width > 560;

              final content = Stack(
                children: [
                  Scaffold(
                    backgroundColor: Colors.transparent,
                    body: SafeArea(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWideViewport ? 430 : double.infinity,
                          ),
                          child: Column(
                            children: [
                              if (launchNotice != null)
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 0),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline,
                                          size: 16, color: AppColors.emerald),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          launchNotice,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _controller.clearLaunchNotice,
                                        child: const Icon(Icons.close,
                                            size: 15,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              Expanded(
                                child: PageView(
                                  scrollDirection: Axis.vertical,
                                  controller: _pageController,
                                  onPageChanged: (index) =>
                                      setState(() => _pageIndex = index),
                                  children: [
                                    LauncherHomeScreen(
                                      controller: _controller,
                                      onOpenDrawer: () => _goToPage(1),
                                      onOpenSettings: () {
                                        Navigator.of(navContext).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                LauncherSettingsScreen(
                                              controller: _controller,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    AppDrawerScreen(
                                      controller: _controller,
                                      onBackHome: () => _goToPage(0),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (lockedApp != null &&
                      lockedReason != null &&
                      lockedReason.isLocked)
                    StrictLockShield(
                      app: lockedApp,
                      reason: lockedReason,
                      strictConfig: _controller.strictConfig,
                      streakDays: _controller.streakDays,
                      onDismiss: _controller.dismissLockedOverlay,
                      onEmergencyUnlock: _controller.activateEmergencyUnlock,
                    ),
                ],
              );

              return PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop && _pageIndex != 0) {
                    _goToPage(0);
                  }
                },
                child: LauncherWallpaper(
                  style: _controller.wallpaperStyle,
                  isLockAccent: isLockAccent,
                  child: content,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
