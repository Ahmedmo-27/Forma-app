import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/forma_roles.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';

/// Every lib/ui widget renders in English (LTR) and Arabic (RTL), light and dark.
Widget _app(Widget child, {String lang = 'en', Brightness brightness = Brightness.light}) => MaterialApp(
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: TenantTheme.build(FormaPalette.forma, brightness: brightness),
      home: Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [child])),
    );

void main() {
  const cases = [('en', TextDirection.ltr, Brightness.light), ('ar', TextDirection.rtl, Brightness.dark)];

  for (final (lang, dir, brightness) in cases) {
    group('$lang ${dir.name} ${brightness.name}', () {
      Future<void> pump(WidgetTester t, Widget w) async {
        await t.pumpWidget(_app(w, lang: lang, brightness: brightness));
        await t.pump();
        expect(Directionality.of(t.element(find.byType(ListView))), dir);
      }

      testWidgets('Stat keeps "12/20" left to right', (t) async {
        await pump(t, const Stat(value: '12', total: '20', label: 'Sessions left'));
        expect(find.text('SESSIONS LEFT'), findsOneWidget);
        final number = find.ancestor(of: find.textContaining('12'), matching: find.byType(Directionality)).first;
        expect(t.widget<Directionality>(number).textDirection, TextDirection.ltr);
      });

      testWidgets('SegmentedBar draws one segment per session, a bar above 30', (t) async {
        await pump(t, const SegmentedBar(total: 20, filled: 8));
        expect(find.descendant(of: find.byType(SegmentedBar), matching: find.byType(Expanded)), findsNWidgets(20));
        final seg = find.descendant(of: find.byType(SegmentedBar), matching: find.byType(DecoratedBox)).first;
        expect(t.getSize(seg).height, 10); // segments must not collapse to zero height
        await pump(t, const SegmentedBar(total: 40, filled: 8));
        expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 8 / 40);
      });

      testWidgets('AppAlert shows its message and runs its action', (t) async {
        var tapped = 0;
        await pump(t, AppAlert(tone: Tone.error, message: 'Could not load', actionLabel: 'Retry', onAction: () => tapped++));
        expect(find.text('Could not load'), findsOneWidget);
        await t.tap(find.text('Retry'));
        expect(tapped, 1);
      });

      testWidgets('status chips use the container roles', (t) async {
        await pump(t, const SubscriptionStatusChip(status: SubscriptionStatus.active));
        final roles = FormaRoles.of(t.element(find.byType(StatusChip)));
        final box = t.widget<Container>(find.descendant(of: find.byType(StatusChip), matching: find.byType(Container)));
        expect((box.decoration! as BoxDecoration).color, roles.successContainer);
      });

      for (final alert in [true, false]) {
        testWidgets('${alert ? 'AppAlert' : 'EmptyState'} shows a spinner until the retry ends', (t) async {
          final reload = Completer<void>();
          var calls = 0;
          Future<void> retry() {
            calls++;
            return reload.future;
          }

          await pump(
            t,
            alert
                ? AppAlert(tone: Tone.error, message: 'Could not load', actionLabel: 'Retry', onAction: retry)
                : EmptyState(message: 'Could not load', actionLabel: 'Retry', onAction: retry),
          );
          final button = find.byWidgetPredicate((w) => w is ButtonStyleButton);
          await t.tap(button);
          await t.pump(const Duration(seconds: 1));
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          await t.tap(button);
          expect(calls, 1);

          reload.complete();
          await t.pump();
          await t.pump();
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(find.text('Retry'), findsOneWidget);
        });
      }

      testWidgets('EmptyState shows message and one action', (t) async {
        var tapped = 0;
        await pump(t, EmptyState(message: 'No classes', actionLabel: 'Refresh', onAction: () => tapped++));
        expect(find.text('No classes'), findsOneWidget);
        await t.tap(find.text('Refresh'));
        expect(tapped, 1);
      });

      testWidgets('Skeleton stays still when the phone asks for less motion', (t) async {
        await t.pumpWidget(MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _app(const Skeleton.block(), lang: lang, brightness: brightness),
        ));
        await t.pumpAndSettle(); // would time out if the sheen kept running
        expect(find.byType(Skeleton), findsOneWidget);
      });

      testWidgets('OrderCode copies the number', (t) async {
        String? clip;
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String;
          return null;
        });
        addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
        var copied = 0;
        await pump(t, OrderCode(orderNo: 'AO-1042', onCopied: () => copied++));
        await t.tap(find.byIcon(Icons.content_copy));
        await t.pump();
        expect(clip, 'AO-1042');
        expect(copied, 1);
      });

      testWidgets('OrderStepper marks done, active and failed steps', (t) async {
        await pump(t, const OrderStepper(steps: ['Placed', 'Pay', 'Checked', 'Active'], current: 2, errorAt: 2));
        expect(find.byIcon(Icons.check), findsNWidgets(2));
        expect(find.byIcon(Icons.close), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
      });

      testWidgets('ListRow shows a chevron only when tappable', (t) async {
        var tapped = 0;
        await pump(
          t,
          ListGroup(header: 'Account', children: [
            ListRow(title: 'Appearance', icon: Icons.dark_mode_outlined, onTap: () => tapped++),
            const ListRow(title: 'Version', trailing: Text('1.0')),
          ]),
        );
        expect(find.text('ACCOUNT'), findsOneWidget);
        expect(find.byIcon(Icons.chevron_right), findsOneWidget);
        await t.tap(find.text('Appearance'));
        expect(tapped, 1);
      });

      testWidgets('GymLogo falls back to initials', (t) async {
        await pump(t, const GymLogo(name: 'Iron gym'));
        expect(find.text('IG'), findsOneWidget);
      });

      testWidgets('PayOptionSheet returns the chosen mode', (t) async {
        String? chosen = 'none';
        await pump(
          t,
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => chosen = await showPayOptionSheet(context, modes: ['online', 'at_gym']),
              child: const Text('open'),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        expect(find.byType(PayOption), findsNWidgets(2));
        await t.tap(find.byType(PayOption).last);
        await t.pumpAndSettle();
        expect(chosen, 'at_gym');
      });
    });
  }

  testWidgets('PayOptionSheet skips the sheet when there is one way to pay', (t) async {
    late BuildContext ctx;
    await t.pumpWidget(_app(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    })));
    expect(await showPayOptionSheet(ctx, modes: ['instapay']), 'instapay');
    expect(await showPayOptionSheet(ctx, modes: []), isNull);
  });
}
