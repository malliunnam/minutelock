# MinuteLock

**MinuteLock** is a cross-platform mobile app (React Native + Expo + TypeScript) designed to reduce phone addiction using a **Daily Scroll Budget + Strict App Blocker** model.

## Key Features Implemented
- **Scroll Budget Engine (`src/services/budgetEngine.ts`)**: Shared daily minute caps across app groups (e.g., *Social Scroll*, *Video Binge*), overnight schedule evaluation, and reset countdowns.
- **Interactive Simulation Mode (`src/context/MinuteLockContext.tsx`)**: Tap **Open App** on the Home dashboard to simulate live usage ticking down the budget and automatically triggering the **Strict Lock Shield** at `00:00`.
- **Strict Anti-Bypass Controls**: Locks budget editing and schedule changes once quotas are exhausted or during Quick Deep Focus sprints.
- **Native Blocker Bridge (`src/services/nativeBlockerBridge.ts`)**: Cross-platform bridge with reference Kotlin (`src/native/android/MinuteLockModule.kt`) and Swift (`src/native/ios/MinuteLockScreenTime.swift`) implementations for OS-level blocking via `npx expo prebuild`.

## Project Structure
```text
minutelock/
├── App.tsx
├── app.json
├── package.json
├── tsconfig.json
└── src/
    ├── components/
    │   ├── BudgetRing.tsx
    │   └── StrictLockModal.tsx
    ├── constants/
    │   └── theme.ts
    ├── context/
    │   └── MinuteLockContext.tsx
    ├── data/
    │   └── defaultState.ts
    ├── native/
    │   ├── android/MinuteLockModule.kt
    │   └── ios/MinuteLockScreenTime.swift
    ├── screens/
    │   ├── DashboardScreen.tsx
    │   ├── BudgetsScreen.tsx
    │   ├── SchedulesScreen.tsx
    │   └── InsightsScreen.tsx
    ├── services/
    │   ├── budgetEngine.ts
    │   └── nativeBlockerBridge.ts
    └── types/
        └── minutelock.ts
```

## Getting Started
```bash
npm install
npx expo install react react-native @types/react
npm test
npx expo start
```

To compile native Android/iOS blocker modules later:
```bash
npx expo prebuild
```
