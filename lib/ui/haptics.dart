import 'package:flutter/services.dart';

/// The app's three vibrations. The phone's own settings can turn them off. Nothing waits for them.
abstract final class AppHaptics {
  /// A small choice: a tab, a day, a set ticked.
  static void tick() {
    HapticFeedback.selectionClick();
  }

  /// Something worth noticing went through: booked, ordered, workout finished.
  static void success() {
    HapticFeedback.successNotification();
  }

  /// Look at the phone: the rest is over.
  static void alert() {
    HapticFeedback.warningNotification();
  }
}
