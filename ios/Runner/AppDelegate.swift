import Flutter
import UIKit
import WidgetKit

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
    // lib/core/phone_widget.dart hands over what the home-screen widget shows.
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PhoneWidget") else { return }
    FlutterMethodChannel(name: "forma/phone_widget", binaryMessenger: registrar.messenger())
      .setMethodCallHandler { call, result in
        switch call.method {
        case "save": PhoneWidgetStore.save(call.arguments as? [String: String] ?? [:])
        case "clear": PhoneWidgetStore.clear()
        case "opened":
          // The section of the widget that opened the app, once.
          defer { SceneDelegate.opened = nil }
          return result(SceneDelegate.opened)
        default: return result(FlutterMethodNotImplemented)
        }
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      }
  }
}
