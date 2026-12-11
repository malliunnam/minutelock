import Foundation
import SwiftUI
import UIKit

#if canImport(FamilyControls) && canImport(ManagedSettings)
import FamilyControls
import ManagedSettings

@available(iOS 16.0, *)
final class MinuteLockScreenTimeManager {
    static let shared = MinuteLockScreenTimeManager()

    private let store = ManagedSettingsStore()
    private let selectionStorageKey = "minutelock_ios_family_selection"
    private let rulesStorageKey = "minutelock_rules_json"

    private init() {}

    func requestAuthorization() async throws -> Bool {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        return AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func isAuthorized() -> Bool {
        AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func loadSavedSelection() -> FamilyActivitySelection {
        guard let data = UserDefaults.standard.data(forKey: selectionStorageKey),
              let decoded = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data)
        else {
            return FamilyActivitySelection()
        }
        return decoded
    }

    func saveSelection(_ selection: FamilyActivitySelection) {
        if let encoded = try? PropertyListEncoder().encode(selection) {
            UserDefaults.standard.set(encoded, forKey: selectionStorageKey)
        }
    }

    @MainActor
    func presentFamilyActivityPicker(
        from presenter: UIViewController,
        completion: @escaping (Bool) -> Void
    ) {
        let initial = loadSavedSelection()
        let pickerView = MinuteLockFamilyPickerSheet(
            initialSelection: initial,
            onCancel: {
                presenter.dismiss(animated: true) {
                    completion(false)
                }
            },
            onSave: { [weak self] updated in
                self?.saveSelection(updated)
                if let savedRules = UserDefaults.standard.string(forKey: self?.rulesStorageKey ?? "") {
                    self?.applyShieldFromRulesJson(savedRules)
                }
                presenter.dismiss(animated: true) {
                    completion(true)
                }
            }
        )
        let host = UIHostingController(rootView: pickerView)
        host.modalPresentationStyle = .formSheet
        presenter.present(host, animated: true)
    }

    func applyShieldFromRulesJson(_ payloadJson: String) {
        guard isAuthorized() else { return }

        let shouldBlockNow = evaluateShouldShieldFromRulesJson(payloadJson)
        if !shouldBlockNow {
            clearShield()
            return
        }

        let selection = loadSavedSelection()
        if selection.applicationTokens.isEmpty && selection.categoryTokens.isEmpty {
            return
        }

        store.shield.applications = selection.applicationTokens.isEmpty
            ? nil
            : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : ShieldSettings.ActivityCategoryPolicy.specific(selection.categoryTokens)
    }

    func clearShield() {
        store.clearAllSettings()
    }

    private func evaluateShouldShieldFromRulesJson(_ payloadJson: String) -> Bool {
        guard let data = payloadJson.data(using: .utf8),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return false
        }

        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)

        if let zenEndsAtMs = root["zenEndsAtMs"] as? NSNumber, zenEndsAtMs.int64Value > nowMs {
            return true
        }
        if let quickFocusEndsAtMs = root["quickFocusEndsAtMs"] as? NSNumber,
           quickFocusEndsAtMs.int64Value > nowMs {
            return true
        }
        if let lockMap = root["appLockUntilMs"] as? [String: Any] {
            for (_, val) in lockMap {
                if let untilMs = val as? NSNumber, untilMs.int64Value > nowMs {
                    return true
                }
            }
        }
        if let schedules = root["schedules"] as? [[String: Any]],
           isAnyScheduleActive(schedules, date: Date()) {
            return true
        }

        if let apps = root["apps"] as? [[String: Any]],
           let groups = root["groups"] as? [[String: Any]] {
            var groupLimitSecs: [String: Int] = [:]
            for g in groups {
                if let id = g["id"] as? String,
                   let mins = g["dailyLimitMinutes"] as? Int {
                    groupLimitSecs[id] = mins * 60
                }
            }

            var groupUsedSecs: [String: Int] = [:]
            for a in apps {
                guard (a["isSelected"] as? Bool) == true,
                      let gid = a["groupId"] as? String else { continue }
                let mins = (a["usedMinutesToday"] as? Int) ?? 0
                let secs = (a["usedSecondsRemainder"] as? Int) ?? 0
                groupUsedSecs[gid, default: 0] += (mins * 60) + secs
            }

            for (gid, limit) in groupLimitSecs {
                if limit > 0 && (groupUsedSecs[gid] ?? 0) >= limit {
                    return true
                }
            }
        }

        return false
    }

    private func isAnyScheduleActive(_ schedules: [[String: Any]], date: Date) -> Bool {
        let cal = Calendar.current
        // Match Dart weekday mapping: 0=Sun, 1=Mon .. 6=Sat
        let iosWeekday = cal.component(.weekday, from: date) - 1 // 0=Sun .. 6=Sat
        let prevWeekday = (iosWeekday + 6) % 7
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        let nowMins = hour * 60 + minute

        for s in schedules {
            guard (s["enabled"] as? Bool) == true else { continue }
            let days = (s["daysOfWeek"] as? [Int]) ?? []
            let startH = (s["startHour"] as? Int) ?? 0
            let startM = (s["startMinute"] as? Int) ?? 0
            let endH = (s["endHour"] as? Int) ?? 0
            let endM = (s["endMinute"] as? Int) ?? 0
            let startTotal = startH * 60 + startM
            let endTotal = endH * 60 + endM

            if startTotal <= endTotal {
                if days.contains(iosWeekday) && nowMins >= startTotal && nowMins < endTotal {
                    return true
                }
            } else {
                // Overnight window (e.g. 22:30 -> 06:30)
                if days.contains(iosWeekday) && nowMins >= startTotal {
                    return true
                }
                if days.contains(prevWeekday) && nowMins < endTotal {
                    return true
                }
            }
        }
        return false
    }
}

@available(iOS 16.0, *)
private struct MinuteLockFamilyPickerSheet: View {
    @State private var selection: FamilyActivitySelection
    let onCancel: () -> Void
    let onSave: (FamilyActivitySelection) -> Void

    init(
        initialSelection: FamilyActivitySelection,
        onCancel: @escaping () -> Void,
        onSave: @escaping (FamilyActivitySelection) -> Void
    ) {
        _selection = State(initialValue: initialSelection)
        self.onCancel = onCancel
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            FamilyActivityPicker(selection: $selection)
                .navigationTitle("Select Apps to Guard")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", action: onCancel)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            onSave(selection)
                        }
                    }
                }
        }
    }
}
#endif
