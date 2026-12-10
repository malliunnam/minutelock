import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// Opens the OxygenOS-inspired Shelf with OnePlus Scout Universal Search,
/// editable Quick Note card, Focus Stats, and Zen Space launcher.
void showOxygenShelfSheet(
  BuildContext context, {
  required MinuteLockController controller,
  required VoidCallback onOpenSettings,
  bool autofocusSearch = false,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return _OxygenShelfContent(
        controller: controller,
        onOpenSettings: () {
          Navigator.of(sheetCtx).pop();
          onOpenSettings();
        },
        onClose: () => Navigator.of(sheetCtx).pop(),
        autofocusSearch: autofocusSearch,
      );
    },
  );
}

class _OxygenShelfContent extends StatefulWidget {
  const _OxygenShelfContent({
    required this.controller,
    required this.onOpenSettings,
    required this.onClose,
    required this.autofocusSearch,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onClose;
  final bool autofocusSearch;

  @override
  State<_OxygenShelfContent> createState() => _OxygenShelfContentState();
}

class _OxygenShelfContentState extends State<_OxygenShelfContent> {
  final TextEditingController _scoutController = TextEditingController();
  late final TextEditingController _noteController =
      TextEditingController(text: widget.controller.quickNote);
  String _query = '';

  @override
  void dispose() {
    _scoutController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final matchingApps = _query.isEmpty
        ? <InstalledApp>[]
        : c.installedApps
            .where((a) => a.name.toLowerCase().contains(_query.toLowerCase()))
            .take(6)
            .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.50,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF141B2D).withValues(alpha: 0.82),
                    const Color(0xFF090D16).withValues(alpha: 0.94),
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.28),
                    width: 1.1,
                  ),
                ),
              ),
              child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shelf & Scout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onOpenSettings,
                    icon: const Icon(Icons.tune_rounded,
                        color: AppColors.textSecondary, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // OnePlus Scout Universal Search Bar
              TextField(
                controller: _scoutController,
                autofocus: widget.autofocusSearch,
                onChanged: (v) => setState(() => _query = v.trim()),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Scout: search apps, "zen", or "lock"...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 18, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              if (_query.isNotEmpty) ...[
                const SizedBox(height: 12),
                if ('zen'.contains(_query.toLowerCase()) ||
                    _query.toLowerCase().contains('zen'))
                  ListTile(
                    tileColor: AppColors.emerald.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: const Icon(Icons.spa_outlined,
                        color: AppColors.emerald),
                    title: const Text('Start Zen Space (25m)'),
                    subtitle: const Text('Zero-bypass calm mode'),
                    onTap: () {
                      widget.onClose();
                      c.startZenMode(25);
                    },
                  ),
                for (final app in matchingApps)
                  ListTile(
                    leading: AppBadge(
                      appName: app.name,
                      packageName: app.packageNameAndroid,
                      iconBytes: app.iconBytes,
                      isLocked: c
                          .getPackageLockReason(app.packageNameAndroid)
                          .isLocked,
                      size: 36,
                    ),
                    title: Text(app.name,
                        style: const TextStyle(color: Colors.white)),
                    trailing: const Icon(Icons.north_west_rounded,
                        size: 16, color: AppColors.textSecondary),
                    onTap: () {
                      widget.onClose();
                      c.launchFromLauncher(app);
                    },
                  ),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 14),

              // OxygenOS Shelf Card 1: Focus & Saved Stats
              LiquidGlassSurface(
                borderRadius: 22,
                enableBlur: false,
                baseOpacity: 0.08,
                highlightOpacity: 0.34,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TIME RECLAIMED',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '4h 15m',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${c.streakDays}d streak • ${c.focusCheckIns} focus blocks',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: () {
                        widget.onClose();
                        c.startZenMode(25);
                      },
                      icon: const Icon(Icons.spa_outlined, size: 16),
                      label: const Text(
                        'Zen 25m',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // OxygenOS Shelf Card 2: Quick Note Scratchpad
              LiquidGlassSurface(
                borderRadius: 22,
                enableBlur: false,
                baseOpacity: 0.08,
                highlightOpacity: 0.34,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SHELF QUICK NOTE',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      onChanged: c.updateQuickNote,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Write a quick reminder or focus intention...',
                        hintStyle: TextStyle(color: AppColors.textMuted),
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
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
  }
}
