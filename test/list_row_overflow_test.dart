import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/ui/ui.dart';

import 'support/demo_session.dart';

/// A 360×640 phone at 130% text: every tab of the member shell, scrolled to the
/// end, must lay out with no overflow (long ListRow trailing values used to spill).
void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('member shell fits a 360x640 phone at 130% text ($lang)', (t) async {
      t.view.physicalSize = const Size(1080, 1920);
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

      await t.pumpWidget(demoApp(DemoSession(), const HomeShell(), lang: lang, textScale: 1.3));
      await t.pumpAndSettle();

      final nav = find.byType(NavigationDestination);
      for (var i = 0; i < nav.evaluate().length; i++) {
        if (i > 0) {
          await t.tap(nav.at(i));
          await t.pumpAndSettle();
        }
        // Scroll the tab to its end so lazily built rows are laid out too.
        final scrollable = find.byType(Scrollable).hitTestable();
        for (var step = 0; step < 15 && scrollable.evaluate().isNotEmpty; step++) {
          await t.drag(scrollable.first, const Offset(0, -400), warnIfMissed: false);
          await t.pumpAndSettle();
        }
        final e = t.takeException();
        expect(e, isNull, reason: 'tab $i: ${e is FlutterError ? e.diagnostics.map((d) => d.toStringDeep()).join('\n') : e}');
      }
    });
  }

  testWidgets('ListRow keeps a long trailing inside the row; short ones keep their size', (t) async {
    t.view.physicalSize = const Size(1080, 1920);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(demoApp(
      DemoSession(),
      const Scaffold(
        body: ListGroup(children: [
          // Same shape as the Account tab's value(): a min Row with a rigid Text and a chevron.
          ListRow(
            title: 'Language',
            icon: Icons.language,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('Twelve months open gym'), Icon(Icons.chevron_right)]),
          ),
          ListRow(title: 'A fairly long row title that wraps onto more lines', trailing: Text('3 days')),
        ]),
      ),
      textScale: 1.3,
    ));
    expect(t.takeException(), isNull);
    // Measured before the fix (Ahem test font): a short value and its title keep these sizes.
    void sized(String text, double w, double h) {
      final s = t.getSize(find.text(text));
      expect([s.width, s.height], [closeTo(w, 0.01), closeTo(h, 0.01)], reason: text);
    }

    sized('3 days', 109.2, 28);
    sized('A fairly long row title that wraps onto more lines', 210.8, 130);
  });
}
