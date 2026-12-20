import 'package:screen_brightness/screen_brightness.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while a screen needs it (full-screen QR, a rest running), and the QR at
/// full brightness. Best effort: where the plugins are missing (tests, desktop) nothing happens.
abstract final class ScreenAwake {
  static int _holds = 0;

  /// Something is keeping the screen on.
  static bool get holding => _holds > 0;

  /// Each [hold] needs one [release]; the screen may sleep again when none is left.
  static Future<void> hold() async {
    if (++_holds == 1) await _wake(true);
  }

  static Future<void> release() async {
    if (_holds == 0) return;
    if (--_holds == 0) await _wake(false);
  }

  static Future<void> _wake(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {}
  }

  /// Full brightness for this app only; false gives the phone's own level back.
  static Future<void> fullBrightness(bool on) async {
    try {
      final b = ScreenBrightness.instance;
      on ? await b.setApplicationScreenBrightness(1) : await b.resetApplicationScreenBrightness();
    } catch (_) {}
  }
}
