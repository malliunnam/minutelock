import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/lock_duration_sheet.dart';
import '../widgets/tactile_app_tile.dart';

enum _DrawerFilter { all, locked }

/// Hybrid Pixel 4-column App Drawer + iOS App Library (Smart Category Folders).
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
  String _query = '';
  _DrawerFilter _filter = _DrawerFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final allApps = List<InstalledApp>.from(controller.installedApps)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final pinnedStrip = controller.essentialApps.take(4).toList();

    final filtered = allApps.where((app) {
      if (_query.isNotEmpty &&
          !app.name.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      if (_filter == _DrawerFilter.locked) {
        return controller.getPackageLockReason(app.packageNameAndroid).isLocked;
      }
      return true;
    }).toList();

    final showLibrary =
        controller.drawerViewMode == DrawerViewMode.library && _query.isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
      child: Column(
        children: [
          GestureDetector(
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

          Row(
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
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // iOS App Library vs Grid Switch + All/Locked Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _ModePill(
                    label: 'Grid',
                    selected:
                        controller.drawerViewMode == DrawerViewMode.grid,
                    onTap: () =>
                        controller.setDrawerViewMode(DrawerViewMode.grid),
                  ),
                  const SizedBox(width: 6),
                  _ModePill(
                    label: 'Library',
                    selected:
                        controller.drawerViewMode == DrawerViewMode.library,
                    onTap: () =>
                        controller.setDrawerViewMode(DrawerViewMode.library),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final entry in const [
                    (_DrawerFilter.all, 'All'),
                    (_DrawerFilter.locked, 'Locked'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: _ModePill(
                        label: entry.$2,
                        selected: _filter == entry.$1,
                        onTap: () => setState(() => _filter = entry.$1),
                      ),
                    ),
                ],
              ),
            ],
          ),

          if (!showLibrary &&
              _query.isEmpty &&
              _filter == _DrawerFilter.all &&
              pinnedStrip.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final app in pinnedStrip)
                    SizedBox(
                      width: 68,
                      child: TactileAppTile(
                        app: app,
                        iconSize: 44,
                        onTap: () => controller.launchFromLauncher(app),
                        onLongPress: () => _showAppMenu(
                          context,
                          app: app,
                          isLocked: controller
                              .getPackageLockReason(app.packageNameAndroid)
                              .isLocked,
                          isMonitored: controller
                              .isPackageMonitored(app.packageNameAndroid),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No matching apps.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  )
                : showLibrary
                    ? _buildIosAppLibrary(context, filtered)
                    : _buildGrid(context, filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<InstalledApp> filtered) {
    final controller = widget.controller;
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 18,
        crossAxisSpacing: 10,
        childAspectRatio: 0.80,
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final app = filtered[index];
        final reason = controller.getPackageLockReason(app.packageNameAndroid);
        final isLocked = reason.isLocked;
        final isMonitored =
            controller.isPackageMonitored(app.packageNameAndroid);

        return TactileAppTile(
          app: app,
          iconSize: 52,
          isLocked: isLocked,
          remainingSeconds: reason.remainingSeconds,
          onTap: () => controller.launchFromLauncher(app),
          onLongPress: () => _showAppMenu(
            context,
            app: app,
            isLocked: isLocked,
            isMonitored: isMonitored,
          ),
        );
      },
    );
  }

  /// iOS App Library smart categorized folders (2x2 directly-tappable tiles).
  Widget _buildIosAppLibrary(BuildContext context, List<InstalledApp> apps) {
    final controller = widget.controller;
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
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final entry = categories[index];
        final catApps = entry.value.take(4).toList();
        final overflowCount = entry.value.length - catApps.length;

        return GestureDetector(
          onTap: () => _showLibraryCategorySheet(
            context,
            category: entry.key,
            apps: entry.value,
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.11),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: catApps.length,
                    itemBuilder: (ctx, i) {
                      final app = catApps[i];
                      final reason = controller
                          .getPackageLockReason(app.packageNameAndroid);
                      return GestureDetector(
                        onTap: () => controller.launchFromLauncher(app),
                        onLongPress: () => _showAppMenu(
                          context,
                          app: app,
                          isLocked: reason.isLocked,
                          isMonitored: controller
                              .isPackageMonitored(app.packageNameAndroid),
                        ),
                        child: AppBadge(
                          appName: app.name,
                          packageName: app.packageNameAndroid,
                          iconBytes: app.iconBytes,
                          isLocked: reason.isLocked,
                          remainingSeconds: reason.remainingSeconds,
                          size: 46,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (overflowCount > 0)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '+$overflowCount',
                          style: const TextStyle(
                            color: Colors.white,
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

  void _showLibraryCategorySheet(
    BuildContext context, {
    required AppLibraryCategory category,
    required List<InstalledApp> apps,
  }) {
    final controller = widget.controller;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${category.title} (${apps.length})',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: apps.length,
                    itemBuilder: (ctx, i) {
                      final app = apps[i];
                      final reason = controller
                          .getPackageLockReason(app.packageNameAndroid);
                      return TactileAppTile(
                        app: app,
                        iconSize: 48,
                        isLocked: reason.isLocked,
                        remainingSeconds: reason.remainingSeconds,
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          controller.launchFromLauncher(app);
                        },
                        onLongPress: () {
                          Navigator.of(sheetCtx).pop();
                          _showAppMenu(
                            context,
                            app: app,
                            isLocked: reason.isLocked,
                            isMonitored: controller
                                .isPackageMonitored(app.packageNameAndroid),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAppMenu(
    BuildContext context, {
    required InstalledApp app,
    required bool isLocked,
    required bool isMonitored,
  }) {
    final controller = widget.controller;
    final isEssential = controller.isPackageEssential(app.packageNameAndroid);
    final isAlwaysAllowed =
        BudgetEngine.isAlwaysAllowedEssentialPackage(app.packageNameAndroid);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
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
                    subtitle: Text(
                        'Phone calls & text messages can never be blocked.'),
                  )
                else if (!isLocked)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_outline,
                        color: AppColors.crimson),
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
                if (!isMonitored)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      isEssential
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                      color: AppColors.textSecondary,
                    ),
                    title: Text(
                        isEssential ? 'Unpin from Home' : 'Pin to Home'),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      controller.toggleEssentialPin(app.packageNameAndroid);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white.withValues(alpha: 0.72),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
