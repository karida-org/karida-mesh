import CoreLocation
import Flutter
import UIKit

/// Where the phone points: degrees from true north and how many degrees that
/// can be wrong, or "missing" when the phone has no compass.
final class CompassStream: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  override init() {
    super.init()
    // iOS needs a rough place to know true north. The exact one comes from PlaceStream.
    manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
    manager.headingFilter = 1
    manager.delegate = self
  }

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      eventSink("missing")
      return nil
    }
    sink = eventSink
    begin()
    return nil
  }

  /// Starting the place without permission, or with location off, would make iOS ask.
  private func begin() {
    manager.stopUpdatingLocation()
    switch manager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse: manager.startUpdatingLocation()
    default: break
    }
    manager.headingOrientation = Self.top()
    manager.startUpdatingHeading()
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    manager.stopUpdatingHeading()
    manager.stopUpdatingLocation()
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading heading: CLHeading) {
    let top = Self.top()
    if manager.headingOrientation != top {
      // This one still belongs to the old upper edge. The next one comes at once.
      manager.headingOrientation = top
      return
    }
    // Below zero: true north is not known yet.
    guard heading.trueHeading >= 0 else { return }
    // Below zero: the compass cannot be trusted at all.
    let error = heading.headingAccuracy < 0 ? 180 : heading.headingAccuracy
    sink?([heading.trueHeading, error])
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if sink != nil { begin() }
  }

  /// The edge of the phone that is the upper one on the screen. The two names
  /// for sideways are the wrong way round in iOS: one is about the phone, the
  /// other about the screen.
  private static func top() -> CLDeviceOrientation {
    let screen = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    switch screen?.interfaceOrientation {
    case .landscapeLeft: return .landscapeRight
    case .landscapeRight: return .landscapeLeft
    case .portraitUpsideDown: return .portraitUpsideDown
    default: return .portrait
    }
  }
}
