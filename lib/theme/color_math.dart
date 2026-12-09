import 'dart:math' as math;
import 'dart:ui' show Color;

/// OKLCH ↔ sRGB conversion and WCAG contrast — a 1:1 port of
/// `design-system/derive.mjs`, so the app derives the same hexes as the style guide.
class ColorMath {
  ColorMath._();

  static double _lin(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  static double _delin(double c) => c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  static double _cbrt(double v) => v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

  static List<double> _rgb(Color c) => [c.r, c.g, c.b];

  static Color _fromRgb(List<double> rgb) {
    int ch(double v) => (v.clamp(0.0, 1.0) * 255).round();
    return Color.fromARGB(255, ch(rgb[0]), ch(rgb[1]), ch(rgb[2]));
  }

  /// Rounds a color to 8-bit channels, as hex strings do.
  static Color quantize(Color c) => _fromRgb(_rgb(c));

  /// [L, C, H°] in OKLCH.
  static List<double> toOklch(Color color) {
    final rgb = _rgb(quantize(color)).map(_lin).toList();
    final r = rgb[0], g = rgb[1], b = rgb[2];
    final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    final lL = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
    final a = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
    final bb = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
    return [lL, math.sqrt(a * a + bb * bb), math.atan2(bb, a) * 180 / math.pi];
  }

  static List<double> _linearFromOklch(double lL, double c, double h) {
    final a = c * math.cos(h * math.pi / 180), b = c * math.sin(h * math.pi / 180);
    final l = math.pow(lL + 0.3963377774 * a + 0.2158037573 * b, 3).toDouble();
    final m = math.pow(lL - 0.1055613458 * a - 0.0638541728 * b, 3).toDouble();
    final s = math.pow(lL - 0.0894841775 * a - 1.291485548 * b, 3).toDouble();
    return [
      4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
    ];
  }

  /// OKLCH → sRGB, reducing chroma until the color is inside the sRGB gamut.
  static Color oklch(double lL, double c, double h) {
    var chroma = c;
    for (var i = 0; i < 60; i++) {
      final rgb = _linearFromOklch(lL, chroma, h);
      if (rgb.every((v) => v >= -0.0005 && v <= 1.0005)) return _fromRgb(rgb.map(_delin).toList());
      chroma *= 0.95;
    }
    return _fromRgb(_linearFromOklch(lL, 0, h).map(_delin).toList());
  }

  static double luminance(Color c) {
    final rgb = _rgb(quantize(c)).map(_lin).toList();
    return 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
  }

  /// WCAG 2 contrast ratio (1–21).
  static double contrast(Color a, Color b) {
    final x = luminance(a), y = luminance(b);
    final hi = math.max(x, y), lo = math.min(x, y);
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Moves the lightness of [color] (hue and chroma kept) in [dir] (+1 lighter, -1 darker)
  /// until it reaches [min] contrast against [against].
  static Color fit(Color color, Color against, double min, int dir) {
    final o = toOklch(color);
    var lL = o[0];
    var out = quantize(color);
    for (var i = 0; i < 100 && contrast(out, against) < min; i++) {
      lL += dir * 0.01;
      out = oklch(lL, o[1], o[2]);
    }
    return out;
  }
}
