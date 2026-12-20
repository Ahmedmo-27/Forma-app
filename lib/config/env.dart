import 'package:flutter/foundation.dart';

/// Build-time configuration.
///
/// The environment is picked with APP_ENV (default: dev):
///   flutter run                                  -> dev, local backend on port 5000
///   flutter run --dart-define=APP_ENV=prod       -> production API
///
/// API_BASE_URL overrides either one, e.g. for a phone on the LAN:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5000/api
class Env {
  static const String appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  static bool get isDev => appEnv == 'dev';
  static bool get isProd => appEnv == 'prod';

  static const String _overrideBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _prodBaseUrl = 'https://api.forma-official.com/api';
  static const int _devPort = 5000;

  /// In dev, reaches the backend running on this PC. The Android emulator sees
  /// the host's localhost as 10.0.2.2; iOS simulator, desktop and web use localhost.
  static String get apiBaseUrl {
    if (_overrideBaseUrl.isNotEmpty) return _overrideBaseUrl;
    if (isProd) return _prodBaseUrl;
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
    return 'http://$host:$_devPort/api';
  }

  /// Crash and error reports (Sentry project forma-member). On in prod builds only; SENTRY_DSN overrides,
  /// e.g. to try reporting from a dev build. A DSN only lets the app send events, so it is not a secret.
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: appEnv == 'prod'
        ? 'https://762e996aebc0939e7f5e3c53f4262a86@o4512482498969600.ingest.de.sentry.io/4512625043308624'
        : '',
  );

  /// Public Forma site, home of the privacy policy linked from the store listings.
  static const String siteOrigin = 'https://www.forma-official.com';

  /// Privacy policy in the app's language (Arabic has its own page).
  static Uri privacyPolicyUri(String? languageCode) =>
      Uri.parse(languageCode == 'ar' ? '$siteOrigin/ar/privacy' : '$siteOrigin/privacy');

  /// Origin without the /api suffix, for public files such as /uploads/logo-*.
  static String get apiOrigin {
    final uri = Uri.parse(apiBaseUrl);
    return uri.replace(path: '', query: null, fragment: null).toString().replaceAll(RegExp(r'/+$'), '');
  }

  /// Turns a server-relative path ("/uploads/logo.png") into a full URL.
  static String? resolveAssetUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$apiOrigin${path.startsWith('/') ? '' : '/'}$path';
  }
}
