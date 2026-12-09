import 'package:flutter/widgets.dart';

/// Non-colour tokens of the "Scoreboard" design system (design-system/styles.css :root).
/// Screens use these instead of literal numbers.
abstract final class AppSpace {
  static const double s2 = 2, s4 = 4, s8 = 8, s12 = 12, s16 = 16, s20 = 20, s24 = 24, s32 = 32, s48 = 48, s64 = 64;

  /// Between items of one group (label ↔ value, chip ↔ chip).
  static const double gapRelated = s8;

  /// Between cards / groups.
  static const double gapSection = s16;

  /// Between major sections of a screen.
  static const double gapMajor = s32;

  /// Screen edge padding.
  static const double gutter = s16;

  /// Minimum touch target.
  static const double targetMin = 48;
}

/// Tight, athletic corners.
abstract final class AppRadius {
  static const double xs = 4, sm = 6, md = 8, lg = 12, full = 999;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 360);
  static const ease = Cubic(.2, .8, .2, 1);

  /// Small overshoot for selection (switch thumb, nav pill, segmented toggle).
  static const spring = Cubic(.34, 1.4, .5, 1);

  /// [d], or no animation when the phone asks to reduce motion.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;
}

/// Material state-layer opacities.
abstract final class AppStates {
  static const double hover = .08, focus = .12, pressed = .14, disabled = .38;
}
