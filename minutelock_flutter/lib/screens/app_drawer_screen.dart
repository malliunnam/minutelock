import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/lock_duration_sheet.dart';
import '../widgets/tactile_app_tile.dart';

enum _DrawerFilter { all, locked }

/// Pixel / Nothing OS style 4-column App Drawer with quick essentials row & tactile press.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
      child: Column(
        children: [
          // Drawer Drag Handle Pill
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

          // Back Arrow + Search Pill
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

          // Hint + Filter Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Long-press any app to lock or pin',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.48),
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  for (final entry in const [
                    (_DrawerFilter.all, 'All'),
                    (_DrawerFilter.locked, 'Locked'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = entry.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _filter == entry.$1
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            entry.$2,
                            style: TextStyle(
                              color: _filter == entry.$1
                                  ? Colors.black
                                  : Colors.white.withValues(alpha: 0.72),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          if (_query.isEmpty &&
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

          // Tactile 4-Column All Apps Grid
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
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.80,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final app = filtered[index];
                      final reason = controller
                          .getPackageLockReason(app.packageNameAndroid);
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
                  ),
          ),
        ],
      ),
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
                if (!isLocked)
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
