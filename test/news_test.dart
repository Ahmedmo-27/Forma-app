import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/core/push_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/news_screen.dart';

import 'support/demo_session.dart';

/// F3: News in the Account tab, unread counts, read and unread rows, mark all with rollback.
void main() {
  Future<T> at<T>(Future<T> Function() body) => withClock(Clock.fixed(DateTime(2026, 12, 8, 10)), body);

  testWidgets('the Account icon and the News row show the unread count, 9+ above nine', (t) async {
    final session = NewsDemoSession(unread: 3);
    await t.pumpWidget(demoApp(session, const HomeShell()));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('3')), findsOneWidget);
    session.newsUnread.value = 12;
    await t.pump();
    expect(find.text('9+'), findsOneWidget);
    await t.tap(find.text('Account'));
    await t.pumpAndSettle();
    expect(find.text('News'), findsWidgets);
    expect(find.text('9+'), findsNWidgets(2));
    session.newsUnread.value = 0;
    await t.pump();
    expect(find.text('9+'), findsNothing);
  });

  testWidgets('rows are grouped by day; unread is said first and opening marks nothing read', (t) async {
    await at(() async {
      final session = NewsDemoSession();
      await t.pumpWidget(demoApp(session, const NewsScreen()));
      await t.pumpAndSettle();
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('YESTERDAY'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Unread\. Payment received')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Class moved')), findsOneWidget);
      expect(session.reads, isEmpty);
      expect(session.newsUnread.value, 2);
    });
  });

  testWidgets('Unread shows only unread rows', (t) async {
    await at(() async {
      final session = NewsDemoSession();
      await t.pumpWidget(demoApp(session, const NewsScreen()));
      await t.pumpAndSettle();
      await t.tap(find.text('Unread'));
      await t.pumpAndSettle();
      expect(session.listed, [false, true]);
      expect(find.text('Class moved'), findsNothing);
      expect(find.text('Payment received'), findsOneWidget);
    });
  });

  testWidgets('mark all reads every row up to the newest, and only while something is unread', (t) async {
    await at(() async {
      final session = NewsDemoSession();
      await t.pumpWidget(demoApp(session, const NewsScreen()));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Mark all as read'));
      await t.pumpAndSettle();
      expect(session.readAlls, ['n3']);
      expect(session.newsUnread.value, 0);
      expect(find.bySemanticsLabel(RegExp(r'^Unread\. ')), findsNothing);
      expect(find.byTooltip('Mark all as read'), findsNothing);
    });
  });

  testWidgets('mark all goes back with a message when the server refuses', (t) async {
    await at(() async {
      final session = NewsDemoSession(failReadAll: true);
      await t.pumpWidget(demoApp(session, const NewsScreen()));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Mark all as read'));
      await t.pumpAndSettle();
      expect(session.newsUnread.value, 2);
      expect(find.bySemanticsLabel(RegExp(r'^Unread\. ')), findsNWidgets(2));
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  testWidgets('a row with a place opens it like a push; a text-only row opens in a sheet', (t) async {
    await at(() async {
      final session = NewsDemoSession();
      final opened = <String?>[];
      session.push.opened.addListener(() => opened.add(session.push.opened.value));
      await t.pumpWidget(demoApp(session, const NewsScreen()));
      await t.pumpAndSettle();
      await t.tap(find.text('Payment received'));
      await t.pump();
      expect(session.reads, ['n3']);
      expect(session.newsUnread.value, 1);
      expect(opened.last, 'orders');

      await t.tap(find.text('Gym closed Friday'));
      await t.pumpAndSettle();
      expect(session.reads, ['n3', 'n2']);
      expect(find.byType(BottomSheet), findsOneWidget);
      // A read row tapped again is not marked twice.
      Navigator.of(t.element(find.byType(BottomSheet))).pop();
      await t.pumpAndSettle();
      await t.tap(find.text('Gym closed Friday'));
      await t.pumpAndSettle();
      expect(session.reads, ['n3', 'n2']);
    });
  });

  testWidgets('Arabic shows the Arabic text when the gym wrote it, English otherwise', (t) async {
    await at(() async {
      await t.pumpWidget(demoApp(NewsDemoSession(), const NewsScreen(), lang: 'ar'));
      await t.pumpAndSettle();
      expect(find.text('تم استلام الدفع'), findsOneWidget);
      expect(find.text('Gym closed Friday'), findsOneWidget);
    });
  });

  testWidgets('empty states: no news yet, and all caught up', (t) async {
    final session = NewsDemoSession()..items.clear();
    await t.pumpWidget(demoApp(session, const NewsScreen()));
    await t.pumpAndSettle();
    expect(find.textContaining('No news yet'), findsOneWidget);
    await t.tap(find.text('Unread'));
    await t.pumpAndSettle();
    expect(find.textContaining('All caught up'), findsOneWidget);
  });

  test('a News item opens its place only where this gym has it', () {
    final session = DemoSession(guest: true);
    expect(canOpenSection(session.appConfig, 'orders'), isTrue);
    expect(canOpenSection(session.appConfig, 'requests'), isFalse); // Members only.
    expect(canOpenSection(session.appConfig, 'coach'), isFalse);
    expect(canOpenSection(session.appConfig, 'home'), isTrue);
  });

  testWidgets('My activity → Orders shows how many orders wait for the member', (t) async {
    final session = DemoSession();
    await t.pumpWidget(demoApp(session, const HomeShell()));
    await t.pumpAndSettle();
    await t.tap(find.text('My activity'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(TabBar), matching: find.byType(Badge)), findsNothing);
    session.ordersWaiting.value = 2;
    await t.pump();
    expect(find.descendant(of: find.byType(TabBar), matching: find.text('2')), findsOneWidget);
  });

  test('a push tapped before the session is back is marked read once it is', () async {
    final sent = <String>[];
    final api = ApiClient(
      baseUrl: 'https://api.test',
      httpClient: MockClient((r) async {
        sent.add(r.url.path);
        return http.Response('{"unread":0}', 200);
      }),
    );
    var changed = 0;
    final push = PushService(api)..onNewsChanged = () => changed++;
    push.openData({'newsId': 'n1', 'section': 'orders'});
    expect(push.opened.value, 'orders');
    await Future<void>.delayed(Duration.zero);
    expect(sent, isEmpty); // No token yet on a cold launch.
    api.token = 't';
    push.sendPendingRead();
    await Future<void>.delayed(Duration.zero);
    expect(sent, ['/member-portal/news/n1/read']);
    expect(changed, 1);
    push.sendPendingRead();
    await Future<void>.delayed(Duration.zero);
    expect(sent, hasLength(1));
  });
}
