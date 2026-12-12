import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_config.dart';
import '../models/gym_branding.dart';

/// Persists the session between launches.
///
/// The bearer token goes to the platform keystore. The gym branding is not
/// secret; it is cached in preferences so the app opens in the gym's colors
/// before the first network call returns.
class SessionStore {
  SessionStore({FlutterSecureStorage? secure}) : _secure = secure ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secure;

  static const _tokenKey = 'forma_member_token';
  static const _gymKey = 'forma_member_gym';
  static const _lastUsernameKey = 'forma_member_last_username';
  static const _appConfigKey = 'forma_member_app_config';
  static const _localeKey = 'forma_member_locale';
  static const _themeModeKey = 'forma_member_theme_mode';
  static const _profileKey = 'forma_member_profile';

  Future<String?> readToken() => _secure.read(key: _tokenKey);

  Future<void> writeToken(String token) => _secure.write(key: _tokenKey, value: token);

  /// The last `/me` answer, so the home screen and the check-in QR work
  /// offline. It holds the member's details, so it lives in the keystore.
  Future<Map<String, dynamic>?> readProfileJson() async {
    final raw = await _secure.read(key: _profileKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeProfileJson(Map<String, dynamic> json) =>
      _secure.write(key: _profileKey, value: jsonEncode(json));

  Future<GymBranding?> readGym() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_gymKey);
    if (raw == null) return null;
    try {
      return GymBranding.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeGym(GymBranding gym) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gymKey, jsonEncode(gym.toJson()));
  }

  /// Cached so the app opens with the right tabs before /me answers.
  Future<AppConfig?> readAppConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_appConfigKey);
    if (raw == null) return null;
    try {
      return AppConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeAppConfig(AppConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appConfigKey, jsonEncode(config.toJson()));
  }

  /// "en", "ar", or null to follow the phone's language.
  Future<String?> readLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey);
  }

  Future<void> writeLocale(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, code);
    }
  }

  /// "light", "dark", or null to follow the phone.
  Future<String?> readThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey);
  }

  Future<void> writeThemeMode(String? mode) async {
    final prefs = await SharedPreferences.getInstance();
    if (mode == null) {
      await prefs.remove(_themeModeKey);
    } else {
      await prefs.setString(_themeModeKey, mode);
    }
  }

  Future<String?> readLastUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUsernameKey);
  }

  Future<void> writeLastUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUsernameKey, username);
  }

  /// Signs out on this device. Keeps the last username to prefill the form.
  Future<void> clear() async {
    await _secure.delete(key: _tokenKey);
    await _secure.delete(key: _profileKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gymKey);
    await prefs.remove(_appConfigKey);
  }
}
