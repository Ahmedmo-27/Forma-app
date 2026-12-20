import 'package:flutter/material.dart';

/// Dart port of Frontend/src/lib/brandingTheme.js.
///
/// A gym's saved palette is merged over the Forma defaults. A palette that is
/// empty, the old Leap starter colors, or identical to Forma keeps the Forma
/// look, exactly like the web portal.
class FormaPalette {
  const FormaPalette({
    required this.navbar,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.text,
    required this.icon,
    this.isTenantBranded = false,
  });

  final Color navbar;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color text;
  final Color icon;

  /// False when the gym has no custom palette and the app shows Forma's own.
  final bool isTenantBranded;

  /// The gym's brand colour. With [background], the only palette input the
  /// app's theme reads; every other role is derived (see FormaRoles.derive).
  /// navbar / secondary / accent / text / icon still style the web dashboard.
  Color get seed => primary;

  static const Map<String, String> defaults = {
    'navbar': '#142843',
    'primary': '#142843',
    'secondary': '#1E3A5F',
    'accent': '#1E3A5F',
    'background': '#FCF3E2',
    'text': '#142843',
    'icon': '#142843',
  };

  static const Set<String> _leapStarter = {'#44298C', '#1E1535', '#5B38BA', '#6D47CC', '#160F2A', '#F4F5F7'};

  /// Sand border color used by the Forma sign-in card.
  static const Color sand = Color(0xFFE6DCC8);

  /// Behind the logo while the app starts. Same as ic_launcher_background (Android) and
  /// LaunchScreen.storyboard (iOS), so the phone's launch screen runs into the app's own.
  static const Color launch = Color(0xFF192A46);

  static final FormaPalette forma = _fromHex(defaults, branded: false);

  /// Same as normalizeHexColor() in Frontend/src/lib/validation.js.
  static String? normalizeHex(String? value) {
    if (value == null) return null;
    var str = value.trim();
    if (!str.startsWith('#')) str = '#$str';
    final short = RegExp(r'^#([0-9a-fA-F]{3})$');
    if (short.hasMatch(str)) {
      return '#${str[1]}${str[1]}${str[2]}${str[2]}${str[3]}${str[3]}'.toUpperCase();
    }
    if (RegExp(r'^#([0-9a-fA-F]{6})$').hasMatch(str)) return str.toUpperCase();
    return null;
  }

  static Color hexToColor(String hex) => Color(int.parse('FF${hex.substring(1)}', radix: 16));

  /// workspacePalette() from brandingTheme.js, resolved to colors.
  factory FormaPalette.fromTenant(Map<String, String>? saved) {
    final normalized = <String, String>{};
    for (final key in defaults.keys) {
      final hex = normalizeHex(saved?[key]);
      if (hex != null) normalized[key] = hex;
    }
    if (normalized.isEmpty || normalized.values.every(_leapStarter.contains)) return forma;

    final resolved = {...defaults, ...normalized};
    final matchesForma = defaults.keys.every((k) => resolved[k] == defaults[k]);
    if (matchesForma) return forma;
    return _fromHex(resolved, branded: true);
  }

  static FormaPalette _fromHex(Map<String, String> hex, {required bool branded}) => FormaPalette(
        navbar: hexToColor(hex['navbar']!),
        primary: hexToColor(hex['primary']!),
        secondary: hexToColor(hex['secondary']!),
        accent: hexToColor(hex['accent']!),
        background: hexToColor(hex['background']!),
        text: hexToColor(hex['text']!),
        icon: hexToColor(hex['icon']!),
        isTenantBranded: branded,
      );

  /// Readable foreground (near-white or near-black) for text placed on [background].
  static Color onColor(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? const Color(0xFFFCF3E2)
          : const Color(0xFF111827);
}
