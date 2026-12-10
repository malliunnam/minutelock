import '../models/minutelock_models.dart';
import '../theme/app_theme.dart';

abstract final class DefaultState {
  static List<BudgetGroup> groups() => const [
        BudgetGroup(
          id: 'social-scroll',
          name: 'Social Scroll',
          dailyLimitMinutes: 30,
          perSessionCapMinutes: 10,
          accentColor: AppColors.primary,
        ),
        BudgetGroup(
          id: 'video-binge',
          name: 'Video Binge',
          dailyLimitMinutes: 25,
          perSessionCapMinutes: 15,
          accentColor: AppColors.violet,
        ),
      ];

  static List<MonitoredApp> apps() => const [
        MonitoredApp(
          id: 'instagram',
          name: 'Instagram',
          packageNameAndroid: 'com.instagram.android',
          bundleIdIos: 'com.burbn.instagram',
          category: AppCategory.social,
          groupId: 'social-scroll',
          usedMinutesToday: 18,
          usedSecondsRemainder: 0,
          opensToday: 9,
          isSelected: true,
        ),
        MonitoredApp(
          id: 'x-twitter',
          name: 'X (Twitter)',
          packageNameAndroid: 'com.twitter.android',
          bundleIdIos: 'com.atebits.Tweetie2',
          category: AppCategory.social,
          groupId: 'social-scroll',
          usedMinutesToday: 6,
          usedSecondsRemainder: 0,
          opensToday: 4,
          isSelected: true,
        ),
        MonitoredApp(
          id: 'reddit',
          name: 'Reddit',
          packageNameAndroid: 'com.reddit.frontpage',
          bundleIdIos: 'com.reddit.Reddit',
          category: AppCategory.social,
          groupId: 'social-scroll',
          usedMinutesToday: 0,
          usedSecondsRemainder: 0,
          opensToday: 0,
          isSelected: false,
        ),
        MonitoredApp(
          id: 'youtube',
          name: 'YouTube',
          packageNameAndroid: 'com.google.android.youtube',
          bundleIdIos: 'com.google.ios.youtube',
          category: AppCategory.video,
          groupId: 'video-binge',
          usedMinutesToday: 14,
          usedSecondsRemainder: 0,
          opensToday: 5,
          isSelected: true,
        ),
        MonitoredApp(
          id: 'netflix',
          name: 'Netflix',
          packageNameAndroid: 'com.netflix.mediaclient',
          bundleIdIos: 'com.netflix.Netflix',
          category: AppCategory.video,
          groupId: 'video-binge',
          usedMinutesToday: 0,
          usedSecondsRemainder: 0,
          opensToday: 0,
          isSelected: false,
        ),
      ];

  static List<InstalledApp> installedApps() => const [
        InstalledApp(
          name: 'Camera',
          packageNameAndroid: 'com.android.camera2',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Chrome',
          packageNameAndroid: 'com.android.chrome',
        ),
        InstalledApp(
          name: 'Clock',
          packageNameAndroid: 'com.google.android.deskclock',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Google Pay (UPI)',
          packageNameAndroid: 'com.google.android.apps.nbu.paisa.user',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Instagram',
          packageNameAndroid: 'com.instagram.android',
        ),
        InstalledApp(
          name: 'Maps',
          packageNameAndroid: 'com.google.android.apps.maps',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Messages',
          packageNameAndroid: 'com.google.android.apps.messaging',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Netflix',
          packageNameAndroid: 'com.netflix.mediaclient',
        ),
        InstalledApp(
          name: 'Notes',
          packageNameAndroid: 'com.google.android.keep',
        ),
        InstalledApp(
          name: 'Phone',
          packageNameAndroid: 'com.google.android.dialer',
          isSystemEssential: true,
        ),
        InstalledApp(
          name: 'Reddit',
          packageNameAndroid: 'com.reddit.frontpage',
        ),
        InstalledApp(
          name: 'Settings',
          packageNameAndroid: 'com.android.settings',
        ),
        InstalledApp(
          name: 'Spotify',
          packageNameAndroid: 'com.spotify.music',
        ),
        InstalledApp(
          name: 'WhatsApp',
          packageNameAndroid: 'com.whatsapp',
        ),
        InstalledApp(
          name: 'X (Twitter)',
          packageNameAndroid: 'com.twitter.android',
        ),
        InstalledApp(
          name: 'YouTube',
          packageNameAndroid: 'com.google.android.youtube',
        ),
      ];

  static const Set<String> defaultPinnedEssentialPackages = {
    'com.google.android.dialer',
    'com.google.android.apps.messaging',
    'com.android.camera2',
    'com.google.android.apps.nbu.paisa.user',
    'com.google.android.apps.maps',
  };

  static List<LockSchedule> schedules() => const [
        LockSchedule(
          id: 'bedtime-detox',
          name: 'Bedtime Lock',
          startHour: 22,
          startMinute: 30,
          endHour: 6,
          endMinute: 30,
          daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
          enabled: true,
        ),
        LockSchedule(
          id: 'deep-work',
          name: 'Study / Deep Work',
          startHour: 9,
          startMinute: 30,
          endHour: 12,
          endMinute: 30,
          daysOfWeek: [1, 2, 3, 4, 5],
          enabled: false,
        ),
      ];

  static const StrictModeConfig strictConfig = StrictModeConfig(
    enabled: true,
    preventEditWhenLocked: true,
    emergencyUnlockAllowed: false,
    emergencyHoldSeconds: 15,
    emergencyUsedToday: false,
    resetHour: 5,
  );

  static const List<DailyInsight> weeklyInsights = [
    DailyInsight(
        dayLabel: 'Mon', usedMinutes: 48, budgetMinutes: 55, withinBudget: true),
    DailyInsight(
        dayLabel: 'Tue', usedMinutes: 52, budgetMinutes: 55, withinBudget: true),
    DailyInsight(
        dayLabel: 'Wed', usedMinutes: 64, budgetMinutes: 55, withinBudget: false),
    DailyInsight(
        dayLabel: 'Thu', usedMinutes: 41, budgetMinutes: 55, withinBudget: true),
    DailyInsight(
        dayLabel: 'Fri', usedMinutes: 39, budgetMinutes: 55, withinBudget: true),
    DailyInsight(
        dayLabel: 'Sat', usedMinutes: 51, budgetMinutes: 55, withinBudget: true),
    DailyInsight(
        dayLabel: 'Sun', usedMinutes: 38, budgetMinutes: 55, withinBudget: true),
  ];
}
