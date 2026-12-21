import Foundation

/// What the app (lib/core/phone_widget.dart) hands the home-screen widgets, in storage both can read.
/// Compiled into the app and the widget.
enum PhoneWidgetStore {
  private static let parts = ["look", "classes", "streak", "month", "pass", "package", "workout", "actions"]

  static var defaults: UserDefaults? { UserDefaults(suiteName: group) }

  static func save(_ values: [String: String]) {
    for (key, value) in values where parts.contains(key) { defaults?.set(value, forKey: key) }
  }

  static func clear() {
    for key in parts { defaults?.removeObject(forKey: key) }
  }

  /// The App Group. xtool (installs from Windows) puts its own prefix in the name, so a build with
  /// an embedded profile takes the name from there; App Store builds have none.
  private static let group: String = {
    let name = "com.forma.formaMember"
    if let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
      let data = try? Data(contentsOf: url),
      let profile = String(data: data, encoding: .isoLatin1),
      let found = profile.range(
        of: "group\\.[A-Za-z0-9.-]*" + NSRegularExpression.escapedPattern(for: name), options: .regularExpression)
    {
      return String(profile[found])
    }
    return "group." + name
  }()
}
