import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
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
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "getPermissionStatus":
          var authorized = false
          #if canImport(FamilyControls) && canImport(ManagedSettings)
          if #available(iOS 16.0, *) {
            authorized = MinuteLockScreenTimeManager().isAuthorized()
          }
          #endif
          result([
            "usageAccessGranted": false,
            "overlayGranted": false,
            "accessibilityEnabled": false,
            "screenTimeAuthorized": authorized,
          ])
        case "requestScreenTimeAuthorization":
          #if canImport(FamilyControls) && canImport(ManagedSettings)
          if #available(iOS 16.0, *) {
            Task {
              do {
                let ok = try await MinuteLockScreenTimeManager().requestAuthorization()
                result(ok)
              } catch {
                result(false)
              }
            }
            return
          }
          #endif
          result(false)
        case "syncRules":
          if let args = call.arguments as? [String: Any],
             let payload = args["payloadJson"] as? String {
            UserDefaults.standard.set(payload, forKey: "minutelock_rules_json")
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
