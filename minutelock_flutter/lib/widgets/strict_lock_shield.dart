import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../services/budget_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/liquid_glass.dart';

class StrictLockShield extends StatefulWidget {
  const StrictLockShield({
    super.key,
    required this.app,
    required this.reason,
    required this.strictConfig,
    required this.streakDays,
    required this.onDismiss,
    required this.onEmergencyUnlock,
  });

  final MonitoredApp app;
  final LockReason reason;
  final StrictModeConfig strictConfig;
  final int streakDays;
  final VoidCallback onDismiss;
  final VoidCallback onEmergencyUnlock;

  @override
  State<StrictLockShield> createState() => _StrictLockShieldState();
}

class _StrictLockShieldState extends State<StrictLockShield> {
  int? _holdSecondsLeft;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startEmergencyHold() {
    _countdownTimer?.cancel();
    setState(() {
      _holdSecondsLeft = widget.strictConfig.emergencyHoldSeconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = (_holdSecondsLeft ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        setState(() => _holdSecondsLeft = null);
        widget.onEmergencyUnlock();
      } else {
        setState(() => _holdSecondsLeft = next);
      }
    });
  }

  void _cancelEmergencyHold() {
    _countdownTimer?.cancel();
    setState(() => _holdSecondsLeft = null);
  }

  @override
  Widget build(BuildContext context) {
    var headline = 'App Locked by MinuteLock';
    var detail = '';
    final remainingText =
        BudgetEngine.formatDurationHms(widget.reason.remainingSeconds);

    switch (widget.reason) {
      case AppTimedLockReason():
        headline = '${widget.app.name} Strictly Locked';
        detail =
            'Once locked, ${widget.app.name} cannot be unlocked early. Access restores automatically at 00:00.';
      case BudgetExhaustedReason(:final groupName):
        headline = '$groupName Budget Finished';
        final resetIn =
            BudgetEngine.getTimeUntilDailyReset(widget.strictConfig.resetHour);
        detail =
            'Daily scroll cap reached for ${widget.app.name}. Locked until daily reset in $resetIn.';
      case ScheduleActiveReason(:final scheduleName):
        headline = '$scheduleName Active';
        detail =
            '${widget.app.name} is strictly locked for this entire schedule window.';
      case QuickFocusReason():
        headline = 'Deep Focus Lock Active';
        detail =
            'All guarded apps are strictly locked until the Deep Focus timer expires.';
      case UnlockedReason():
        break;
    }

    final canUseEmergency = widget.strictConfig.emergencyUnlockAllowed &&
        !widget.strictConfig.emergencyUsedToday &&
        widget.reason is BudgetExhaustedReason;

    final isWide = MediaQuery.sizeOf(context).width > 560;

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.45),
                radius: 1.05,
                colors: [
                  AppColors.crimson.withValues(alpha: 0.24),
                  const Color(0xFF0A060B).withValues(alpha: 0.90),
                  const Color(0xFF040407).withValues(alpha: 0.96),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 420 : double.infinity,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'UNBREAKABLE LOCK • ZERO BYPASS',
                        style: TextStyle(
                          color: AppColors.crimson.withValues(alpha: 0.9),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppBadge(
                        appName: widget.app.name,
                        packageName: widget.app.packageNameAndroid,
                        isLocked: true,
                        size: 52,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        detail,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      LiquidGlassSurface(
                        width: double.infinity,
                        borderRadius: 24,
                        enableBlur: false,
                        baseOpacity: 0.10,
                        highlightOpacity: 0.32,
                        accentGlowColor: AppColors.crimson,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            const Text(
                              'LOCKED UNTIL TIMER EXPIRES',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              remainingText,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 44,
                                fontWeight: FontWeight.w200,
                                letterSpacing: -1.4,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Cannot be unlocked or reset before 00:00.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      LiquidGlassSurface(
                        width: double.infinity,
                        borderRadius: 18,
                        enableBlur: false,
                        baseOpacity: 0.08,
                        highlightOpacity: 0.24,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Protected Focus Streak',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${widget.streakDays} Days',
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onDismiss,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textPrimary,
                            foregroundColor: AppColors.bg,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                          child: const Text(
                            'Go Back (App Stays Locked)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (canUseEmergency) ...[
                        const SizedBox(height: AppSpacing.md),
                        if (_holdSecondsLeft == null)
                          TextButton(
                            onPressed: _startEmergencyHold,
                            child: const Text(
                              'Emergency 3-Min Pass (Once/Day)',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              Text(
                                'Pause and breathe... unlocking in ${_holdSecondsLeft}s',
                                style: const TextStyle(
                                  color: AppColors.amber,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextButton(
                                onPressed: _cancelEmergencyHold,
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
