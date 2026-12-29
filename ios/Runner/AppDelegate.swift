import AVFoundation
import Flutter
import UIKit
import UserNotifications

/// The app's Dart code belongs to the app and not to the screen. When iOS
/// starts the app only because of Bluetooth there is no screen, but the
/// connection still has to be handled.
@main
@objc class AppDelegate: FlutterAppDelegate {
  let engine = FlutterEngine(name: "main", project: nil, allowHeadlessExecution: true)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UIDevice.current.isBatteryMonitoringEnabled = true
    UNUserNotificationCenter.current().delegate = self
    let byBluetooth = launchOptions?[.bluetoothCentrals] != nil
    engine.run()
    GeneratedPluginRegistrant.register(with: engine)
    FlutterMethodChannel(name: "mesh/phone", binaryMessenger: engine.binaryMessenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "info":
          let device = UIDevice.current
          result([
            "battery": device.batteryLevel < 0 ? nil : Int((device.batteryLevel * 100).rounded()),
            "charging": device.batteryState == .charging || device.batteryState == .full,
            "lowPower": ProcessInfo.processInfo.isLowPowerModeEnabled,
            "model": Self.model(),
            "version": Self.version(),
            "system": "\(device.systemName) \(device.systemVersion)",
            "startedByBluetooth": byBluetooth,
          ] as [String: Any?])
        case "camera":
          Self.camera(ask: call.arguments as? Bool ?? false, result)
        case "isNewScreen":
          result(false)  // iOS reports every tap by itself.
        case "keepAlive":
          result(nil)  // Not needed: the Bluetooth background mode does it.
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Whether the app may use the camera. With [ask] the user is asked if that is still open.
  private static func camera(ask: Bool, _ result: @escaping FlutterResult) {
    if ask && AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
      AVCaptureDevice.requestAccess(for: .video) { yes in
        DispatchQueue.main.async { result(yes) }
      }
    } else {
      result(AVCaptureDevice.authorizationStatus(for: .video) == .authorized)
    }
  }

  private static func version() -> String {
    let info = Bundle.main.infoDictionary
    return "\(info?["CFBundleShortVersionString"] ?? "?") (\(info?["CFBundleVersion"] ?? "?"))"
  }

  /// For example "iPhone17,3". The name of the phone is not read.
  private static func model() -> String {
    var info = utsname()
    uname(&info)
    return withUnsafeBytes(of: &info.machine) { raw in
      String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self)
    }
  }
}
