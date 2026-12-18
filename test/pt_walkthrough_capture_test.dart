@Tags(['walkthrough'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/coaching_api.dart';
import 'package:forma_member/models/coaching.dart';
import 'package:forma_member/screens/coaching/coaching_screen.dart';
import 'package:forma_member/screens/coaching/monthly_report_screen.dart';
import 'package:forma_member/screens/training/pt_preview_screen.dart';
import 'package:forma_member/screens/training/training_screen.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'coaching_test.dart' show FakeTransport;
import 'support/demo_session.dart';
import 'training_test.dart' show base, bench, overviewJson, ptJson, session, today, transport;

/// PT plan walkthrough screenshots (member app side), light palette, iPhone width. Off by default; write them with:
///   $env:WALKTHROUGH=1; flutter test test/pt_walkthrough_capture_test.dart --update-goldens
/// Output: `walkthrough/pt/<nn>_<step>.png`
void main() {
  final on = Platform.environment['WALKTHROUGH'] == '1';
  const coach = '/member-portal/coaching';

  String at(int days, int hour) {
    final d = DateTime.now().add(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour).toUtc().toIso8601String();
  }

  final salma = (ptJson['coaches'] as List).first as Map<String, dynamic>;

  /// Everything the member app asks for, with a member who has active PT with Salma.
  FakeTransport demo({bool renewal = false, bool requested = false, bool checkInSent = true}) => transport()
    ..routes[base] = {
      ...overviewJson(),
      'insights': [
        {'type': 'stall', 'offerPt': true, 'exercise': bench['name'], 'days': 30},
        {'type': 'streak', 'offerPt': false, 'weeks': 3},
      ],
      'workouts': [
        {
          'id': 'workout-1',
          'date': DateKey.add(today, -1),
          'title': 'Push day',
          'notes': '',
          'exercises': [bench],
          'feedback': {'text': 'Good depth. Lower the bar slower next time.', 'coachName': 'Salma', 'at': at(0, 9)},
        },
        {'id': 'workout-2', 'date': DateKey.add(today, -3), 'title': 'Legs', 'notes': '', 'exercises': [bench]},
      ],
    }
    ..routes['$coach/coach'] = {
      'coach': salma,
      'notes': [
        {'kind': 'self', 'date': DateKey.add(today, -1), 'title': 'Push day', 'feedback': {'text': 'Good depth. Lower the bar slower next time.', 'coachName': 'Salma'}},
        {'kind': 'plan', 'date': DateKey.add(today, -4), 'title': 'Strength A', 'feedback': {'text': 'Add 2.5 kg on squats next week.', 'coachName': 'Salma'}},
      ],
      if (renewal)
        'renewal': {
          'reason': 'few_sessions',
          'requested': requested,
          'sessionsLeft': 2,
          'endsOn': DateKey.add(today, 13),
          'progress': {'workouts': 14, 'ptSessions': 6, 'records': 3, 'weightChangeKg': -2.5},
        },
    }
    ..routes['$coach/pt-sessions'] = {
      'canBook': true,
      'sessionsLeft': 5,
      'cancelCutoffHours': 12,
      'slots': [
        {'id': 's1', 'startAt': at(2, 18), 'endAt': at(2, 19), 'available': true},
        {'id': 's2', 'startAt': at(2, 19), 'endAt': at(2, 20), 'available': true},
        {'id': 's3', 'startAt': at(3, 9), 'endAt': at(3, 10), 'available': false},
      ],
      'bookings': [
        {'id': 'b1', 'startAt': at(4, 18), 'status': 'booked', 'canCancel': true},
      ],
    }
    ..routes['$coach/check-in'] = {
      'activePt': true,
      'weekKey': '2026-W51',
      'current': !checkInSent ? null : {
        'id': 'w1', 'weekKey': '2026-W51', 'weightKg': 79.5, 'energy': 4, 'sleep': 3, 'stress': 2,
        'comment': 'Knee felt better this week.',
        'feedback': {'text': 'Great week. Keep the sleep routine.', 'coachName': 'Salma', 'at': at(0, 10)},
      },
      'recent': [],
    }
    ..routes['$coach/clips'] = {
      'activePt': true,
      'retentionDays': 7,
      'maxSeconds': 30,
      'clips': [
        {'id': 'c1', 'exercise': 'Squat', 'createdAt': at(-1, 10), 'deletesOn': at(6, 10), 'feedback': {'text': 'Push the knees out.', 'coachName': 'Salma'}},
      ],
    }
    ..routes['$coach/report'] = {
      'month': '2026-12',
      'months': ['2026-12', '2026-11'],
      'report': {
        'coach': 'Salma',
        'ptSessions': 6,
        'visits': 14,
        'workouts': 12,
        'records': [
          {'name': {'en': 'Bench press', 'ar': 'بنش برس'}},
          {'name': {'en': 'Squat', 'ar': 'سكوات'}},
        ],
        'planPct': 82,
        'mealsPct': 70,
        'body': {'start': {'weightKg': 82}, 'end': {'weightKg': 79.5}},
        'checkIns': {'count': 3},
        'notes': [
          {'date': DateKey.add(today, -1), 'text': 'Good depth. Lower the bar slower next time.', 'coachName': 'Salma'},
          {'date': DateKey.add(today, -4), 'text': 'Add 2.5 kg on squats next week.', 'coachName': 'Salma'},
        ],
      },
    }
    ..routes['$base/pt'] = {...ptJson, 'interest': {'hasPt': false, 'status': 'none', 'canAsk': true}};

  CoachingApi api(FakeTransport t) => CoachingApi(transport: t, store: CoachingStore('m1'), plansOn: true, trainingOn: true);

  // (file, height in logical px, screen, steps before the capture)
  final shots = <(String, double, Widget Function(FakeTransport), FakeTransport Function(), Future<void> Function(WidgetTester))>[
    ('01_my_training', 2300, (t) => TrainingScreen(api: api(t)), demo, (_) async {}),
    ('02_log_workout', 1100, (t) => TrainingScreen(api: api(t)), demo, (t) async {
      await t.tap(find.text('Log a workout'));
      await t.pumpAndSettle();
      await t.tap(find.text('Copy my last workout'));
      await t.pumpAndSettle();
    }),
    ('03_workout_with_coach_note', 900, (t) => TrainingScreen(api: api(t)), demo, (t) async {
      await t.tap(find.text('Push day'));
      await t.pumpAndSettle();
    }),
    ('04_pt_preview', 1250, (t) => PtPreviewScreen(api: api(t)), demo, (_) async {}),
    ('05_pt_interest_confirm', 1000, (t) => PtPreviewScreen(api: api(t)), demo, (t) async {
      await t.tap(find.text("I'm interested in PT"));
      await t.pumpAndSettle();
    }),
    ('06_pt_interest_sent', 1000, (t) => PtPreviewScreen(api: api(t)), demo, (t) async {
      await t.tap(find.text("I'm interested in PT"));
      await t.pumpAndSettle();
      await t.tap(find.text('Yes, contact me'));
      await t.pumpAndSettle();
    }),
    ('07_my_coach', 3600, (t) => CoachingScreen(api: api(t), initialTab: 2), demo, (_) async {}),
    ('08_book_pt_time', 1000, (t) => CoachingScreen(api: api(t), initialTab: 2), demo, (t) async {
      await t.tap(find.text('6:00 PM'));
      await t.pumpAndSettle();
    }),
    ('08b_weekly_check_in_form', 1300, (t) => CoachingScreen(api: api(t), initialTab: 2), () => demo(checkInSent: false), (t) async {
      final scrollable = find.descendant(of: find.byType(TabBarView), matching: find.byType(Scrollable)).first;
      await t.scrollUntilVisible(find.text('WEEKLY CHECK-IN'), 300, scrollable: scrollable);
      await t.drag(scrollable, const Offset(0, -250));
      await t.pumpAndSettle();
    }),
    ('09_renewal_prompt', 1300, (t) => CoachingScreen(api: api(t), initialTab: 2), () => demo(renewal: true), (_) async {}),
    ('10_renewal_requested', 1300, (t) => CoachingScreen(api: api(t), initialTab: 2), () => demo(renewal: true, requested: true), (_) async {}),
    ('11_monthly_report', 2100, (t) => MonthlyReportScreen(api: api(t)), demo, (_) async {}),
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

  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (name, height, build, data, steps) in shots) {
    testWidgets(name, (t) async {
      t.view.physicalSize = Size(1170, height * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(demoApp(session(), build(data()), palette: FormaPalette.forma, brightness: Brightness.light));
      await t.pumpAndSettle();
      await steps(t);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../walkthrough/pt/$name.png'));
    }, skip: !on);
  }
}
