import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let rulesStorageKey = "minutelock_rules_json"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MinuteLockBlocker")
    if let messenger = registrar?.messenger() {
      let channel = FlutterMethodChannel(
        name: "com.minutelock/blocker",
        binaryMessenger: messenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else {
          result(nil)
          return
        }

        switch call.method {
        case "getPermissionStatus":
          var authorized = false
          #if canImport(FamilyControls) && canImport(ManagedSettings)
          if #available(iOS 16.0, *) {
            authorized = MinuteLockScreenTimeManager.shared.isAuthorized()
          }
          #endif
          result([
            "usageAccessGranted": false,
            "overlayGranted": false,
            "accessibilityEnabled": false,
            "screenTimeAuthorized": authorized,
            "isDefaultLauncher": false,
          ])

        case "requestScreenTimeAuthorization":
          #if canImport(FamilyControls) && canImport(ManagedSettings)
          if #available(iOS 16.0, *) {
            Task {
              do {
                let ok = try await MinuteLockScreenTimeManager.shared.requestAuthorization()
                if ok, let saved = UserDefaults.standard.string(forKey: self.rulesStorageKey) {
                  MinuteLockScreenTimeManager.shared.applyShieldFromRulesJson(saved)
                }
                result(ok)
              } catch {
                result(false)
              }
            }
            return
          }
          #endif
          result(false)

        case "openIosFamilyActivityPicker":
          #if canImport(FamilyControls) && canImport(ManagedSettings)
          if #available(iOS 16.0, *) {
            DispatchQueue.main.async {
              guard let root = self.activeRootViewController() else {
                result(false)
                return
              }
              MinuteLockScreenTimeManager.shared.presentFamilyActivityPicker(from: root) { saved in
                result(saved)
              }
            }
            return
          }
          #endif
          result(false)

        case "syncRules":
          if let args = call.arguments as? [String: Any],
             let payload = args["payloadJson"] as? String {
            UserDefaults.standard.set(payload, forKey: self.rulesStorageKey)
            #if canImport(FamilyControls) && canImport(ManagedSettings)
            if #available(iOS 16.0, *) {
              MinuteLockScreenTimeManager.shared.applyShieldFromRulesJson(payload)
            }
            #endif
          }
          result(nil)

        case "loadRules":
          let saved = UserDefaults.standard.string(forKey: self.rulesStorageKey)
          result(saved)

        case "launchApp":
          let pkg = ((call.arguments as? [String: Any])?["packageName"] as? String ?? "").lowercased()
          // Always allow native iOS Phone Dialer & Messages URL schemes safely.
          if pkg.contains("dialer") || pkg.contains("phone") || pkg.contains("contacts") {
            self.openScheme("tel://", result: result)
          } else if pkg.contains("messaging") || pkg.contains("mms") || pkg.contains("sms") {
            self.openScheme("sms://", result: result)
          } else {
            result(false)
          }

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private func openScheme(_ urlString: String, result: @escaping FlutterResult) {
    guard let url = URL(string: urlString) else {
      result(false)
      return
    }
    DispatchQueue.main.async {
      if UIApplication.shared.canOpenURL(url) {
        UIApplication.shared.open(url, options: [:]) { success in
          result(success)
        }
      } else {
        result(false)
      }
    }
  }

  private func activeRootViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive }
    let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
    return window?.rootViewController
  }
}
