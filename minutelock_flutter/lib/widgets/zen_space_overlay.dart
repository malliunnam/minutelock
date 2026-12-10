import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../services/budget_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Opens OxygenOS Zen Space Studio before locking in an unbreakable session.
void showZenSpaceStudioSheet(
  BuildContext context, {
  required ValueChanged<int> onStartZenMinutes,
}) {
  var selectedMins = 25;
  var selectedThemeIdx = 0;
  const themes = [
    ('Deep Forest', Color(0xFF10B981), 'Leaves & wind calm • Phone & SMS allowed'),
    ('Ocean Horizon', Color(0xFF38BDF8), 'Tide breathing rhythm • Phone & SMS allowed'),
    ('Midnight Quiet', Color(0xFFA78BFA), 'Zero distraction • Phone & SMS allowed'),
  ];

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final activeTheme = themes[selectedThemeIdx];
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      activeTheme.$2.withValues(alpha: 0.22),
                      const Color(0xFF070B12).withValues(alpha: 0.96),
                    ],
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  border: Border(
                    top: BorderSide(
                      color: activeTheme.$2.withValues(alpha: 0.48),
                      width: 1.1,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.spa_outlined,
                              color: activeTheme.$2, size: 22),
                          const SizedBox(width: 8),
                          const Text(
                            'OxygenOS Zen Space',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        activeTheme.$3,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (var i = 0; i < themes.length; i++)
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setModalState(() => selectedThemeIdx = i),
                                child: Container(
                                  margin: EdgeInsets.only(
                                      right: i == themes.length - 1 ? 0 : 8),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: selectedThemeIdx == i
                                        ? themes[i].$2.withValues(alpha: 0.24)
                                        : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: selectedThemeIdx == i
                                          ? themes[i].$2
                                          : Colors.white
                                              .withValues(alpha: 0.12),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    themes[i].$1.split(' ').last,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (final mins in const [15, 25, 45, 60])
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setModalState(() => selectedMins = mins),
                                child: Container(
                                  margin: EdgeInsets.only(
                                      right: mins == 60 ? 0 : 8),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                    color: selectedMins == mins
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${mins}m',
                                    style: TextStyle(
                                      color: selectedMins == mins
                                          ? Colors.black
                                          : Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: LiquidGlassSurface(
                          borderRadius: 999,
                          enableBlur: false,
                          baseOpacity: 0.14,
                          highlightOpacity: 0.45,
                          accentGlowColor: activeTheme.$2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              Navigator.of(sheetCtx).pop();
                              onStartZenMinutes(selectedMins);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              child: Center(
                                child: Text(
                                  'Begin ${selectedMins}m Unbreakable Zen',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

/// OxygenOS Zen Space inspired full-screen calm mode (unbreakable until 00:00).
/// Phone calls and text messages remain allowed in every mode.
class ZenSpaceOverlay extends StatefulWidget {
  const ZenSpaceOverlay({
    super.key,
    required this.remainingSeconds,
    required this.onOpenPhone,
    required this.onOpenMessages,
  });

  final int remainingSeconds;
  final VoidCallback onOpenPhone;
  final VoidCallback onOpenMessages;

  @override
  State<ZenSpaceOverlay> createState() => _ZenSpaceOverlayState();
}

class _ZenSpaceOverlayState extends State<ZenSpaceOverlay>
    with SingleTickerProviderStateMixin {
  String? _statusMessage;
  late final AnimationController _breathController;

  bool get _isAutomatedTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('TestWidgets');

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (!_isAutomatedTest) {
      _breathController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  void _handleLaunch(String label, VoidCallback action) {
    action();
    setState(() {
      _statusMessage = '$label opened — always allowed in every mode';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 560;

    return Positioned.fill(
      child: Material(
        color: const Color(0xFF040A08),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 1.1,
              colors: [
                AppColors.emerald.withValues(alpha: 0.16),
                const Color(0xFF040A08),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 420 : double.infinity,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.emerald.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Text(
                          'ZEN SPACE • UNBREAKABLE',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _breathController,
                        builder: (context, child) {
                          final scale = 1.0 + _breathController.value * 0.14;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: 210,
                                  height: 210,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.emerald
                                        .withValues(alpha: 0.05),
                                    border: Border.all(
                                      color: AppColors.emerald
                                          .withValues(alpha: 0.16),
                                    ),
                                  ),
                                ),
                              ),
                              child!,
                            ],
                          );
                        },
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.emerald.withValues(alpha: 0.18),
                                const Color(0xFF06B6D4).withValues(alpha: 0.06),
                              ],
                            ),
                            border: Border.all(
                              color: AppColors.emerald.withValues(alpha: 0.48),
                              width: 1.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.emerald.withValues(alpha: 0.22),
                                blurRadius: 28,
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.spa_outlined,
                                  size: 28, color: AppColors.emerald),
                              const SizedBox(height: 8),
                              Text(
                                BudgetEngine.formatDurationHms(
                                    widget.remainingSeconds),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w300,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const Text(
                        'Put the phone down.\nBreathe and focus.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Phone calls & text messages remain allowed. All other apps stay paused until Zen completes.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                _handleLaunch('Phone Calls', widget.onOpenPhone),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            icon: const Icon(Icons.call_outlined,
                                size: 17, color: AppColors.emerald),
                            label: const Text(
                              'Phone Calls',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _handleLaunch(
                                'Text Messages', widget.onOpenMessages),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            icon: const Icon(Icons.chat_bubble_outline_rounded,
                                size: 16, color: AppColors.primary),
                            label: const Text(
                              'Messages',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _statusMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.emerald,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
