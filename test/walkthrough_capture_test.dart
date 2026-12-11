@Tags(['walkthrough'])
library;

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/instapay_pay_screen.dart';
import 'package:forma_member/screens/login_screen.dart';
import 'package:forma_member/screens/package_detail_screen.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/theme/forma_palette.dart';

import 'support/demo_session.dart';

/// App-walkthrough screenshots in the default Forma palette, light and dark,
/// at iPhone resolution (1170×2532). Off by default; write them with:
///   $env:WALKTHROUGH=1; flutter test test/walkthrough_capture_test.dart --update-goldens
/// Output: `walkthrough/<nn>_<screen>_<light|dark>.png`
void main() {
  final on = Platform.environment['WALKTHROUGH'] == '1';

  // (file name, session, screen, shell tab to open, sub-tab label to tap)
  final screens = <(String, SessionController Function(), Widget Function(), int?, String?)>[
    ('01_sign_in', () => SessionController()..status = SessionStatus.signedOut, () => const LoginScreen(), null, null),
    ('02_home', DemoSession.new, () => const HomeShell(), 0, null),
    ('03_shop', DemoSession.new, () => const HomeShell(), 1, null),
    ('04_package_detail', DemoSession.new, () => PackageDetailScreen(pkg: demoPackage), null, null),
    ('05_instapay', DemoSession.new, () => InstapayPayScreen(order: demoOrder()), null, null),
    ('06_schedule', DemoSession.new, () => const HomeShell(), 2, null),
    ('07_activity_orders', DemoSession.new, () => const HomeShell(), 3, 'Orders'),
    ('08_account', DemoSession.new, () => const HomeShell(), 4, null),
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

  for (final (name, session, build, tab, sub) in screens) {
    for (final brightness in Brightness.values) {
      final id = '${name}_${brightness.name}';
      testWidgets(id, (t) async {
        t.view.physicalSize = const Size(1170, 2532);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await withClock(Clock.fixed(DateTime(2026, 12, 8, 10)), () async {
          await t.pumpWidget(demoApp(session(), build(), palette: FormaPalette.forma, brightness: brightness));
          await t.pumpAndSettle();
          // Decode asset images (the sign-in logo) before the capture.
          await t.runAsync(() async {
            for (final e in find.byType(Image).evaluate()) {
              await precacheImage((e.widget as Image).image, e);
            }
          });
          await t.pumpAndSettle();
          if (tab != null && tab > 0) {
            await t.tap(find.byType(NavigationDestination).at(tab));
            await t.pumpAndSettle();
          }
          if (sub != null) {
            await t.tap(find.text(sub).first);
            await t.pumpAndSettle();
          }
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../walkthrough/$id.png'));
        });
      }, skip: !on);
    }
  }
}
