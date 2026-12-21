import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/theme/color_math.dart';
import 'package:forma_member/theme/forma_roles.dart';

Color _hex(String h) => Color(int.parse('FF${h.substring(1)}', radix: 16));
String _toHex(Color c) =>
    '#${[c.r, c.g, c.b].map((v) => (v * 255).round().toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

/// Text pairs need 4.5:1, UI pairs 3:1 — the same list derive.mjs checks.
const _pairs = [
  ('on-primary', 'primary', 4.5),
  ('ink', 'bg', 4.5),
  ('ink', 'surface', 4.5),
  ('on-ink', 'ink', 4.5),
  ('muted', 'bg', 4.5),
  ('muted', 'surface', 4.5),
  ('primary-ink', 'surface', 4.5),
  ('primary-ink', 'bg', 4.5),
  ('on-primary-container', 'primary-container', 4.5),
  ('on-bar', 'bar', 4.5),
  ('bar-sel', 'bar', 4.5),
  ('on-bar-sel', 'bar-sel', 4.5),
  ('border-strong', 'surface', 3.0),
  ('subtle', 'surface', 3.0),
  ('on-success', 'success', 4.5),
  ('success', 'surface', 4.5),
  ('on-success-container', 'success-container', 4.5),
  ('on-warning', 'warning', 4.5),
  ('warning', 'surface', 4.5),
  ('on-warning-container', 'warning-container', 4.5),
  ('on-error', 'error', 4.5),
  ('error', 'surface', 4.5),
  ('on-error-container', 'error-container', 4.5),
  ('on-info', 'info', 4.5),
  ('info', 'surface', 4.5),
  ('on-info-container', 'info-container', 4.5),
];

void main() {
  group('FormaRoles.derive matches design-system/derive.mjs', () {
    final fixture = jsonDecode(File('test/fixtures/scoreboard_roles.json').readAsStringSync()) as Map<String, dynamic>;
    for (final entry in fixture.entries) {
      test(entry.key, () {
        final f = entry.value as Map<String, dynamic>;
        final roles = FormaRoles.derive(
          seed: _hex(f['seed'] as String),
          background: _hex(f['bg'] as String),
          brightness: f['mode'] == 'dark' ? Brightness.dark : Brightness.light,
        ).toMap();
        final expected = (f['roles'] as Map<String, dynamic>).cast<String, String>();
        for (final e in expected.entries) {
          expect(_toHex(roles[e.key]!), e.value, reason: '${entry.key} ${e.key}');
        }
      });
    }
  });

  test('any gym seed + background yields readable pairs (random sweep)', () {
    final rnd = Random(42);
    Color any() => Color.fromARGB(255, rnd.nextInt(256), rnd.nextInt(256), rnd.nextInt(256));
    final failures = <String>[];
    for (var i = 0; i < 300; i++) {
      final seed = any(), bg = i.isEven ? any() : const Color(0xFFFFFFFF);
      for (final b in Brightness.values) {
        final r = FormaRoles.derive(seed: seed, background: bg, brightness: b).toMap();
        for (final (fg, on, min) in _pairs) {
          final ratio = ColorMath.contrast(r[fg]!, r[on]!);
          if (ratio < min - 0.05) {
            failures.add('${_toHex(seed)}/${_toHex(bg)} $b $fg on $on ${ratio.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(failures, isEmpty, reason: failures.take(10).join('\n'));
  });

  test('brand gradient keeps on-primary text readable at both ends', () {
    final rnd = Random(7);
    final failures = <String>[];
    for (var i = 0; i < 300; i++) {
      final seed = Color.fromARGB(255, rnd.nextInt(256), rnd.nextInt(256), rnd.nextInt(256));
      for (final b in Brightness.values) {
        final r = FormaRoles.derive(seed: seed, background: const Color(0xFFFFFFFF), brightness: b);
        // Both ends, bare and under BrandBlock's stripe.
        for (final c in r.brandGradient.colors.expand((c) => [c, Color.alphaBlend(r.brandStripe, c)])) {
          final ratio = ColorMath.contrast(r.onPrimary, c);
          if (ratio < 4.45) failures.add('${_toHex(seed)} $b ${ratio.toStringAsFixed(2)}');
        }
      }
    }
    expect(failures, isEmpty, reason: failures.take(10).join('\n'));
  });
}
