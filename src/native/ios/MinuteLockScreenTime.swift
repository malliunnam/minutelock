import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

/**
 * Reference iOS Screen Time bridge for MinuteLock.
 * Requires the Family Controls capability & Apple entitlement after `npx expo prebuild`.
 */
@available(iOS 16.0, *)
final class MinuteLockScreenTimeManager {
    private let store = ManagedSettingsStore()

    func requestAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }

    func applyShield(selection: FamilyActivitySelection) {
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
    }

    func clearShield() {
        store.clearAllSettings()
    }
}
