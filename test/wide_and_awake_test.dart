import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/screen_awake.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/screens/news_screen.dart';

import 'support/demo_session.dart';

/// F5: page content stays a readable column on tablets; the full-screen QR keeps the screen on.
void main() {
  void tablet(WidgetTester t) {
    t.view.physicalSize = const Size(1024 * 2, 768 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
  }

  testWidgets('at 1024×768 the tabs are a centred 640 column, the bars stay full width', (t) async {
    tablet(t);
    await t.pumpWidget(demoApp(DemoSession(), const HomeShell()));
    await t.pumpAndSettle();
    final page = t.getRect(find.byType(HomeTab));
    expect(page.width, 640);
    expect(page.center.dx, 512);
    expect(t.getSize(find.byType(NavigationBar)).width, 1024);
    expect(t.takeException(), isNull);
  });

  testWidgets('pushed screens are capped too', (t) async {
    tablet(t);
    await t.pumpWidget(demoApp(NewsDemoSession(), const NewsScreen()));
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(RefreshIndicator)).width, 640);
  });

  testWidgets('a phone keeps the full width', (t) async {
    t.view.physicalSize = const Size(360 * 3, 740 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(demoApp(DemoSession(), const HomeShell()));
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(HomeTab)).width, 360);
  });

  testWidgets('the full-screen QR keeps the screen on until it closes', (t) async {
    await t.pumpWidget(demoApp(DemoSession(), const Scaffold(body: HomeTab())));
    await t.pumpAndSettle();
    expect(ScreenAwake.holding, isFalse);
    await t.tap(find.byType(QrImageView));
    await t.pumpAndSettle();
    expect(ScreenAwake.holding, isTrue);
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(ScreenAwake.holding, isFalse);
    expect(t.takeException(), isNull);
  });
}
