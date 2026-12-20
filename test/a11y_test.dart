import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/screens/card_pay_screen.dart';
import 'package:forma_member/screens/change_password_screen.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/instapay_pay_screen.dart';
import 'package:forma_member/screens/login_screen.dart';
import 'package:forma_member/screens/news_screen.dart';
import 'package:forma_member/screens/package_detail_screen.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/theme/app_tokens.dart';
import 'package:forma_member/ui/ui.dart';

import 'support/demo_session.dart';

/// Phase D accessibility checks on every main screen, in English and Arabic:
/// 200% text on a small phone without overflow, 48dp tap targets, labelled buttons.
void main() {
  final screens = <String, (SessionController Function(), Widget Function())>{
    'sign-in': (() => SessionController()..status = SessionStatus.signedOut, () => const LoginScreen()),
    'member shell': (DemoSession.new, () => const HomeShell()),
    'guest shell': (() => DemoSession(guest: true), () => const HomeShell()),
    'package detail': (DemoSession.new, () => PackageDetailScreen(pkg: demoPackage)),
    'instapay': (DemoSession.new, () => InstapayPayScreen(order: demoOrder())),
    'card pay': (DemoSession.new, () => CardPayScreen(order: demoOrder(mode: 'online'))),
    'change password': (DemoSession.new, () => const ChangePasswordScreen()),
    'news': (NewsDemoSession.new, () => const NewsScreen()),
  };

  void smallPhone(WidgetTester t) {
    t.view.physicalSize = const Size(360 * 3, 740 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
  }

  /// The shell's tabs, one after the other (each tab is checked where it is shown).
  Future<void> eachTab(WidgetTester t, Future<void> Function() check) async {
    final nav = find.byType(NavigationDestination);
    final count = nav.evaluate().isEmpty ? 1 : nav.evaluate().length;
    for (var i = 0; i < count; i++) {
      if (i > 0) {
        await t.tap(nav.at(i));
        await t.pumpAndSettle();
      }
      await check();
    }
  }

  for (final MapEntry(key: name, value: (session, screen)) in screens.entries) {
    for (final lang in ['en', 'ar']) {
      testWidgets('$name fits at 200% text ($lang)', (t) async {
        smallPhone(t);
        await t.pumpWidget(demoApp(session(), screen(), lang: lang, textScale: 2));
        await t.pumpAndSettle();
        // Overflow ("RenderFlex overflowed") fails the test through FlutterError.
        await eachTab(t, () async {
          final e = t.takeException();
          expect(e, isNull, reason: e is FlutterError ? e.diagnostics.map((d) => d.toStringDeep()).join('\n') : '$e');
        });
      });
    }

    testWidgets('$name: tap targets and labels', (t) async {
      smallPhone(t);
      final handle = t.ensureSemantics();
      await t.pumpWidget(demoApp(session(), screen()));
      await t.pumpAndSettle();
      await eachTab(t, () async {
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      });
      handle.dispose();
    });
  }

  test('sign-in / sign-out icons are the Material glyphs, mirrored in Arabic', () {
    expect(AppIcons.signOut.codePoint, Icons.logout.codePoint);
    expect(AppIcons.checkIn.codePoint, Icons.login.codePoint);
    expect(AppIcons.signOut.matchTextDirection && AppIcons.checkIn.matchTextDirection, isTrue);
  });

  for (final reduce in [false, true]) {
    testWidgets('motion is ${reduce ? 'off' : 'on'} when reduce motion is ${reduce ? 'on' : 'off'}', (t) async {
      late Duration d;
      await t.pumpWidget(MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Builder(builder: (c) {
          d = AppMotion.of(c, AppMotion.base);
          return const SizedBox();
        }),
      ));
      expect(d, reduce ? Duration.zero : AppMotion.base);
    });
  }
}
