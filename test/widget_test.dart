import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/models/gym_branding.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/color_math.dart';
import 'package:forma_member/theme/forma_roles.dart';
import 'package:forma_member/theme/tenant_theme.dart';

void main() {
  group('FormaPalette.fromTenant (port of brandingTheme.js)', () {
    test('no saved palette keeps the Forma look', () {
      expect(FormaPalette.fromTenant(null).isTenantBranded, isFalse);
      expect(FormaPalette.fromTenant({}).primary, const Color(0xFF142843));
    });

    test('the old Leap starter colors keep the Forma look', () {
      final p = FormaPalette.fromTenant({'primary': '#44298c', 'navbar': '#1e1535'});
      expect(p.isTenantBranded, isFalse);
      expect(p.navbar, const Color(0xFF142843));
    });

    test('a gym palette is merged over the Forma defaults', () {
      final p = FormaPalette.fromTenant({'primary': '#a00', 'navbar': 'B91C1C', 'text': 'not-a-color'});
      expect(p.isTenantBranded, isTrue);
      expect(p.primary, const Color(0xFFAA0000));
      expect(p.navbar, const Color(0xFFB91C1C));
      expect(p.text, const Color(0xFF142843)); // invalid value falls back
      expect(p.background, const Color(0xFFFCF3E2));
    });
  });

  test('gym JSON from the login response resolves the logo against the API origin', () {
    final gym = GymBranding.fromJson({
      'name': 'Iron Club',
      'slug': 'iron',
      'logoUrl': '/uploads/logo-1.png',
      'palette': {'primary': '#0F766E'},
      'timezone': 'Africa/Cairo',
    });
    expect(gym.logoUrl, endsWith('/uploads/logo-1.png'));
    expect(gym.logoUrl, isNot(contains('/api/')));
    expect(gym.resolvedPalette.primary, const Color(0xFF0F766E));
  });

  test('theme uses the gym seed and keeps the nav bar dark whatever the saved navbar is', () {
    final theme = TenantTheme.build(FormaPalette.fromTenant({'navbar': '#FFFFFF', 'primary': '#0F766E'}));
    expect(theme.colorScheme.primary, const Color(0xFF0F766E));
    final roles = theme.extension<FormaRoles>()!;
    expect(ThemeData.estimateBrightnessForColor(roles.bar), Brightness.dark);
    expect(theme.navigationBarTheme.backgroundColor, roles.bar);
    expect(ColorMath.contrast(roles.onPrimary, roles.primary), greaterThanOrEqualTo(4.5));
  });

  test('dark theme is derived from the same seed', () {
    final theme = TenantTheme.build(FormaPalette.forma, brightness: Brightness.dark);
    expect(theme.brightness, Brightness.dark);
    final roles = theme.extension<FormaRoles>()!;
    expect(ColorMath.contrast(roles.ink, roles.bg), greaterThanOrEqualTo(4.5));
  });
}
