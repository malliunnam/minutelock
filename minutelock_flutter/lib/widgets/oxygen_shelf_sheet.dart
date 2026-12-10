import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

/// Opens OxygenOS Shelf as a blurred glass bottom sheet (from top button or sidebar).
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
      return DraggableScrollableSheet(
        initialChildSize: 0.80,
        minChildSize: 0.50,
        maxChildSize: 0.94,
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
                      const Color(0xFF141B2D).withValues(alpha: 0.86),
                      const Color(0xFF080C15).withValues(alpha: 0.96),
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
                child: OxygenShelfBody(
                  controller: controller,
                  scrollController: scrollController,
                  onOpenSettings: () {
                    Navigator.of(sheetCtx).pop();
                    onOpenSettings();
                  },
                  onClose: () => Navigator.of(sheetCtx).pop(),
                  autofocusSearch: autofocusSearch,
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

/// Full-page OxygenOS Shelf screen shown when swiping right from Home (Page 0).
class OxygenShelfPage extends StatelessWidget {
  const OxygenShelfPage({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onBackHome,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return OxygenShelfBody(
      controller: controller,
      onOpenSettings: onOpenSettings,
      onClose: onBackHome,
      showHomeBackChevron: true,
    );
  }
}

class OxygenShelfBody extends StatefulWidget {
  const OxygenShelfBody({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onClose,
    this.scrollController,
    this.autofocusSearch = false,
    this.showHomeBackChevron = false,
  });

  final MinuteLockController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onClose;
  final ScrollController? scrollController;
  final bool autofocusSearch;
  final bool showHomeBackChevron;

  @override
  State<OxygenShelfBody> createState() => _OxygenShelfBodyState();
}

class _OxygenShelfBodyState extends State<OxygenShelfBody> {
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
    final isAudio = c.isAmbientFocusAudioOn;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        if (!widget.showHomeBackChevron)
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
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.crimson,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Shelf & Scout',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Settings',
                  onPressed: widget.onOpenSettings,
                  icon: const Icon(Icons.tune_rounded,
                      color: AppColors.textSecondary, size: 20),
                ),
                if (widget.showHomeBackChevron)
                  IconButton(
                    tooltip: 'Home Screen',
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.arrow_forward_ios_rounded,
                        color: AppColors.textSecondary, size: 17),
                  ),
              ],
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
            hintText: 'Scout: search apps, "zen", "notes"...',
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
            ),
            prefixIcon: const Icon(Icons.search_rounded,
                size: 18, color: AppColors.textSecondary),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.textSecondary),
                    onPressed: () {
                      _scoutController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.09),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
              ),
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
                borderRadius: BorderRadius.circular(16),
              ),
              leading:
                  const Icon(Icons.spa_outlined, color: AppColors.emerald),
              title: const Text('Start Zen Space (25m)'),
              subtitle: const Text('Calls & Messages remain allowed'),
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
                isLocked:
                    c.getPackageLockReason(app.packageNameAndroid).isLocked,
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
        ],

        const SizedBox(height: 16),

        // OxygenOS Shelf Card 1: Wellbeing & Time Reclaimed
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          accentGlowColor: AppColors.emerald,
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
                        fontSize: 28,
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

        // OriginOS / OxygenOS Soundscape Card
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.09,
          highlightOpacity: 0.34,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              GestureDetector(
                onTap: c.toggleAmbientFocusAudio,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isAudio
                        ? AppColors.emerald.withValues(alpha: 0.24)
                        : Colors.white.withValues(alpha: 0.12),
                    border: Border.all(
                      color: isAudio
                          ? AppColors.emerald
                          : Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    isAudio ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ambient Soundscape • ${c.ambientTrack}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isAudio ? 'Playing calm focus audio' : 'Tap play or switch sound',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: c.cycleAmbientTrack,
                child: const Text(
                  'Switch',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // OxygenOS Shelf Card 3: Quick Note Scratchpad
        LiquidGlassSurface(
          borderRadius: 24,
          enableBlur: false,
          baseOpacity: 0.09,
          highlightOpacity: 0.34,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'SHELF QUICK NOTE',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
    );
  }
}
