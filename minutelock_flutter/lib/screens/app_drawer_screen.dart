import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/lock_duration_sheet.dart';
import '../widgets/tactile_app_tile.dart';

enum _DrawerFilter { all, guarded, locked, library }

/// Full-page iOS App Library screen shown when swiping left from Home (Page 2).
class IosAppLibraryPage extends StatelessWidget {
  const IosAppLibraryPage({
    super.key,
    required this.controller,
    required this.onBackHome,
    required this.onOpenDrawerSearch,
  });

  final MinuteLockController controller;
  final VoidCallback onBackHome;
  final VoidCallback onOpenDrawerSearch;

  @override
  Widget build(BuildContext context) {
    final allApps = List<InstalledApp>.from(controller.installedApps)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onBackHome,
                  child: Row(
                    children: [
                      LiquidGlassSurface(
                        borderRadius: 999,
                        enableBlur: false,
                        baseOpacity: 0.10,
                        highlightOpacity: 0.34,
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'App Library',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              '4 Collections • ${allApps.length} Apps',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onOpenDrawerSearch,
                child: LiquidGlassSurface(
                  borderRadius: 999,
                  enableBlur: false,
                  baseOpacity: 0.11,
                  highlightOpacity: 0.36,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_rounded, size: 14, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        'Search',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: IosAppLibraryGrid(
              controller: controller,
              apps: allApps,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onBackHome,
                child: Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.42),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onBackHome,
                child: Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.42),
                  ),
                ),
              ),
              Container(
                width: 18,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hybrid OxygenOS/ColorOS A-Z App Drawer + iOS App Library.
class AppDrawerScreen extends StatefulWidget {
  const AppDrawerScreen({
    super.key,
    required this.controller,
    required this.onBackHome,
  });

  final MinuteLockController controller;
  final VoidCallback onBackHome;

  @override
  State<AppDrawerScreen> createState() => _AppDrawerScreenState();
}

class _AppDrawerScreenState extends State<AppDrawerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _gridScrollController = ScrollController();
  final PageController _drawerPageController = PageController();
  String _query = '';
  _DrawerFilter _filter = _DrawerFilter.all;
  String? _activeIndexLetter;
  List<InstalledApp>? _cachedSource;
  List<InstalledApp> _sortedApps = const [];

  @override
  void dispose() {
    _searchController.dispose();
    _gridScrollController.dispose();
    _drawerPageController.dispose();
    super.dispose();
  }

  List<InstalledApp> _getSortedApps(List<InstalledApp> source) {
    if (!identical(_cachedSource, source)) {
      _cachedSource = source;
      _sortedApps = List<InstalledApp>.from(source)
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return _sortedApps;
  }

  void _jumpToLetter(String letter, List<InstalledApp> apps,
      {bool animate = true}) {
    if (_activeIndexLetter != letter) {
      setState(() => _activeIndexLetter = letter);
    }
    final idx = apps.indexWhere(
      (a) => a.name.toUpperCase().startsWith(letter),
    );
    if (idx != -1 && _gridScrollController.hasClients) {
      final row = idx ~/ 4;
      final offset = (row * 102.0).clamp(
        0.0,
        _gridScrollController.position.maxScrollExtent,
      );
      if (animate) {
        _gridScrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
        );
      } else {
        _gridScrollController.jumpTo(offset);
      }
    }
    Future.delayed(const Duration(milliseconds: 550), () {
      if (mounted && _activeIndexLetter == letter) {
        setState(() => _activeIndexLetter = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final allApps = _getSortedApps(controller.installedApps);

    final filtered = allApps.where((app) {
      if (_query.isNotEmpty &&
          !app.name.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      if (_filter == _DrawerFilter.guarded) {
        return controller.isPackageMonitored(app.packageNameAndroid);
      }
      if (_filter == _DrawerFilter.locked) {
        return controller.getPackageLockReason(app.packageNameAndroid).isLocked;
      }
      return true;
    }).toList();

    final showLibrary =
        controller.drawerViewMode == DrawerViewMode.library && _query.isEmpty;

    final availableLetters = {
      for (final app in filtered)
        if (app.name.isNotEmpty) app.name[0].toUpperCase(),
    }.toList()
      ..sort();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.md),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: GestureDetector(
              onTap: widget.onBackHome,
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back to Home',
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onBackHome,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 26,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onTapOutside: (_) {},
                    onChanged: (val) => setState(() => _query = val.trim()),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search ${allApps.length} apps...',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  size: 17, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.14),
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
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // iOS App Library vs Grid Switch + All/Locked Filter
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LiquidGlassSurface(
                        borderRadius: 999,
                        enableBlur: false,
                        baseOpacity: 0.08,
                        highlightOpacity: 0.32,
                        padding: const EdgeInsets.all(3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ModePill(
                              label: 'Grid',
                              selected: controller.drawerViewMode ==
                                  DrawerViewMode.grid,
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                controller
                                    .setDrawerViewMode(DrawerViewMode.grid);
                              },
                            ),
                            const SizedBox(width: 3),
                            _ModePill(
                              label: 'Library',
                              selected: controller.drawerViewMode ==
                                  DrawerViewMode.library,
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                controller
                                    .setDrawerViewMode(DrawerViewMode.library);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      LiquidGlassSurface(
                        borderRadius: 999,
                        enableBlur: false,
                        baseOpacity: 0.08,
                        highlightOpacity: 0.32,
                        padding: const EdgeInsets.all(3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final entry in const [
                              (_DrawerFilter.all, 'All'),
                              (_DrawerFilter.guarded, 'Guarded'),
                              (_DrawerFilter.locked, 'Locked'),
                              (_DrawerFilter.library, 'Categories'),
                            ])
                              Padding(
                                padding: EdgeInsets.only(
                                    left:
                                        entry.$1 == _DrawerFilter.all ? 0 : 3),
                                child: _ModePill(
                                  label: entry.$2,
                                  selected: _filter == entry.$1,
                                  onTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    setState(() => _filter = entry.$1);
                                    if (_drawerPageController.hasClients) {
                                      _drawerPageController.animateToPage(
                                        entry.$1 == _DrawerFilter.library
                                            ? 1
                                            : 0,
                                        duration:
                                            const Duration(milliseconds: 240),
                                        curve: Curves.easeOutCubic,
                                      );
                                    }
                                  },
                                ),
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

          const SizedBox(height: AppSpacing.sm),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _filter == _DrawerFilter.locked
                          ? 'No apps locked yet.\nLong-press any app to Lock Strictly.'
                          : _filter == _DrawerFilter.guarded
                              ? 'No guarded apps selected.'
                              : 'No matching apps.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.58),
                        height: 1.4,
                      ),
                    ),
                  )
                : PageView(
                    controller: _drawerPageController,
                    onPageChanged: (page) {
                      setState(() {
                        _filter = page == 1
                            ? _DrawerFilter.library
                            : (_filter == _DrawerFilter.library
                                ? _DrawerFilter.all
                                : _filter);
                      });
                    },
                    children: [
                      showLibrary
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: IosAppLibraryGrid(
                                controller: controller,
                                apps: filtered,
                              ),
                            )
                          : Stack(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: GridView.builder(
                                  controller: _gridScrollController,
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.only(bottom: 24),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    mainAxisSpacing: 18,
                                    crossAxisSpacing: 8,
                                    childAspectRatio: 0.80,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final app = filtered[index];
                                    final reason = controller
                                        .getPackageLockReason(
                                            app.packageNameAndroid);
                                    final isLocked = reason.isLocked;
                                    final isMonitored =
                                        controller.isPackageMonitored(
                                            app.packageNameAndroid);

                                    return TactileAppTile(
                                      app: app,
                                      iconSize: 52,
                                      iconShape:
                                          controller.customization.iconShape,
                                      isLocked: isLocked,
                                      remainingSeconds:
                                          reason.remainingSeconds,
                                      onTap: () =>
                                          controller.launchFromLauncher(app),
                                      onLongPress: () => showDrawerAppMenu(
                                        context,
                                        controller: controller,
                                        app: app,
                                        isLocked: isLocked,
                                        isMonitored: isMonitored,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              // Smooth Right-Edge A-Z Fast Scroller (large app lists)
                              if (filtered.length > 20 &&
                                  availableLetters.length > 2)
                                SizedBox(
                                  width: 26,
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      void handleScrub(double localDy) {
                                        final itemCount = availableLetters.length;
                                        if (itemCount == 0 ||
                                            constraints.maxHeight <= 0) {
                                          return;
                                        }
                                        final ratio = (localDy /
                                                constraints.maxHeight)
                                            .clamp(0.0, 0.999);
                                        final idx =
                                            (ratio * itemCount).floor();
                                        _jumpToLetter(
                                          availableLetters[idx],
                                          filtered,
                                          animate: false,
                                        );
                                      }

                                      return GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onVerticalDragDown: (d) =>
                                            handleScrub(d.localPosition.dy),
                                        onVerticalDragUpdate: (d) =>
                                            handleScrub(d.localPosition.dy),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            for (final ch in availableLetters)
                                              GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => _jumpToLetter(
                                                    ch, filtered),
                                                child: Text(
                                                  ch,
                                                  style: TextStyle(
                                                    color:
                                                        _activeIndexLetter == ch
                                                            ? AppColors.emerald
                                                            : Colors.white
                                                                .withValues(
                                                                    alpha:
                                                                        0.54),
                                                    fontSize: 10.5,
                                                    fontWeight:
                                                        _activeIndexLetter == ch
                                                            ? FontWeight.w800
                                                            : FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                          if (_activeIndexLetter != null)
                            Center(
                              child: LiquidGlassSurface(
                                width: 64,
                                height: 64,
                                borderRadius: 20,
                                enableBlur: false,
                                baseOpacity: 0.22,
                                highlightOpacity: 0.44,
                                child: Center(
                                  child: Text(
                                    _activeIndexLetter!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: IosAppLibraryGrid(
                          controller: controller,
                          apps: filtered,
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

/// Genuine iOS App Library grid: 3 large direct icons + 2x2 mini cluster in slot 4.
class IosAppLibraryGrid extends StatelessWidget {
  const IosAppLibraryGrid({
    super.key,
    required this.controller,
    required this.apps,
  });

  final MinuteLockController controller;
  final List<InstalledApp> apps;

  @override
  Widget build(BuildContext context) {
    final grouped = <AppLibraryCategory, List<InstalledApp>>{};
    for (final app in apps) {
      final cat = AppLibraryCategory.classify(app);
      grouped.putIfAbsent(cat, () => []).add(app);
    }

    final categories = grouped.entries.toList();
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.88,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final entry = categories[index];
        final list = entry.value;
        final showMiniCluster = list.length > 4;
        final largeApps =
            showMiniCluster ? list.take(3).toList() : list.take(4).toList();
        final overflowApps = showMiniCluster
            ? list.skip(3).take(4).toList()
            : const <InstalledApp>[];
        final accent = _categoryAccent(entry.key);

        return GestureDetector(
          onTap: () => _showLibraryCategorySheet(
            context,
            category: entry.key,
            apps: list,
          ),
          child: LiquidGlassSurface(
            borderRadius: 26,
            enableBlur: false,
            baseOpacity: 0.11,
            highlightOpacity: 0.40,
            accentGlowColor: accent,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      for (final app in largeApps)
                        _LibraryAppTile(
                          controller: controller,
                          app: app,
                        ),
                      if (overflowApps.isNotEmpty)
                        IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: GridView.count(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              crossAxisCount: 2,
                              mainAxisSpacing: 3,
                              crossAxisSpacing: 3,
                              children: [
                                for (final app in overflowApps)
                                  AppBadge(
                                    appName: app.name,
                                    packageName: app.packageNameAndroid,
                                    iconBytes: app.iconBytes,
                                    size: 16,
                                    iconShape:
                                        controller.customization.iconShape,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        '${list.length}',
                        style: TextStyle(
                          color: accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Color _categoryAccent(AppLibraryCategory category) =>
      switch (category) {
        AppLibraryCategory.socialAndVideo => AppColors.crimson,
        AppLibraryCategory.essentials => AppColors.emerald,
        AppLibraryCategory.productivity => const Color(0xFF38BDF8),
        AppLibraryCategory.mediaAndWeb => AppColors.amber,
      };

  void _showLibraryCategorySheet(
    BuildContext context, {
    required AppLibraryCategory category,
    required List<InstalledApp> apps,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (dialogCtx) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => Navigator.of(dialogCtx).pop(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: () {},
                      child: LiquidGlassSurface(
                        borderRadius: 32,
                        enableBlur: false,
                        baseOpacity: 0.16,
                        highlightOpacity: 0.44,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                const SizedBox(width: 24),
                                Expanded(
                                  child: Text(
                                    category.title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.of(dialogCtx).pop(),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: apps.length,
                              itemBuilder: (_, i) {
                                final app = apps[i];
                                final reason = controller
                                    .getPackageLockReason(app.packageNameAndroid);
                                return TactileAppTile(
                                  app: app,
                                  iconSize: 50,
                                  isLocked: reason.isLocked,
                                  remainingSeconds: reason.remainingSeconds,
                                  onTap: () {
                                    Navigator.of(dialogCtx).pop();
                                    controller.launchFromLauncher(app);
                                  },
                                  onLongPress: () {
                                    Navigator.of(dialogCtx).pop();
                                    showDrawerAppMenu(
                                      context,
                                      controller: controller,
                                      app: app,
                                      isLocked: reason.isLocked,
                                      isMonitored: controller.isPackageMonitored(
                                          app.packageNameAndroid),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _LibraryAppTile extends StatelessWidget {
  const _LibraryAppTile({
    required this.controller,
    required this.app,
  });

  final MinuteLockController controller;
  final InstalledApp app;

  @override
  Widget build(BuildContext context) {
    final reason = controller.getPackageLockReason(app.packageNameAndroid);
    return GestureDetector(
      onTap: () => controller.launchFromLauncher(app),
      onLongPress: () => showDrawerAppMenu(
        context,
        controller: controller,
        app: app,
        isLocked: reason.isLocked,
        isMonitored: controller.isPackageMonitored(app.packageNameAndroid),
      ),
      child: Center(
        child: AppBadge(
          appName: app.name,
          packageName: app.packageNameAndroid,
          iconBytes: app.iconBytes,
          isLocked: reason.isLocked,
          remainingSeconds: reason.remainingSeconds,
          size: 46,
          iconShape: controller.customization.iconShape,
        ),
      ),
    );
  }
}

void showDrawerAppMenu(
  BuildContext context, {
  required MinuteLockController controller,
  required InstalledApp app,
  required bool isLocked,
  required bool isMonitored,
}) {
  final isEssential = controller.isPackageEssential(app.packageNameAndroid);
  final isAlwaysAllowed =
      BudgetEngine.isAlwaysAllowedEssentialPackage(app.packageNameAndroid);

  showFrostedGlassBottomSheet<void>(
    context,
    accentColor: isAlwaysAllowed ? AppColors.emerald : Colors.white,
    builder: (sheetCtx) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBadge(
                appName: app.name,
                packageName: app.packageNameAndroid,
                iconBytes: app.iconBytes,
                isLocked: isLocked,
                size: 40,
              ),
              const SizedBox(width: 12),
              Text(
                app.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isAlwaysAllowed)
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.verified_user_outlined,
                  color: AppColors.emerald),
              title: Text('Always Allowed in Every Mode'),
              subtitle:
                  Text('Phone calls & text messages can never be blocked.'),
            )
          else if (!isLocked)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.lock_outline, color: AppColors.crimson),
              title: const Text('Lock App Strictly (Zero Bypass)'),
              subtitle: const Text('Cannot unlock until timer ends'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                showLockDurationSheet(
                  context,
                  appName: app.name,
                  onLockMinutes: (mins) =>
                      controller.lockInstalledAppForMinutes(app, mins),
                );
              },
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              isEssential ? Icons.push_pin : Icons.push_pin_outlined,
              color: AppColors.textSecondary,
            ),
            title: Text(isEssential ? 'Unpin from Home' : 'Pin to Home'),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              controller.toggleEssentialPin(app.packageNameAndroid);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              controller.activeDockPackages.contains(app.packageNameAndroid)
                  ? Icons.dock_rounded
                  : Icons.add_to_home_screen_rounded,
              color: AppColors.emerald,
            ),
            title: Text(
              controller.activeDockPackages.contains(app.packageNameAndroid)
                  ? 'Remove from Bottom Dock'
                  : 'Pin to Bottom Dock',
            ),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              controller.toggleDockApp(app.packageNameAndroid);
            },
          ),
          if (controller.permissions.isNativeBridgeAvailable) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline_rounded,
                  color: AppColors.textSecondary),
              title: const Text('App Info'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                controller.openAppInfo(app.packageNameAndroid);
              },
            ),
            if (!isAlwaysAllowed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.crimson),
                title: const Text('Uninstall App'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  controller.uninstallApp(app.packageNameAndroid);
                },
              ),
          ],
        ],
      );
    },
  );
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white.withValues(alpha: 0.80),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
