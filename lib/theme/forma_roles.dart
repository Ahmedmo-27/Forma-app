import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'color_math.dart';

/// Every colour role of the "Scoreboard" design system (design-system/styles.css),
/// derived from just two gym inputs: a seed (brand) colour and a background.
///
/// [FormaRoles.derive] is a 1:1 port of `derive()` in design-system/derive.mjs;
/// every on-* pair it returns is WCAG-checked (≥ 4.5:1 text, ≥ 3:1 UI).
@immutable
class FormaRoles extends ThemeExtension<FormaRoles> {
  const FormaRoles({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceSunken,
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.subtle,
    required this.border,
    required this.borderStrong,
    required this.primary,
    required this.onPrimary,
    required this.primaryInk,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.bar,
    required this.onBar,
    required this.barSel,
    required this.onBarSel,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Brightness brightness;

  /// Screen ground (the gym's background in light mode).
  final Color bg;
  final Color surface;
  final Color surfaceSunken;

  /// Main text and icon colour; also the inverse fill (selected chip, snackbar).
  final Color ink;
  final Color onInk;
  final Color muted;
  final Color subtle;
  final Color border;
  final Color borderStrong;

  /// The gym's seed, used as a fill (brand block, contained button).
  final Color primary;
  final Color onPrimary;

  /// Text-safe seed: links, progress, focus, selected outlines.
  final Color primaryInk;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// Navigation bar: a dark band in every gym and mode.
  final Color bar;
  final Color onBar;
  final Color barSel;
  final Color onBarSel;

  final Color success, onSuccess, successContainer, onSuccessContainer;
  final Color warning, onWarning, warningContainer, onWarningContainer;
  final Color error, onError, errorContainer, onErrorContainer;
  final Color info, onInfo, infoContainer, onInfoContainer;

  static FormaRoles of(BuildContext context) => Theme.of(context).extension<FormaRoles>()!;

  /// Brand fill with depth: the seed sweeping into a deeper, slightly hue-turned
  /// shade. The far end only moves away from [onPrimary], so text stays ≥ 4.5:1.
  LinearGradient get brandGradient {
    final s = ColorMath.toOklch(primary);
    final lighten = ColorMath.luminance(onPrimary) < ColorMath.luminance(primary); // dark text → go lighter
    final end = ColorMath.fit(
      ColorMath.oklch((s[0] + (lighten ? .1 : -.12)).clamp(0.0, 1.0), s[1] * 1.1, s[2] + 18),
      onPrimary,
      4.5,
      lighten ? 1 : -1,
    );
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [primary, end],
    );
  }

  /// Stripe paint over [brandGradient]: shades away from [onPrimary], so it only adds contrast.
  Color get brandStripe =>
      (ColorMath.luminance(onPrimary) > ColorMath.luminance(primary) ? const Color(0xFF000000) : _white).withValues(
        alpha: .09,
      );

  /// Soft lift under cards, tinted with the gym colour. None in dark mode, where the border carries it.
  List<BoxShadow> get cardShadow => brightness == Brightness.dark
      ? const []
      : [
          BoxShadow(
            color: Color.lerp(ink, primary, .35)!.withValues(alpha: .10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(color: ink.withValues(alpha: .05), blurRadius: 2, offset: const Offset(0, 1)),
        ];

  static const _statusHues = {'success': 145.0, 'warning': 70.0, 'error': 27.0, 'info': 250.0};
  static const _white = Color(0xFFFFFFFF);

  /// Derives every role from the gym's [seed] and [background].
  factory FormaRoles.derive({required Color seed, required Color background, required Brightness brightness}) {
    final oklch = ColorMath.oklch, fit = ColorMath.fit, contrast = ColorMath.contrast, lch = ColorMath.toOklch;
    seed = ColorMath.quantize(seed);
    background = ColorMath.quantize(background);
    final s = lch(seed);
    final sc = s[1], h = s[2], tint = math.min(sc, 0.03);
    final light = brightness == Brightness.light;
    final status = <String, List<Color>>{};

    late Color bg, surface, sunken, ink, onInk, muted, subtle, border, borderStrong;
    late Color primary, onPrimary, primaryInk, primaryContainer, onPrimaryContainer;
    if (light) {
      final bgIsDark = lch(background)[0] < 0.55;
      bg = bgIsDark ? oklch(0.985, tint * 0.4, h) : background; // a dark gym bg only drives dark mode
      // A mid-tone gym background (e.g. saturated red) is lightened until body text on it reaches 7:1.
      final ink0 = oklch(0.2, tint, h);
      if (contrast(ink0, bg) < 7) bg = fit(bg, ink0, 7, 1);
      surface = _white;
      // Ground-led neutrals: a tinted background (Forma cream) sets the neutral hue, else the seed does.
      final b = lch(bg);
      final nh = b[1] > 0.01 ? b[2] : h, nt = b[1] > 0.01 ? math.min(b[1], 0.03) : tint;
      sunken = oklch(math.min(b[0], 0.975) - 0.035, nt * 0.8, nh);
      ink = oklch(0.2, tint, h);
      onInk = oklch(0.97, tint * 0.3, h);
      muted = fit(oklch(0.48, tint * 0.8, h), bg, 4.5, -1);
      subtle = fit(oklch(0.62, tint * 0.6, h), surface, 3, -1);
      border = oklch(0.88, nt * 0.7, nh);
      borderStrong = fit(oklch(0.7, nt * 0.6, nh), surface, 3, -1);
      primary = seed;
      onPrimary = contrast(_white, primary) >= contrast(ink, primary) ? _white : ink;
      if (contrast(onPrimary, primary) < 4.5) primary = fit(primary, onPrimary, 4.5, onPrimary == _white ? -1 : 1);
      primaryInk = fit(fit(seed, surface, 4.5, -1), bg, 4.5, -1);
      primaryContainer = oklch(0.93, math.min(sc, 0.07), h);
      onPrimaryContainer = fit(oklch(0.32, math.min(sc, 0.12), h), primaryContainer, 7, -1);
      _statusHues.forEach((k, hue) {
        final c = fit(oklch(0.55, 0.15, hue), surface, 4.5, -1);
        final cont = oklch(0.95, 0.04, hue);
        status[k] = [c, _white, cont, fit(oklch(0.38, 0.1, hue), cont, 6, -1)];
      });
    } else {
      bg = lch(background)[0] < 0.3 ? background : oklch(0.17, tint * 0.8, h);
      final bgL = lch(bg)[0];
      surface = oklch(bgL + 0.05, tint * 0.8, h);
      sunken = oklch(bgL - 0.03, tint * 0.8, h);
      ink = oklch(0.95, tint * 0.3, h);
      onInk = oklch(0.2, tint, h);
      muted = fit(oklch(0.72, tint * 0.6, h), surface, 4.5, 1);
      subtle = fit(oklch(0.58, tint * 0.6, h), surface, 3, 1);
      border = oklch(lch(surface)[0] + 0.08, tint * 0.6, h);
      borderStrong = fit(oklch(0.5, tint * 0.6, h), surface, 3, 1);
      primary = fit(oklch(math.max(s[0], 0.74), math.min(sc, 0.16), h), bg, 3, 1);
      final dark = oklch(0.18, tint, h);
      onPrimary = contrast(dark, primary) >= 4.5 ? dark : _white;
      if (contrast(onPrimary, primary) < 4.5) primary = fit(primary, onPrimary, 4.5, 1);
      primaryInk = fit(primary, surface, 4.5, 1);
      primaryContainer = oklch(0.3, math.min(sc, 0.08), h);
      onPrimaryContainer = fit(oklch(0.88, math.min(sc, 0.08), h), primaryContainer, 7, 1);
      _statusHues.forEach((k, hue) {
        final cont = oklch(0.3, 0.06, hue);
        status[k] = [
          fit(oklch(0.75, 0.14, hue), surface, 4.5, 1),
          oklch(0.18, 0.03, hue),
          cont,
          fit(oklch(0.88, 0.07, hue), cont, 6, 1),
        ];
      });
    }
    // Navigation: always a dark band; selected = the seed, lifted until it reads on the bar.
    final bar = light ? ink : oklch(0.12, tint * 0.8, h);
    final barSel = fit(oklch(math.max(s[0], 0.72), sc, h), bar, 4.5, 1);
    return FormaRoles(
      brightness: brightness,
      bg: bg,
      surface: surface,
      surfaceSunken: sunken,
      ink: ink,
      onInk: onInk,
      muted: muted,
      subtle: subtle,
      border: border,
      borderStrong: borderStrong,
      primary: primary,
      onPrimary: onPrimary,
      primaryInk: primaryInk,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      bar: bar,
      onBar: oklch(0.97, tint * 0.3, h),
      barSel: barSel,
      onBarSel: contrast(_white, barSel) >= contrast(bar, barSel) ? _white : bar,
      success: status['success']![0],
      onSuccess: status['success']![1],
      successContainer: status['success']![2],
      onSuccessContainer: status['success']![3],
      warning: status['warning']![0],
      onWarning: status['warning']![1],
      warningContainer: status['warning']![2],
      onWarningContainer: status['warning']![3],
      error: status['error']![0],
      onError: status['error']![1],
      errorContainer: status['error']![2],
      onErrorContainer: status['error']![3],
      info: status['info']![0],
      onInfo: status['info']![1],
      infoContainer: status['info']![2],
      onInfoContainer: status['info']![3],
    );
  }

  /// Role name (as in styles.css) → colour. Used by tests and debugging.
  Map<String, Color> toMap() => {
        'bg': bg,
        'surface': surface,
        'surface-sunken': surfaceSunken,
        'ink': ink,
        'on-ink': onInk,
        'muted': muted,
        'subtle': subtle,
        'border': border,
        'border-strong': borderStrong,
        'primary': primary,
        'on-primary': onPrimary,
        'primary-ink': primaryInk,
        'primary-container': primaryContainer,
        'on-primary-container': onPrimaryContainer,
        'success': success,
        'on-success': onSuccess,
        'success-container': successContainer,
        'on-success-container': onSuccessContainer,
        'warning': warning,
        'on-warning': onWarning,
        'warning-container': warningContainer,
        'on-warning-container': onWarningContainer,
        'error': error,
        'on-error': onError,
        'error-container': errorContainer,
        'on-error-container': onErrorContainer,
        'info': info,
        'on-info': onInfo,
        'info-container': infoContainer,
        'on-info-container': onInfoContainer,
        'bar': bar,
        'on-bar': onBar,
        'bar-sel': barSel,
        'on-bar-sel': onBarSel,
      };

  @override
  FormaRoles copyWith() => this;

  @override
  FormaRoles lerp(FormaRoles? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return FormaRoles(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surfaceSunken: l(surfaceSunken, other.surfaceSunken),
      ink: l(ink, other.ink),
      onInk: l(onInk, other.onInk),
      muted: l(muted, other.muted),
      subtle: l(subtle, other.subtle),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primaryInk: l(primaryInk, other.primaryInk),
      primaryContainer: l(primaryContainer, other.primaryContainer),
      onPrimaryContainer: l(onPrimaryContainer, other.onPrimaryContainer),
      bar: l(bar, other.bar),
      onBar: l(onBar, other.onBar),
      barSel: l(barSel, other.barSel),
      onBarSel: l(onBarSel, other.onBarSel),
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      error: l(error, other.error),
      onError: l(onError, other.onError),
      errorContainer: l(errorContainer, other.errorContainer),
      onErrorContainer: l(onErrorContainer, other.onErrorContainer),
      info: l(info, other.info),
      onInfo: l(onInfo, other.onInfo),
      infoContainer: l(infoContainer, other.infoContainer),
      onInfoContainer: l(onInfoContainer, other.onInfoContainer),
    );
  }
}
