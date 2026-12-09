@Tags(['golden'])
library;

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/package_detail_screen.dart';
import 'package:forma_member/theme/forma_palette.dart';

import 'support/demo_session.dart';

/// Reference images (design-system/UI_PLAN.md, Phase D): Home, Shop, Package
/// detail and Schedule × 3 gyms × light/dark × English/Arabic, with the bundled
/// fonts and a fixed clock.
///
/// Font rendering differs by OS, so the images are only compared on Windows,
/// where they were made. Update them with:
///   flutter test test/goldens_test.dart --update-goldens
void main() {
  final gyms = {
    'forma': FormaPalette.forma,
    'ember': FormaPalette.fromTenant({'primary': '#E4572E', 'background': '#FBF6F1'}),
    'volt': FormaPalette.fromTenant({'primary': '#2E7D32', 'background': '#F4F7F2'}),
  };
  // (name, shell tab to open, or the screen itself)
  final screens = <(String, int?, Widget Function()?)>[
    ('home', 0, null),
    ('shop', 1, null),
    ('schedule', 2, null),
    ('package_detail', null, () => PackageDetailScreen(pkg: demoPackage)),
  ];

  setUpAll(() async {
    Future<void> font(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
      }
      await loader.load();
    }

    await font('Cairo', [for (final w in ['Regular', 'SemiBold', 'Bold', 'Black']) 'assets/fonts/Cairo-$w.ttf']);
    await font('BarlowCondensed', ['assets/fonts/BarlowCondensed-Bold.ttf', 'assets/fonts/BarlowCondensed-ExtraBold.ttf']);
    final root = Platform.environment['FLUTTER_ROOT'] ?? File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
    await font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  });

  for (final (name, tab, build) in screens) {
    for (final MapEntry(key: gym, value: palette) in gyms.entries) {
      for (final brightness in Brightness.values) {
        for (final lang in ['en', 'ar']) {
          final id = '${name}_${gym}_${brightness.name}_$lang';
          testWidgets(id, (t) async {
            t.view.physicalSize = const Size(390, 844);
            t.view.devicePixelRatio = 1;
            addTearDown(t.view.reset);
            await withClock(Clock.fixed(DateTime(2026, 12, 8, 10)), () async {
              final home = build?.call() ?? const HomeShell();
              await t.pumpWidget(demoApp(DemoSession(), home, lang: lang, palette: palette, brightness: brightness));
              await t.pumpAndSettle();
              if (tab != null && tab > 0) {
                await t.tap(find.byType(NavigationDestination).at(tab));
                await t.pumpAndSettle();
              }
              await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$id.png'));
            });
          }, skip: !Platform.isWindows);
        }
      }
    }
  }
}
