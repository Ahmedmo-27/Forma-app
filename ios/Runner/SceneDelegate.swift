import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// The section of the home-screen widget that opened the app ("forma-widget://workout");
  /// lib/core/phone_widget.dart asks for it.
  static var opened: String?

  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    keep(connectionOptions.urlContexts)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    keep(URLContexts)
  }

  private func keep(_ contexts: Set<UIOpenURLContext>) {
    guard let url = contexts.first?.url, url.scheme == "forma-widget" else { return }
    SceneDelegate.opened = url.host
  }
}
