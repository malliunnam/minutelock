import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// 3-step end-to-end Onboarding flow: Welcome -> Choose Apps & Cap -> Permissions & Launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final MinuteLockController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _stepController = PageController();
  final TextEditingController _searchController = TextEditingController();
  int _step = 0;
  String _searchQuery = '';

  final Set<String> _selectedPackages = <String>{};
  int _dailyLimitMinutes = 30;
  bool _strictEnabled = true;

  @override
  void dispose() {
    _stepController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 1 && _selectedPackages.isEmpty) return;
    if (_step < 2) {
      _stepController.animateToPage(
        _step + 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.controller.completeOnboarding(
        selectedPackages: _selectedPackages,
        dailyLimitMinutes: _dailyLimitMinutes,
        strictEnabled: _strictEnabled,
      );
    }
  }

  void _prevStep() {
    if (_step > 0) {
      _stepController.animateToPage(
        _step - 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width > 560;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 430 : double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                children: [
                  // Top progress indicator + Back / Skip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_step > 0)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: _prevStep,
                          icon: const Icon(Icons.arrow_back_rounded,
                              size: 20, color: AppColors.textSecondary),
                        )
                      else
                        const SizedBox(width: 40),
                      Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _step == i ? 22 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _step == i
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                        ],
                      ),
                      TextButton(
                        onPressed: widget.controller.skipOnboardingDemo,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Expanded(
                    child: PageView(
                      controller: _stepController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (idx) => setState(() => _step = idx),
                      children: [
                        _buildWelcomeStep(),
                        _buildAppAndBudgetStep(),
                        _buildPermissionsStep(),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_step == 1 && _selectedPackages.isEmpty)
                          ? null
                          : _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor:
                            Colors.white.withValues(alpha: 0.14),
                        disabledForegroundColor:
                            Colors.white.withValues(alpha: 0.48),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      child: Text(
                        switch (_step) {
                          0 => 'Get Started  →',
                          1 => _selectedPackages.isEmpty
                              ? 'Select at least 1 app'
                              : 'Continue (${_selectedPackages.length} selected)  →',
                          _ => 'Launch MinuteLock  →',
                        },
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          // Luminous concentric flagship crest
          Center(
            child: Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.emerald.withValues(alpha: 0.24),
                    const Color(0xFF38BDF8).withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              alignment: Alignment.center,
              child: LiquidGlassSurface(
                width: 68,
                height: 68,
                borderRadius: 24,
                enableBlur: false,
                baseOpacity: 0.16,
                highlightOpacity: 0.48,
                accentGlowColor: AppColors.emerald,
                child: const Center(
                  child: Icon(
                    Icons.shield_outlined,
                    color: AppColors.emerald,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Your phone,\nwithout the trap.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 33,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.1,
              height: 1.08,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'MinuteLock replaces your noisy home screen with a calm launcher and unbreakable time locks.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _FeaturePoint(
            icon: Icons.home_outlined,
            title: '3-Screen Focus Workspace',
            subtitle:
                'Swipe Right for Focus Shelf, Left for App Library, Up for A–Z Drawer.',
          ),
          const SizedBox(height: AppSpacing.md),
          const _FeaturePoint(
            icon: Icons.timer_outlined,
            title: 'Zero-Bypass Time Locks',
            subtitle:
                'Set shared daily limits or tap any app to strictly lock it until 00:00.',
          ),
          const SizedBox(height: AppSpacing.md),
          const _FeaturePoint(
            icon: Icons.call_outlined,
            title: 'Calls & Messages Always Safe',
            subtitle:
                'Phone calls and text messages stay unlocked in every focus or Zen mode.',
          ),
        ],
      ),
    );
  }

  Widget _buildAppAndBudgetStep() {
    final allPickable = widget.controller.installedApps
        .where((a) =>
            !BudgetEngine.isAlwaysAllowedEssentialPackage(a.packageNameAndroid))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final apps = _searchQuery.isEmpty
        ? allPickable
        : allPickable
            .where((a) =>
                a.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose apps to guard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  _selectedPackages.isEmpty
                      ? 'Pick apps to guard (Calls & SMS safe)'
                      : '${_selectedPackages.length} selected • Calls & SMS safe',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _selectedPackages.isEmpty
                        ? Colors.white.withValues(alpha: 0.68)
                        : AppColors.emerald,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (_selectedPackages.isNotEmpty) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _selectedPackages.clear()),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search ${allPickable.length} installed apps...',
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.45),
                fontSize: 13,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: Colors.white.withValues(alpha: 0.65),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded,
                          size: 16, color: AppColors.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.07),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LiquidGlassSurface(
            width: double.infinity,
            borderRadius: 22,
            enableBlur: false,
            baseOpacity: 0.08,
            highlightOpacity: 0.30,
            padding: const EdgeInsets.all(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 210),
              child: apps.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Center(
                      child: Text(
                        'No matching apps found.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : SizedBox(
                    height: 200,
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 44,
                      ),
                      itemCount: apps.length,
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        final selected = _selectedPackages
                            .contains(app.packageNameAndroid);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedPackages
                                    .remove(app.packageNameAndroid);
                              } else {
                                _selectedPackages
                                    .add(app.packageNameAndroid);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.emerald
                                        .withValues(alpha: 0.75)
                                    : Colors.white
                                        .withValues(alpha: 0.10),
                              ),
                            ),
                            child: Row(
                              children: [
                                AppBadge(
                                  appName: app.name,
                                  packageName: app.packageNameAndroid,
                                  iconBytes: app.iconBytes,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    app.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 4),
                                  const Icon(Icons.check_circle,
                                      size: 15,
                                      color: AppColors.emerald),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Daily Scroll Budget',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final preset in const [
                (15, 'Strict'),
                (30, 'Balanced'),
                (45, 'Calm'),
                (60, 'Light'),
              ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: preset.$1 == 60 ? 0 : 8),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _dailyLimitMinutes = preset.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: _dailyLimitMinutes == preset.$1
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _dailyLimitMinutes == preset.$1
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                          boxShadow: _dailyLimitMinutes == preset.$1
                              ? [
                                  BoxShadow(
                                    color: Colors.white.withValues(alpha: 0.22),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${preset.$1}m',
                              style: TextStyle(
                                color: _dailyLimitMinutes == preset.$1
                                    ? Colors.black
                                    : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              preset.$2,
                              style: TextStyle(
                                color: _dailyLimitMinutes == preset.$1
                                    ? Colors.black.withValues(alpha: 0.74)
                                    : Colors.white.withValues(alpha: 0.70),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LiquidGlassSurface(
            borderRadius: 22,
            enableBlur: false,
            baseOpacity: 0.09,
            highlightOpacity: 0.34,
            accentGlowColor: _strictEnabled ? AppColors.emerald : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (_strictEnabled
                            ? AppColors.emerald
                            : AppColors.textSecondary)
                        .withValues(alpha: 0.16),
                    border: Border.all(
                      color: (_strictEnabled
                              ? AppColors.emerald
                              : Colors.white)
                          .withValues(alpha: 0.30),
                    ),
                  ),
                  child: Icon(
                    Icons.verified_user_rounded,
                    size: 18,
                    color: _strictEnabled
                        ? AppColors.emerald
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Zero-Bypass Iron Lock',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Prevents unlocking or resetting early.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _strictEnabled,
                  onChanged: (v) => setState(() => _strictEnabled = v),
                  activeThumbColor: AppColors.emerald,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsStep() {
    final permissions = widget.controller.permissions;
    final isNative = permissions.isNativeBridgeAvailable;
    final isIos = permissions.platform == 'ios';
    final grantedCount = isIos
        ? (permissions.screenTimeAuthorized ? 1 : 0)
        : (permissions.isDefaultLauncher ? 1 : 0) +
            (permissions.accessibilityEnabled ? 1 : 0) +
            (permissions.usageAccessGranted ? 1 : 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ((isIos ? grantedCount == 1 : grantedCount == 3)
                          ? AppColors.emerald
                          : AppColors.crimson)
                      .withValues(alpha: 0.16),
                  border: Border.all(
                    color: ((isIos ? grantedCount == 1 : grantedCount == 3)
                            ? AppColors.emerald
                            : AppColors.crimson)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(
                  Icons.shield_rounded,
                  size: 22,
                  color: (isIos ? grantedCount == 1 : grantedCount == 3)
                      ? AppColors.emerald
                      : AppColors.crimson,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Make it unbreakable',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    Text(
                      isNative
                          ? (isIos
                              ? (permissions.screenTimeAuthorized
                                  ? 'iOS Screen Time shield active'
                                  : 'Authorize Screen Time & pick apps')
                              : '$grantedCount of 3 system shields active')
                          : 'Web Preview • Enabled 1-tap on phones',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isIos) ...[
            _PermissionCard(
              icon: Icons.apple_rounded,
              title: 'iOS Screen Time Access',
              subtitle:
                  'Enables native FamilyControls & ManagedSettings shields.',
              granted: permissions.screenTimeAuthorized,
              isNative: isNative,
              onTap: () => widget.controller
                  .requestNativePermission(BlockerPermissionKind.screentime),
            ),
            const SizedBox(height: AppSpacing.sm),
            _PermissionCard(
              icon: Icons.apps_rounded,
              title: 'Select iOS Apps to Shield',
              subtitle: 'Choose exact apps in Apple FamilyActivityPicker.',
              granted: permissions.screenTimeAuthorized,
              isNative: isNative,
              onTap: widget.controller.openIosFamilyActivityPicker,
            ),
          ] else ...[
            _PermissionCard(
              icon: Icons.home_rounded,
              title: 'Default Home Launcher',
              subtitle: 'Set MinuteLock as your calm Home screen.',
              granted: permissions.isDefaultLauncher,
              isNative: isNative,
              onTap: () => widget.controller
                  .requestNativePermission(BlockerPermissionKind.launcher),
            ),
            const SizedBox(height: AppSpacing.sm),
            _PermissionCard(
              icon: Icons.security_rounded,
              title: 'Accessibility Deep Guard',
              subtitle: 'Blocks locked apps from recents & notifications.',
              granted: permissions.accessibilityEnabled,
              isNative: isNative,
              onTap: () => widget.controller
                  .requestNativePermission(BlockerPermissionKind.accessibility),
            ),
            const SizedBox(height: AppSpacing.sm),
            _PermissionCard(
              icon: Icons.bar_chart_rounded,
              title: 'Usage Access',
              subtitle: 'Measures real screen time accurately.',
              granted: permissions.usageAccessGranted,
              isNative: isNative,
              onTap: () => widget.controller
                  .requestNativePermission(BlockerPermissionKind.usage),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeaturePoint extends StatelessWidget {
  const _FeaturePoint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      borderRadius: 20,
      enableBlur: false,
      baseOpacity: 0.08,
      highlightOpacity: 0.30,
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.16),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 19, color: Colors.white),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 12.5,
                    height: 1.35,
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

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.isNative,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final bool isNative;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeText = granted
        ? 'Active'
        : isNative
            ? 'Enable'
            : 'Preview';
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: isNative
          ? onTap
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'This system permission is enabled on Android devices.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
      child: LiquidGlassSurface(
        borderRadius: 22,
        enableBlur: false,
        baseOpacity: 0.09,
        highlightOpacity: 0.36,
        accentGlowColor: granted ? AppColors.emerald : null,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: (granted ? AppColors.emerald : Colors.white)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (granted ? AppColors.emerald : Colors.white)
                      .withValues(alpha: 0.24),
                ),
              ),
              child: Icon(
                icon,
                size: 18,
                color: granted ? AppColors.emerald : Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: granted
                    ? AppColors.emerald.withValues(alpha: 0.18)
                    : Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: granted
                      ? AppColors.emerald.withValues(alpha: 0.40)
                      : Colors.white.withValues(alpha: 0.16),
                ),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: granted ? AppColors.emerald : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
