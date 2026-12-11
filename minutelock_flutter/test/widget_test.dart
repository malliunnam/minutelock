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

    test('Quick Focus and Zen Mode cannot be stopped early once started', () {
      final controller =
          MinuteLockController(startTicker: false, skipOnboarding: true);
      addTearDown(controller.dispose);

      controller.startQuickFocus(25);
      expect(controller.isQuickFocusActive, isTrue);

      controller.stopQuickFocus();
      expect(controller.isQuickFocusActive, isTrue);

      controller.startZenMode(15);
      expect(controller.isZenActive, isTrue);
      expect(controller.isAnyLockActive, isTrue);

      // Phone calls and Text Messages can never be locked in any mode.
      controller.lockInstalledAppForMinutes(
        const InstalledApp(
          name: 'Phone',
          packageNameAndroid: 'com.google.android.dialer',
        ),
        30,
      );
      controller.lockInstalledAppForMinutes(
        const InstalledApp(
          name: 'Messages',
          packageNameAndroid: 'com.google.android.apps.messaging',
        ),
        30,
      );
      expect(
        controller.getPackageLockReason('com.google.android.dialer').isLocked,
        isFalse,
      );
      expect(
        controller
            .getPackageLockReason('com.google.android.apps.messaging')
            .isLocked,
        isFalse,
      );
    });
  });

  group('End-to-End Hybrid OS Launcher Journey', () {
    testWidgets(
        'completes onboarding, tests Dynamic Island, Atomic Widgets, Shelf, Library, and Zen',
        (tester) async {
      final controller = MinuteLockController(startTicker: false);
      addTearDown(controller.dispose);
      controller.toggleSchedule('bedtime-detox');

      await tester.pumpWidget(MinuteLockApp(controller: controller));
      await tester.pumpAndSettle();

      // Step 1 -> Step 2 (verify 0 defaults selected until user picks apps)
      await tester.tap(find.text('Get Started  →'));
      await tester.pumpAndSettle();
      expect(find.text('Select at least 1 app'), findsOneWidget);

      await tester.ensureVisible(find.text('Instagram'));
      await tester.tap(find.text('Instagram'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Spotify'));
      await tester.tap(find.text('Spotify'));
      await tester.pumpAndSettle();
      expect(find.text('Continue (2 selected)  →'), findsOneWidget);

      await tester.ensureVisible(find.text('45m'));
      await tester.tap(find.text('45m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue (2 selected)  →'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Launch MinuteLock  →'));
      await tester.pumpAndSettle();
      expect(controller.isPackageMonitored('com.spotify.music'), isTrue);
      expect(controller.isPackageMonitored('com.google.android.youtube'), isFalse);

      // Verify Vault Folder (ColorOS) + Atomic Focus Blocks (OriginOS) + Dynamic Island (iOS)
      expect(find.text('Vault Folder'), findsOneWidget);
      expect(find.text('2 done (+1)'), findsOneWidget);

      await tester.tap(find.text('2 done (+1)'));
      await tester.pumpAndSettle();
      expect(find.text('3 done (+1)'), findsOneWidget);

      // Top bar stays clean without Dynamic Island pill
      expect(find.text('MinuteLock • 4d'), findsNothing);

      // Navigate to Focus Shelf page via Page Dot tooltip and return Home
      await tester.tap(find.byTooltip('Focus Shelf'));
      await tester.pumpAndSettle();
      expect(find.text('Shelf & Scout'), findsOneWidget);
      expect(find.text('SHELF QUICK NOTE'), findsOneWidget);

      await tester.tap(find.byTooltip('Home Screen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Control'));
      await tester.pumpAndSettle();
      expect(find.text('Launcher Visual Style'), findsOneWidget);
      Navigator.of(tester.element(find.text('Launcher Visual Style'))).pop();
      await tester.pumpAndSettle();

      // Verify Full Customize Studio opens & updates Grid, Icon Shape, Dock
      await tester.tap(find.byTooltip('Customize Launcher'));
      await tester.pumpAndSettle();
      expect(find.text('Customize Launcher'), findsOneWidget);
      await tester.tap(find.text('Icons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 × Grid'));
      await tester.tap(find.text('Circle'));
      await tester.drag(find.byType(ListView).last, const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Small'));
      await tester.pumpAndSettle();
      expect(controller.customization.gridColumns, 5);
      expect(controller.customization.iconShape, LauncherIconShape.circle);
      expect(controller.customization.folderSize, LauncherFolderSize.compact);
      await tester.tap(find.text('Standard'));
      await tester.pumpAndSettle();
      controller.toggleDockApp('com.spotify.music');
      expect(controller.activeDockPackages, contains('com.spotify.music'));
      Navigator.of(tester.element(find.text('Customize Launcher'))).pop();
      await tester.pumpAndSettle();

      // Verify Interactive Feature Guide sheet opens & explains gestures
      await tester.tap(find.text('Guide'));
      await tester.pumpAndSettle();
      expect(find.text('Launcher Guide'), findsOneWidget);
      expect(find.text('1. Three Swipeable Home Pages'), findsOneWidget);
      Navigator.of(tester.element(find.text('Launcher Guide'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('All Apps'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('Social & Video'), findsOneWidget);

      // Switch back to Grid, search WhatsApp, and test Strict Lock
      await tester.tap(find.text('Grid'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'WhatsApp');
      await tester.pumpAndSettle();
      final whatsAppTile = find.descendant(
        of: find.byType(GridView),
        matching: find.text('WhatsApp'),
      );
      await tester.longPress(whatsAppTile);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock App Strictly (Zero Bypass)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock 15 min'));
      await tester.pumpAndSettle();

      expect(find.text('UNBREAKABLE LOCK • ZERO BYPASS'), findsOneWidget);
      await tester.ensureVisible(find.text('Go Back (App Stays Locked)'));
      await tester.tap(find.text('Go Back (App Stays Locked)'));
      await tester.pumpAndSettle();

      // Return to Home screen from App Drawer and verify real drag-and-drop!
      await tester.tap(find.byTooltip('Back to Home'));
      await tester.pumpAndSettle();

      final initialHome = controller.homeGridApps;
      expect(initialHome.length, greaterThanOrEqualTo(2));
      final firstPkg = initialHome[0].packageNameAndroid;
      final secondPkg = initialHome[1].packageNameAndroid;
      final startCenter =
          tester.getCenter(find.byKey(ValueKey('home-$firstPkg')));
      final endCenter =
          tester.getCenter(find.byKey(ValueKey('home-$secondPkg')));
      final drag = await tester.startGesture(startCenter);
      await tester.pump(const Duration(milliseconds: 300));
      await drag.moveTo(endCenter);
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(controller.homeGridApps[1].packageNameAndroid, firstPkg);

      // Trigger Zen Space Overlay
      controller.startZenMode(25);
      await tester.pump();
      expect(find.text('ZEN SPACE • UNBREAKABLE'), findsOneWidget);
      expect(find.text('Phone Calls'), findsOneWidget);
      expect(find.text('Messages'), findsOneWidget);
    });
  });
}
