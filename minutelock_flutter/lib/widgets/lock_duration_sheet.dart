import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

/// Shared frosted glass bottom sheet to lock an app with an unbreakable countdown timer.
void showLockDurationSheet(
  BuildContext context, {
  required String appName,
  required ValueChanged<int> onLockMinutes,
}) {
  showFrostedGlassBottomSheet<void>(
    context,
    accentColor: AppColors.crimson,
    builder: (sheetCtx) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lock $appName Strictly',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Once locked, this app cannot be opened, edited, or unlocked until the timer reaches 00:00.',
            style: TextStyle(
              color: AppColors.amber,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final entry in const [
                (15, '15 min'),
                (30, '30 min'),
                (60, '1 hour'),
                (120, '2 hours'),
              ])
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.crimson,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    onLockMinutes(entry.$1);
                  },
                  child: Text(
                    'Lock ${entry.$2}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}
