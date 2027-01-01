import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
      let app = UIApplication.shared.delegate as? AppDelegate
    else { return }
    let window = UIWindow(windowScene: windowScene)
    let screen = FlutterViewController(engine: app.engine, nibName: nil, bundle: nil)
    // Keep the start screen until Flutter draws. Otherwise the screen is black for a moment.
    screen.loadDefaultSplashScreenView()
    window.rootViewController = screen
    self.window = window
    window.makeKeyAndVisible()
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    // The tap on an invitation has started the app.
    connectionOptions.userActivities.forEach(app.open)
  }

  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    (UIApplication.shared.delegate as? AppDelegate)?.open(userActivity)
  }

  private let aWhile = AWhileLonger()

  override func sceneDidEnterBackground(_ scene: UIScene) {
    super.sceneDidEnterBackground(scene)
    aWhile.begin()
  }

  override func sceneWillEnterForeground(_ scene: UIScene) {
    aWhile.end()
    super.sceneWillEnterForeground(scene)
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    aWhile.end()
    super.sceneDidDisconnect(scene)
  }
}

/// iOS stops an app about a second after the user leaves it. Later only the
/// radio wakes it up. This asks for some more time, so that what was just
/// started can end: a message on its way, a map area, the answer in the demo.
final class AWhileLonger {
  private static let seconds: TimeInterval = 20
  private var task = UIBackgroundTaskIdentifier.invalid
  private var timer: Timer?

  func begin() {
    end()
    // iOS may want it back earlier, and closes the app if it does not get it.
    task = UIApplication.shared.beginBackgroundTask { [weak self] in self?.end() }
    if task == .invalid { return }
    timer = Timer.scheduledTimer(withTimeInterval: Self.seconds, repeats: false) { [weak self] _ in
      self?.end()
    }
  }

  func end() {
    timer?.invalidate()
    timer = nil
    if task == .invalid { return }
    UIApplication.shared.endBackgroundTask(task)
    task = .invalid
  }
}
