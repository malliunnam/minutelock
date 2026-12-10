import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minutelock_flutter/main.dart';
import 'package:minutelock_flutter/models/minutelock_models.dart';
import 'package:minutelock_flutter/services/budget_engine.dart';
import 'package:minutelock_flutter/state/minutelock_controller.dart';

void main() {
  const sampleGroups = [
    BudgetGroup(
      id: 'social',
      name: 'Social Scroll',
      dailyLimitMinutes: 30,
      perSessionCapMinutes: 10,
      accentColor: Color(0xFF38BDF8),
    ),
  ];

  const sampleApps = [
    MonitoredApp(
      id: 'ig',
      name: 'Instagram',
      packageNameAndroid: 'com.instagram.android',
      bundleIdIos: 'com.burbn.instagram',
      category: AppCategory.social,
      groupId: 'social',
      usedMinutesToday: 20,
      usedSecondsRemainder: 30,
      opensToday: 3,
      isSelected: true,
    ),
    MonitoredApp(
      id: 'x',
      name: 'X',
      packageNameAndroid: 'com.twitter.android',
      bundleIdIos: 'com.atebits.Tweetie2',
      category: AppCategory.social,
      groupId: 'social',
      usedMinutesToday: 9,
      usedSecondsRemainder: 30,
      opensToday: 2,
      isSelected: true,
    ),
  ];

  group('BudgetEngine', () {
    test('getGroupRemainingSeconds reaches 0 when combined group usage meets cap',
        () {
      expect(
        BudgetEngine.getGroupRemainingSeconds(sampleGroups[0], sampleApps),
        0,
      );
    });

    test('getTotalBudgetSummary computes remaining seconds and percentage', () {
      final partialApps = [
        sampleApps[0].copyWith(usedMinutesToday: 15, usedSecondsRemainder: 0),
      ];
      final summary =
          BudgetEngine.getTotalBudgetSummary(sampleGroups, partialApps);
      expect(summary.totalLimitSeconds, 1800);
      expect(summary.totalUsedSeconds, 900);
      expect(summary.totalRemainingSeconds, 900);
      expect(summary.percentRemaining, 50);
    });

    test('isScheduleActiveAt handles overnight bedtime lock across midnight', () {
      const bedtime = LockSchedule(
        id: 'bedtime',
        name: 'Bedtime Lock',
        startHour: 22,
        startMinute: 30,
        endHour: 6,
        endMinute: 30,
        daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
        enabled: true,
      );

      expect(
        BudgetEngine.isScheduleActiveAt(bedtime, DateTime(2026, 12, 10, 23, 15)),
        isTrue,
      );
      expect(
        BudgetEngine.isScheduleActiveAt(bedtime, DateTime(2026, 12, 11, 5, 45)),
        isTrue,
      );
      expect(
        BudgetEngine.isScheduleActiveAt(bedtime, DateTime(2026, 12, 10, 14, 0)),
        isFalse,
      );
    });

    test('evaluateAppLockReason blocks timed locks even with emergency pass', () {
      final now = DateTime(2026, 12, 10, 12, 0);
      final timedLock = BudgetEngine.evaluateAppLockReason(
        app: sampleApps[0],
        groups: sampleGroups,
        apps: sampleApps,
        schedules: const [],
        quickFocusEndsAt: null,
        emergencyUnlockEndsAt: now.add(const Duration(minutes: 3)),
        appLockUntil: {'ig': now.add(const Duration(minutes: 15))},
        now: now,
      );
      expect(timedLock, isA<AppTimedLockReason>());
      expect(timedLock.remainingSeconds, 900);
    });

    test('formatting helpers format mm:ss, hms, 12h time, and reset countdown',
        () {
      expect(BudgetEngine.formatMinutesSeconds(125), '02:05');
      expect(BudgetEngine.formatDurationHms(3665), '01:01:05');
      expect(BudgetEngine.formatScheduleTime(22, 30), '10:30 PM');
      expect(
        BudgetEngine.getTimeUntilDailyReset(5, DateTime(2026, 12, 10, 3, 30)),
        '1h 30m',
      );
    });
  });

  group('Unbreakable Lock Enforcement', () {
    test('controller prevents reset, schedule disable, or unlock while locked',
        () {
      final controller =
          MinuteLockController(startTicker: false, skipOnboarding: true);
      addTearDown(controller.dispose);

      controller.toggleSchedule('bedtime-detox');

      controller.lockAppForMinutes('instagram', 15);
      expect(controller.getAppLockReason('instagram'), isA<AppTimedLockReason>());
      expect(controller.isEditingLocked, isTrue);
      expect(controller.isAnyLockActive, isTrue);

      controller.resetDemoDay();
      controller.toggleStrictSetting(enabled: false, emergencyUnlockAllowed: true);
      controller.activateEmergencyUnlock();
      controller.updateGroupBudget('social-scroll', 240);

      expect(controller.getAppLockReason('instagram'), isA<AppTimedLockReason>());
      expect(controller.strictConfig.enabled, isTrue);
      expect(controller.strictConfig.emergencyUnlockAllowed, isFalse);
      expect(
        controller.groups.firstWhere((g) => g.id == 'social-scroll').dailyLimitMinutes,
        30,
      );
    });

    test('Quick Focus cannot be stopped early once started', () {
      final controller =
          MinuteLockController(startTicker: false, skipOnboarding: true);
      addTearDown(controller.dispose);

      controller.startQuickFocus(25);
      expect(controller.isQuickFocusActive, isTrue);

      controller.stopQuickFocus();
      expect(controller.isQuickFocusActive, isTrue);
    });
  });

  group('End-to-End Onboarding to Unbreakable Launcher Journey', () {
    testWidgets(
        'completes 3-step onboarding, launches Home, opens App Drawer, and locks app strictly',
        (tester) async {
      final controller = MinuteLockController(startTicker: false);
      addTearDown(controller.dispose);
      controller.toggleSchedule('bedtime-detox');

      await tester.pumpWidget(MinuteLockApp(controller: controller));
      await tester.pumpAndSettle();

      // Step 1: Welcome
      expect(find.text('Your phone,\nwithout the trap.'), findsOneWidget);
      await tester.tap(find.text('Get Started  →'));
      await tester.pumpAndSettle();

      // Step 2: Choose apps & 45m daily budget
      expect(find.text('Choose apps to guard'), findsOneWidget);
      await tester.tap(find.text('45m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue  →'));
      await tester.pumpAndSettle();

      // Step 3: Permissions & Launch
      expect(find.text('Make it unbreakable'), findsOneWidget);
      await tester.tap(find.text('Launch MinuteLock  →'));
      await tester.pumpAndSettle();

      // Now on Launcher Home with fresh 90:00 total budget (2 groups * 45m).
      expect(find.text('All Apps'), findsOneWidget);
      expect(find.text('90:00'), findsOneWidget);

      await tester.tap(find.byTooltip('Phone'));
      await tester.pumpAndSettle();
      expect(
        find.text('Opened Phone (Essential app — always allowed)'),
        findsOneWidget,
      );

      // Open 4-column App Drawer and search WhatsApp.
      await tester.tap(find.text('All Apps'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'WhatsApp');
      await tester.pumpAndSettle();
      final whatsAppTile = find.descendant(
        of: find.byType(GridView),
        matching: find.text('WhatsApp'),
      );
      expect(whatsAppTile, findsOneWidget);

      // Long-press WhatsApp to lock it strictly for 15 minutes.
      await tester.longPress(whatsAppTile);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock App Strictly (Zero Bypass)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock 15 min'));
      await tester.pumpAndSettle();

      expect(find.text('UNBREAKABLE LOCK • ZERO BYPASS'), findsOneWidget);
      expect(find.text('WhatsApp Strictly Locked'), findsOneWidget);

      await tester.ensureVisible(find.text('Go Back (App Stays Locked)'));
      await tester.tap(find.text('Go Back (App Stays Locked)'));
      await tester.pumpAndSettle();

      await tester.tap(whatsAppTile);
      await tester.pumpAndSettle();
      expect(find.text('WhatsApp Strictly Locked'), findsOneWidget);
    });
  });
}
