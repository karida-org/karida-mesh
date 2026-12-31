import AVFoundation
import CoreLocation
import Flutter
import UIKit
import UserNotifications

/// The app's Dart code belongs to the app and not to the screen. When iOS
/// starts the app only because of Bluetooth there is no screen, but the
/// connection still has to be handled.
@main
@objc class AppDelegate: FlutterAppDelegate {
  private let location = LocationQuestion()
  private let place = PlaceStream()
  /// A tapped invitation, until the Dart code asks for it. Only in memory: it holds a key.
  private var link: String?
  private lazy var phone = FlutterMethodChannel(
    name: "mesh/phone", binaryMessenger: engine.binaryMessenger)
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
    phone.setMethodCallHandler { [weak self, location] call, result in
        switch call.method {
        case "takeLink":
          result(self?.link)
          self?.link = nil
        case "info":
          let device = UIDevice.current
          result([
            "battery": device.batteryLevel < 0 ? nil : Int((device.batteryLevel * 100).rounded()),
            "charging": device.batteryState == .charging || device.batteryState == .full,
            "lowPower": ProcessInfo.processInfo.isLowPowerModeEnabled,
            "model": Self.model(),
            "version": Self.appVersion(),
            "system": "\(device.systemName) \(device.systemVersion)",
            "startedByBluetooth": byBluetooth,
          ] as [String: Any?])
        case "camera":
          Self.camera(ask: call.arguments as? Bool ?? false, result)
        case "location":
          location.answer(ask: call.arguments as? Bool ?? false, result)
        case "openSettings":
          if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
          }
          result(nil)
        case "isNewScreen":
          result(false)  // iOS reports every tap by itself.
        case "keepMapsOutOfBackup":
          Self.keepMapsOutOfBackup()
          result(nil)
        case "keepAlive":
          result(nil)  // Not needed: the Bluetooth background mode does it.
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    FlutterEventChannel(name: "mesh/place", binaryMessenger: engine.binaryMessenger)
      .setStreamHandler(place)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Every link the system gives to the app comes here. What is in it is checked in the Dart code.
  func open(_ activity: NSUserActivity) {
    guard activity.activityType == NSUserActivityTypeBrowsingWeb,
      let url = activity.webpageURL, url.scheme == "https",
      url.host?.lowercased() == "karida.jp", ["/join", "/join/"].contains(url.path),
      url.absoluteString.count <= 5000
    else { return }
    link = url.absoluteString
    phone.invokeMethod("linkArrived", arguments: nil)
  }

  /// The map package keeps everything in this file and its helpers.
  private static func keepMapsOutOfBackup() {
    let files = FileManager.default
    guard let folder = files.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
      let all = try? files.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    else { return }
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    for var file in all where file.lastPathComponent.hasPrefix("maplibre_native.db") {
      try? file.setResourceValues(values)
    }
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

  private static func appVersion() -> String {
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

/// Asks whether the map may show where the phone is.
final class LocationQuestion: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var waiting: [FlutterResult] = []

  override init() {
    super.init()
    manager.delegate = self
  }

  /// Answers "granted", "denied" or "off", and with [ask] first asks the user.
  func answer(ask: Bool, _ result: @escaping FlutterResult) {
    if manager.authorizationStatus == .notDetermined && ask {
      waiting.append(result)
      manager.requestWhenInUseAuthorization()
    } else {
      tell([result])
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if manager.authorizationStatus == .notDetermined || waiting.isEmpty { return }
    let all = waiting
    waiting = []
    tell(all)
  }

  private func tell(_ results: [FlutterResult]) {
    let status = manager.authorizationStatus
    let word: String
    switch status {
    case .authorizedAlways, .authorizedWhenInUse: word = "granted"
    default: word = "denied"
    }
    // This can take a moment, so not where the screen is drawn.
    DispatchQueue.global().async {
      let on = CLLocationManager.locationServicesEnabled()
      DispatchQueue.main.async { results.forEach { $0(on ? word : "off") } }
    }
  }
}

/// Where the phone is: latitude, longitude and accuracy, or null when location
/// is off or not allowed.
final class PlaceStream: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  override init() {
    super.init()
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.pausesLocationUpdatesAutomatically = false
    manager.delegate = self
  }

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    sink = eventSink
    begin()
    return nil
  }

  /// Starting without permission, or with location off, would make iOS ask.
  private func begin() {
    manager.stopUpdatingLocation()
    switch manager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse: manager.startUpdatingLocation()
    default: sink?(nil)
    }
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    manager.stopUpdatingLocation()
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations all: [CLLocation]) {
    // Without the exact location, iOS sends a new place only a few times an hour.
    let oldest: TimeInterval = manager.accuracyAuthorization == .fullAccuracy ? 20 : 1800
    guard let l = all.last, l.horizontalAccuracy >= 0, -l.timestamp.timeIntervalSinceNow < oldest else { return }
    sink?([l.coordinate.latitude, l.coordinate.longitude, l.horizontalAccuracy])
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    // Other errors only mean that it takes longer.
    if (error as? CLError)?.code == .denied { sink?(nil) }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if sink != nil { begin() }
  }
}
