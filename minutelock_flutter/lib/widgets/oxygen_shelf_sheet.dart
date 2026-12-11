import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../state/minutelock_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/zen_space_overlay.dart';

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
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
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
        // Top OxygenOS Shelf header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.crimson,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.crimson.withValues(alpha: 0.65),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Flexible(
                    child: Text(
                      'Shelf & Scout',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: widget.onOpenSettings,
                  child: Tooltip(
                    message: 'Settings',
                    child: LiquidGlassSurface(
                      borderRadius: 999,
                      enableBlur: false,
                      baseOpacity: 0.10,
                      highlightOpacity: 0.34,
                      padding: const EdgeInsets.all(9),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                if (widget.showHomeBackChevron) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: widget.onClose,
                    child: Tooltip(
                      message: 'Home Screen',
                      child: LiquidGlassSurface(
                        borderRadius: 999,
                        enableBlur: false,
                        baseOpacity: 0.10,
                        highlightOpacity: 0.34,
                        padding: const EdgeInsets.all(9),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // OnePlus Scout Universal Search Bar
        LiquidGlassSurface(
          borderRadius: 999,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: TextField(
            controller: _scoutController,
            autofocus: widget.autofocusSearch,
            onChanged: (v) => setState(() => _query = v.trim()),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Scout: search apps, "zen", "notes"...',
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.45),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        _scoutController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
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

        // OxygenOS Shelf Quick Launch Actions (Calls & SMS always reachable)
        Row(
          children: [
            Expanded(
              child: _ShelfActionTile(
                icon: Icons.spa_outlined,
                label: 'Zen Studio',
                accent: AppColors.emerald,
                onTap: () {
                  showZenSpaceStudioSheet(
                    context,
                    onStartZenMinutes: (mins) {
                      widget.onClose();
                      c.startZenMode(mins);
                    },
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ShelfActionTile(
                icon: Icons.bolt_rounded,
                label: 'Focus 25m',
                accent: const Color(0xFF38BDF8),
                onTap: () {
                  widget.onClose();
                  c.startQuickFocus(25);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ShelfActionTile(
                icon: Icons.call_rounded,
                label: 'Phone',
                accent: AppColors.emerald,
                onTap: () {
                  widget.onClose();
                  c.launchFromLauncher(
                      c.resolveAlwaysAllowedApp(isMessages: false));
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ShelfActionTile(
                icon: Icons.chat_bubble_rounded,
                label: 'SMS',
                accent: AppColors.amber,
                onTap: () {
                  widget.onClose();
                  c.launchFromLauncher(
                      c.resolveAlwaysAllowedApp(isMessages: true));
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // OxygenOS Shelf Card 1: Wellbeing & Time Reclaimed + Budget Ring
        Builder(
          builder: (context) {
            final pctRem = c.budgetSummary.percentRemaining;
            final ringAccent =
                pctRem < 25 ? AppColors.crimson : AppColors.emerald;

            return LiquidGlassSurface(
              borderRadius: 26,
              enableBlur: false,
              baseOpacity: 0.11,
              highlightOpacity: 0.40,
              accentGlowColor: ringAccent,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  MiniBudgetGauge(
                    percentRemaining: pctRem,
                    centerText: '$pctRem%',
                    subText: 'Left',
                    accentColor: ringAccent,
                    size: 62,
                    strokeWidth: 4.5,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TIME RECLAIMED',
                          style: TextStyle(
                            color: Color(0xCCFFFFFF),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          '4h 15m',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          '${c.streakDays}d streak • ${c.focusCheckIns} blocks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.74),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: () {
                      widget.onClose();
                      c.startZenMode(25);
                    },
                    child: const Text(
                      'Zen 25m',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // OriginOS / OxygenOS Soundscape Card
        LiquidGlassSurface(
          borderRadius: 26,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          accentGlowColor: isAudio ? AppColors.emerald : null,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: c.toggleAmbientFocusAudio,
                    child: Container(
                      width: 44,
                      height: 44,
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
                        isAudio
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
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
                          'Focus Audio • ${c.ambientTrack}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isAudio
                              ? 'Playing calm sound'
                              : 'Select a sound below',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final track in const ['Rain', 'Lo-Fi', 'Brown'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          for (var i = 0;
                              i < 3 && c.ambientTrack != track;
                              i++) {
                            c.cycleAmbientTrack();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.ambientTrack == track
                                ? AppColors.emerald.withValues(alpha: 0.30)
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: c.ambientTrack == track
                                  ? AppColors.emerald
                                  : Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Text(
                            track,
                            style: TextStyle(
                              color: c.ambientTrack == track
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.72),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // OxygenOS Shelf Card 3: Quick Note Scratchpad
        LiquidGlassSurface(
          borderRadius: 26,
          enableBlur: false,
          baseOpacity: 0.10,
          highlightOpacity: 0.36,
          accentGlowColor: AppColors.amber,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'SHELF QUICK NOTE',
                        style: TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.amber.withValues(alpha: 0.32),
                      ),
                    ),
                    child: const Text(
                      'SAVED',
                      style: TextStyle(
                        color: AppColors.amber,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                onChanged: c.updateQuickNote,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.45,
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
        if (widget.showHomeBackChevron) ...[
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 18,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
              GestureDetector(
                onTap: widget.onClose,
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
                onTap: widget.onClose,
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
            ],
          ),
        ],
      ],
    );
  }
}

class _ShelfActionTile extends StatelessWidget {
  const _ShelfActionTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 18,
        enableBlur: false,
        baseOpacity: 0.09,
        highlightOpacity: 0.34,
        accentGlowColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.18),
                border: Border.all(color: accent.withValues(alpha: 0.38)),
              ),
              child: Icon(icon, size: 15, color: accent),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
