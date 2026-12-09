import 'package:flutter/material.dart';

/// Typography of the "Scoreboard" design system.
///
/// Cairo (bundled, Arabic + Latin) is the one reading face for all UI text.
/// Barlow Condensed is only for numerals: sessions, days, prices, times, codes.
/// Digits are Latin in both languages, so it works in Arabic too.
abstract final class AppType {
  static const body = 'Cairo';
  static const numerals = 'BarlowCondensed';

  /// MUI variant → Material slot (see design-system/index.html "Typography").
  static TextTheme textTheme(Color ink, Color muted) {
    TextStyle s(double size, FontWeight w, double height, {double spacing = 0, Color? color}) => TextStyle(
          fontFamily: body,
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: spacing,
          color: color ?? ink,
        );
    return TextTheme(
      displayLarge: s(44, FontWeight.w800, 1.1, spacing: -0.4),
      displayMedium: s(38, FontWeight.w800, 1.1, spacing: -0.4),
      displaySmall: s(34, FontWeight.w800, 1.1, spacing: -0.3), // h1
      headlineLarge: s(30, FontWeight.w800, 1.15, spacing: -0.3),
      headlineMedium: s(28, FontWeight.w800, 1.15, spacing: -0.3), // h2
      headlineSmall: s(24, FontWeight.w700, 1.2), // h3
      titleLarge: s(20, FontWeight.w700, 1.25), // h4
      titleMedium: s(18, FontWeight.w700, 1.3), // h5
      titleSmall: s(16, FontWeight.w700, 1.35), // h6
      bodyLarge: s(16, FontWeight.w400, 1.6), // body1
      bodyMedium: s(14, FontWeight.w400, 1.55), // body2
      bodySmall: s(12, FontWeight.w400, 1.45, color: muted), // caption
      labelLarge: s(15, FontWeight.w700, 1.2, spacing: 0.15), // button
      labelMedium: s(13, FontWeight.w600, 1.3),
      labelSmall: s(11, FontWeight.w700, 1.3, spacing: 1.3, color: muted), // overline
    );
  }
}

/// Numeral styles (Barlow Condensed, tabular figures). Colour is inherited.
abstract final class ScoreText {
  static const _features = [FontFeature.tabularFigures()];

  /// Barlow Condensed has Latin only; Arabic marks such as "م" in times fall back to Cairo.
  static const _fallback = [AppType.body];

  /// Hero numbers: sessions left, days left.
  static const score = TextStyle(
      fontFamily: AppType.numerals, fontSize: 64, fontWeight: FontWeight.w800, height: .9, fontFeatures: _features, fontFamilyFallback: _fallback);

  /// Stat numbers inside cards.
  static const stat = TextStyle(
      fontFamily: AppType.numerals, fontSize: 40, fontWeight: FontWeight.w800, height: .95, fontFeatures: _features, fontFamilyFallback: _fallback);

  /// Mid-size figures: class start times, monthly counts.
  static const time = TextStyle(
      fontFamily: AppType.numerals, fontSize: 22, fontWeight: FontWeight.w800, height: 1, fontFeatures: _features, fontFamilyFallback: _fallback);

  /// A short code read aloud at reception ("#1024").
  static const code = TextStyle(
      fontFamily: AppType.numerals, fontSize: 24, fontWeight: FontWeight.w700, height: 1, letterSpacing: 3, fontFeatures: _features, fontFamilyFallback: _fallback);

  /// Prices, times, order codes, counts in rows.
  static const num = TextStyle(
      fontFamily: AppType.numerals, fontSize: 18, fontWeight: FontWeight.w700, height: 1, letterSpacing: .4, fontFeatures: _features, fontFamilyFallback: _fallback);
}
