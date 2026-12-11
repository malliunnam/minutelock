import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart'
    show SystemChrome, SystemUiMode, SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'screens/app_drawer_screen.dart';
import 'screens/launcher_home_screen.dart';
import 'screens/launcher_settings_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/minutelock_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/customize_launcher_sheet.dart';
import 'widgets/ios_control_center.dart';
import 'widgets/launcher_wallpaper.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/oxygen_shelf_sheet.dart';
import 'widgets/strict_lock_shield.dart';
import 'widgets/zen_space_overlay.dart';

class LauncherScrollBehavior extends MaterialScrollBehavior {
  const LauncherScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class _SnappyPageScrollPhysics extends PageScrollPhysics {
  const _SnappyPageScrollPhysics({super.parent});

  @override
  _SnappyPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _SnappyPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 0.65,
        stiffness: 420.0,
        damping: 33.0,
      );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const MinuteLockApp());
}

class MinuteLockApp extends StatefulWidget {
  const MinuteLockApp({super.key, this.controller});

  final MinuteLockController? controller;

  @override
  State<MinuteLockApp> createState() => _MinuteLockAppState();
}

class _MinuteLockAppState extends State<MinuteLockApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final MinuteLockController _controller;
  late final bool _ownsController;
  final PageController _pageController = PageController();
  final PageController _horizontalController = PageController(initialPage: 1);
  int _pageIndex = 0;
  int _horizontalPageIndex = 1;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? MinuteLockController();
    _controller.registerHomePressedHandler(_onSystemHomePressed);
  }

  void _onSystemHomePressed() {
    _controller.setEditHomeMode(false);
    _navKey.currentState?.popUntil((route) => route.isFirst);
    _goToPage(0);
    _goToHorizontalPage(1);
  }

  @override
  void dispose() {
    _controller.registerHomePressedHandler(null);
    _pageController.dispose();
    _horizontalController.dispose();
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

  void _goToHorizontalPage(int index) {
    if (_pageIndex != 0) _goToPage(0);
    if (!_horizontalController.hasClients) return;
    _horizontalController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  bool _shelfOpening = false;

  void _openShelf(BuildContext navContext) {
    if (_shelfOpening) return;
    _shelfOpening = true;
    showOxygenShelfSheet(
      navContext,
      controller: _controller,
      onOpenSettings: () => _openSettings(navContext),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      _shelfOpening = false;
    });
  }

  void _openSettings(BuildContext navContext) {
    Navigator.of(navContext).push(
      MaterialPageRoute<void>(
        builder: (_) => LauncherSettingsScreen(controller: _controller),
      ),
    );
  }

  void _openZenStudio(BuildContext navContext) {
    showZenSpaceStudioSheet(
      navContext,
      onStartZenMinutes: _controller.startZenMode,
    );
  }

  void _openControlCenter(BuildContext navContext) {
    showIosControlCenter(
      navContext,
      controller: _controller,
      onOpenZenStudio: () => _openZenStudio(navContext),
      onOpenShelf: () => _openShelf(navContext),
      onOpenSettings: () => _openSettings(navContext),
      onOpenWallpaperPicker: () => _showWallpaperPicker(navContext),
    );
  }

  void _showWallpaperPicker(BuildContext context) {
    showCustomizeLauncherSheet(
      context,
      controller: _controller,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'MinuteLock Launcher',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const LauncherScrollBehavior(),
      theme: buildMinuteLockTheme(),
      builder: (context, appChild) {
        final mq = MediaQuery.of(context);
        final showDesktopPhoneFrame =
            kIsWeb && mq.size.width > 560 && mq.size.height > 640;
        if (!showDesktopPhoneFrame || appChild == null) {
          return appChild ?? const SizedBox.shrink();
        }
        final frameHeight = (mq.size.height - 32).clamp(620.0, 860.0);
        final frameWidth = (frameHeight * 0.468).clamp(360.0, 412.0);
        return Scaffold(
          backgroundColor: const Color(0xFF040508),
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.1,
                colors: [Color(0xFF10182E), Color(0xFF030407)],
              ),
            ),
            alignment: Alignment.center,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -3,
                  top: frameHeight * 0.20,
                  child: Container(
                    width: 3,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: -3,
                  top: frameHeight * 0.27,
                  child: Container(
                    width: 3,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  right: -3,
                  top: frameHeight * 0.24,
                  child: Container(
                    width: 3,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Container(
                  width: frameWidth,
                  height: frameHeight,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(52),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF64748B),
                        Color(0xFF1E293B),
                        Color(0xFF475569),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.30),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.80),
                        blurRadius: 54,
                        spreadRadius: 6,
                        offset: const Offset(0, 26),
                      ),
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                        blurRadius: 64,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(44),
                    child: MediaQuery(
                      data: mq.copyWith(
                        size: Size(frameWidth - 18, frameHeight - 18),
                        padding: EdgeInsets.zero,
                        viewInsets: EdgeInsets.zero,
                      ),
                      child: appChild,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      home: Builder(
        builder: (navContext) {
          return ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final width = MediaQuery.sizeOf(context).width;
              final isLockAccent = _controller.isQuickFocusActive ||
                  _controller.hasActiveTimedAppLock;

              if (!_controller.hasCompletedOnboarding) {
                return LauncherWallpaper(
                  style: _controller.wallpaperStyle,
                  isLockAccent: isLockAccent,
                  child: OnboardingScreen(controller: _controller),
                );
              }

              final lockedApp = _controller.lockedOverlayApp;
              final lockedReason = _controller.lockedOverlayReason;
              final launchNotice = _controller.lastLaunchNotice;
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
                          child: Stack(
                            children: [
                              NotificationListener<OverscrollNotification>(
                                onNotification: (notification) {
                                  if (_pageIndex == 0 &&
                                      notification.overscroll < -16 &&
                                      notification.metrics.axis ==
                                          Axis.vertical) {
                                    if (_controller
                                        .permissions.isNativeBridgeAvailable) {
                                      _controller
                                          .expandNotificationShade()
                                          .then((expanded) {
                                        if (!expanded && navContext.mounted) {
                                          _openShelf(navContext);
                                        }
                                      });
                                    } else {
                                      _openShelf(navContext);
                                    }
                                  }
                                  return false;
                                },
                                child: PageView(
                                  scrollDirection: Axis.vertical,
                                  physics: const _SnappyPageScrollPhysics(
                                    parent: ClampingScrollPhysics(),
                                  ),
                                  controller: _pageController,
                                  onPageChanged: (index) =>
                                      setState(() => _pageIndex = index),
                                  children: [
                                    PageView(
                                      physics: const _SnappyPageScrollPhysics(),
                                      controller: _horizontalController,
                                      onPageChanged: (idx) => setState(
                                          () => _horizontalPageIndex = idx),
                                      children: [
                                        RepaintBoundary(
                                          child: OxygenShelfPage(
                                            controller: _controller,
                                            onOpenSettings: () =>
                                                _openSettings(navContext),
                                            onBackHome: () =>
                                                _goToHorizontalPage(1),
                                          ),
                                        ),
                                        RepaintBoundary(
                                          child: LauncherHomeScreen(
                                            controller: _controller,
                                            onOpenDrawer: () => _goToPage(1),
                                            onOpenSettings: () =>
                                                _openSettings(navContext),
                                            onOpenWallpaperPicker: () =>
                                                _showWallpaperPicker(navContext),
                                            onJumpHorizontalPage:
                                                _goToHorizontalPage,
                                            onOpenControlCenter: () =>
                                                _openControlCenter(navContext),
                                            onOpenZenStudio: () =>
                                                _openZenStudio(navContext),
                                          ),
                                        ),
                                        RepaintBoundary(
                                          child: IosAppLibraryPage(
                                            controller: _controller,
                                            onBackHome: () =>
                                                _goToHorizontalPage(1),
                                            onOpenDrawerSearch: () =>
                                                _goToPage(1),
                                          ),
                                        ),
                                      ],
                                    ),
                                    RepaintBoundary(
                                      child: AppDrawerScreen(
                                        controller: _controller,
                                        onBackHome: () => _goToPage(0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (launchNotice != null)
                                Positioned(
                                  top: 50,
                                  left: AppSpacing.lg,
                                  right: AppSpacing.lg,
                                  child: LiquidGlassSurface(
                                    borderRadius: 18,
                                    enableBlur: false,
                                    baseOpacity: 0.22,
                                    highlightOpacity: 0.42,
                                    accentGlowColor: AppColors.emerald,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle_outline,
                                            size: 16,
                                            color: AppColors.emerald),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            launchNotice,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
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
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_controller.isZenActive)
                    ZenSpaceOverlay(
                      remainingSeconds: _controller.zenRemainingSeconds,
                      onOpenPhone: () => _controller.launchFromLauncher(
                        _controller.resolveAlwaysAllowedApp(isMessages: false),
                      ),
                      onOpenMessages: () => _controller.launchFromLauncher(
                        _controller.resolveAlwaysAllowedApp(isMessages: true),
                      ),
                    )
                  else if (lockedApp != null &&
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
                  if (!didPop) {
                    if (_pageIndex != 0) {
                      _goToPage(0);
                    } else if (_horizontalPageIndex != 1) {
                      _goToHorizontalPage(1);
                    }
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
