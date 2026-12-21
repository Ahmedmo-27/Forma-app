import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/help/tour_controller.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/screens/attendance_tab.dart';
import 'package:forma_member/screens/coaching/coaching_screen.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/widgets/progress_card.dart';

import 'support/demo_session.dart';

class _Session extends DemoSession {
  _Session({required bool progress, this.total}) {
    appConfig = AppConfig(modules: appConfig.modules, progress: progress);
  }
  int attendanceCalls = 0;

  /// Lifetime visits; more than the loaded rows.
  final int? total;

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async {
    attendanceCalls++;
    if (total == null) return super.attendance(page: page, limit: limit);
    return AttendancePage.fromJson({
      'items': [
        {'id': 'a', 'at': DateTime.now().toIso8601String(), 'kind': 'gym'},
      ],
      'page': page,
      'limit': limit,
      'total': total,
    });
  }
}

void main() {
  test('progress is on unless the server says off', () {
    expect(AppConfig.fromJson({}).progress, isTrue);
    expect(AppConfig.fromJson({'progress': false}).progress, isFalse);
    expect(AppConfig.fromJson(AppConfig.fromJson({'progress': false}).toJson()).progress, isFalse);
  });

  /// Tall enough that a whole page is built without scrolling.
  void tall(WidgetTester t, {double width = 390}) {
    t.view.physicalSize = Size(width, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  for (final (name, page) in [('Home', const HomeTab()), ('Check-ins', const AttendanceTab())]) {
    testWidgets('progress and badges fit 200% text on $name', (t) async {
      tall(t, width: 320);
      await t.pumpWidget(demoApp(_Session(progress: true), Scaffold(body: page), textScale: 2));
      await t.pumpAndSettle();
      expect(find.byType(ProgressCard), name == 'Home' ? findsOneWidget : findsNothing);
      expect(find.byType(BadgesCard), name == 'Home' ? findsNothing : findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('badges count every visit, not only the loaded ones; hidden when progress is off', (t) async {
    tall(t);
    await t.pumpWidget(demoApp(_Session(progress: true, total: 240), const Scaffold(body: AttendanceTab())));
    await t.pumpAndSettle();
    expect(find.text('60 more visits to your 300-visit badge'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(demoApp(_Session(progress: false), const Scaffold(body: AttendanceTab())));
    await t.pumpAndSettle();
    expect(find.byType(BadgesCard), findsNothing);
  });

  testWidgets('the first month is built below the badges on a small phone, so its tour can reach it', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(demoApp(_Session(progress: true), const Scaffold(body: AttendanceTab()), textScale: 1.3));
    await t.pumpAndSettle();
    expect(find.byKey(TourKeys.of('checkinsFirst'), skipOffstage: false), findsOneWidget);
  });

  for (final grouped in [true, false]) {
    testWidgets('tapping progress on Home opens Check-ins (${grouped ? 'inside My activity' : 'its own tab'})', (t) async {
      tall(t);
      final session = _Session(progress: true);
      if (!grouped) session.appConfig = const AppConfig();
      await t.pumpWidget(demoApp(session, const HomeShell()));
      await t.pumpAndSettle();
      expect(find.byType(AttendanceTab).hitTestable(), findsNothing);
      await t.tap(find.byType(ProgressCard));
      await t.pumpAndSettle();
      expect(find.byType(BadgesCard).hitTestable(), findsOneWidget);
    });
  }

  for (final coaching in [true, false]) {
    testWidgets('the PT balance shows once, ${coaching ? 'in the coaching card' : 'on its own row'}', (t) async {
      tall(t);
      final session = DemoSession(pt: true)..appConfig = AppConfig(modules: AppModules(coaching: coaching));
      await t.pumpWidget(demoApp(session, const Scaffold(body: HomeTab())));
      await t.pumpAndSettle();
      final card = find.byType(CoachingEntryCard);
      expect(card, coaching ? findsOneWidget : findsNothing);
      expect(find.textContaining('8 of 10 sessions left'), findsOneWidget);
      if (coaching) {
        expect(find.descendant(of: card, matching: find.textContaining('8 of 10 sessions left')), findsOneWidget);
      }
    });
  }

  for (final on in [true, false]) {
    testWidgets('Home ${on ? 'shows' : 'hides'} Your progress when the gym has it ${on ? 'on' : 'off'}', (t) async {
      // Tall enough that all of Home is built without scrolling.
      t.view.physicalSize = const Size(390, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final session = _Session(progress: on);
      await t.pumpWidget(demoApp(session, const Scaffold(body: HomeTab())));
      await t.pumpAndSettle();

      expect(find.byType(ProgressCard, skipOffstage: false), on ? findsOneWidget : findsNothing);
      expect(find.text('YOUR PROGRESS', skipOffstage: false), on ? findsOneWidget : findsNothing);
      expect(session.attendanceCalls, on ? greaterThan(0) : 0);
    });
  }
}
