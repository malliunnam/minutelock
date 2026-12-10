# MinuteLock Launcher (Flutter)

Minimalist Android Home Launcher & Unbreakable Scroll Budget Blocker built in Flutter.

## Features
- **3-Step Onboarding**: Welcome, Distracting App & Daily Cap selection, and Android Launcher/Blocker permissions setup.
- **Home Launcher (`CATEGORY_HOME`)**: Atmospheric wallpapers (*Midnight Aurora*, *Nothing Matrix*, *Emerald Dusk*, *Pure OLED*), floating clock + focus gauge, 4-column sculpted app icons, and frosted 4-icon bottom dock.
- **Swipe-Up 4-Column App Drawer**: Live search, Pinned essentials strip, and long-press to lock strictly or pin to Home.
- **Zero-Bypass Iron Lock**: Per-app timed locks (`15m`, `30m`, `1h`, `2h`), Quick Deep Focus, Bedtime/Study schedules, and `MinuteLockAccessibilityService` deep guard.
- **Android Native Bridge**: `PackageManager` app & PNG icon query, `UsageStatsManager` live usage sync, and `SharedPreferences` rule persistence.

## Run & Build
```powershell
flutter analyze
flutter test
flutter run -d chrome
flutter build apk --release
```
