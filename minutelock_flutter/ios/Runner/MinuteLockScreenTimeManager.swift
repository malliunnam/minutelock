import Foundation

#if canImport(FamilyControls) && canImport(ManagedSettings)
import FamilyControls
import ManagedSettings

@available(iOS 16.0, *)
final class MinuteLockScreenTimeManager {
    private let store = ManagedSettingsStore()

    func requestAuthorization() async throws -> Bool {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        return AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func isAuthorized() -> Bool {
        AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func clearShield() {
        store.clearAllSettings()
    }
}
#endif
