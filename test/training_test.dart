import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/core/coaching_api.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/coaching.dart';
import 'package:forma_member/models/training.dart';
import 'package:forma_member/screens/coaching/add_measurement_screen.dart';
import 'package:forma_member/screens/coaching/coach_view.dart';
import 'package:forma_member/screens/coaching/form_clips_section.dart';
import 'package:forma_member/screens/coaching/progress_view.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/training/log_workout_screen.dart';
import 'package:forma_member/screens/training/pt_preview_screen.dart';
import 'package:forma_member/screens/training/record_dialog.dart';
import 'package:forma_member/screens/training/training_screen.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'coaching_test.dart' show FakeTransport, measurementsJson;
import 'support/demo_session.dart';

const base = '/member-portal/training';
final today = DateKey.of(DateTime.now());
const bench = {
  'exerciseId': 'bench1',
  'name': {'en': 'Bench press', 'ar': 'بنش برس'},
  'trackingType': 'reps_weight',
  'sets': [
    {'reps': 8, 'weightKg': 60},
  ],
};

Map<String, dynamic> overviewJson() => {
  'today': today,
  'hasPt': false,
  'workoutCount': 1,
  'workouts': [
    {'id': 'workout-1', 'date': DateKey.add(today, -2), 'title': 'Push day', 'notes': '', 'exercises': [bench]},
  ],
  'streakWeeks': 3,
  'milestone': {'visits': 47, 'reached': 25, 'next': 50},
  'records': [
    {'exerciseId': 'bench1', 'name': bench['name'], 'trackingType': 'reps_weight', 'set': {'reps': 8, 'weightKg': 60}, 'date': today},
  ],
  'insights': [
    {'type': 'stall', 'offerPt': true, 'exercise': bench['name'], 'days': 30},
    {'type': 'from_a_newer_server'},
    {'type': 'streak', 'offerPt': false, 'weeks': 3},
  ],
};

final ptJson = {
  'coaches': [
    {'id': 'c1', 'name': 'Salma', 'bio': 'Strength coach', 'specialties': ['Strength', 'Fat loss'], 'certificates': ['NASM'], 'results': ['10 kg down in 4 months']},
  ],
  'interest': {'hasPt': false, 'status': 'none', 'canAsk': true, 'coachName': null, 'note': ''},
};

FakeTransport transport() => FakeTransport(
  routes: {
    base: overviewJson(),
    '$base/exercises': {
      'exercises': [
        {'id': 'run1', 'name': {'en': 'Treadmill run'}, 'primaryMuscle': 'cardio', 'trackingType': 'distance_time'},
      ],
      'hasMore': false,
    },
    '$base/measurements': measurementsJson,
    '$base/pt': ptJson,
    '$base/pt/interest': {
      'interest': {'hasPt': false, 'status': 'pending', 'canAsk': false},
    },
  },
);

CoachingApi api(FakeTransport t) => CoachingApi(transport: t, store: CoachingStore('m1'), plansOn: false, trainingOn: true);

DemoSession session() => DemoSession()
  ..appConfig = const AppConfig(
    modules: AppModules(training: true),
    training: TrainingParts(measurements: true, ptPreview: true),
  );

OwnWorkout workout(String id) => OwnWorkout(
  id: id,
  date: today,
  title: 'Legs',
  exercises: [LoggedExercise.fromJson(bench)],
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('offline', () {
    test('a workout waits on the phone, shows in the list, then goes up once', () async {
      final t = transport();
      final a = api(t);
      t.failWith = ApiException(0, 'offline');
      expect(await a.saveOwnWorkout(workout('abcdef01')), SaveOutcome.queued);

      final offline = await a.training();
      expect(offline.offline, isTrue);
      expect(offline.overview.workouts.single.pending, isTrue);
      expect(offline.overview.workouts.single.exercises.single.exercise.name.of('ar'), 'بنش برس');

      t
        ..failWith = null
        ..calls.clear();
      final online = await a.training();
      expect(t.of('PUT').single.$2, '$base/workouts/abcdef01');
      expect(online.offline, isFalse);
      expect(online.overview.workouts.map((w) => w.id), ['workout-1']);
    });

    for (final status in [500, 429]) {
      test('a $status keeps the workout for later instead of losing it', () async {
        final t = transport()..failPutWith = ApiException(status, 'later');
        final a = api(t);
        expect(await a.saveOwnWorkout(workout('abcdef01')), SaveOutcome.queued);
        await a.training();
        expect((await a.training()).overview.workouts.first.pending, isTrue);
      });
    }

    test('a refused workout is reported, not kept', () async {
      final t = transport()..failPutWith = ApiException(400, 'no', code: 'LOG_DATE_TOO_OLD');
      final a = api(t);
      expect(await a.saveOwnWorkout(workout('abcdef01')), SaveOutcome.rejected);
      expect((await a.training()).overview.workouts.any((w) => w.pending), isFalse);
    });

    test('a waiting workout the server refuses later stays on the phone to be fixed', () async {
      final t = transport()..failPutWith = ApiException(0, 'offline');
      final a = api(t);
      await a.saveOwnWorkout(workout('abcdef01'));
      t.failPutWith = ApiException(400, 'no', code: 'LOG_DATE_TOO_OLD');
      await a.training();
      expect((await a.training()).overview.workouts.first.pending, isTrue);
    });

    test('deleting takes a waiting workout off the phone', () async {
      final t = transport()..failPutWith = ApiException(0, 'offline');
      final a = api(t);
      await a.saveOwnWorkout(workout('abcdef01'));
      await a.deleteOwnWorkout('abcdef01');
      expect((await a.training()).overview.workouts.any((w) => w.pending), isFalse);
    });
  });

  test('the tab shows when the bar has room, never for guests', () {
    const on = AppModules(training: true, coaching: true);
    expect(shellTabsFor(const AppConfig(modules: AppModules(training: true))).map((t) => t.id), [
      'home', 'packages', 'checkins', 'training', 'account',
    ]);
    expect(shellTabsFor(const AppConfig(modules: on)).map((t) => t.id), ['home', 'coaching', 'packages', 'checkins', 'account']);
    expect(shellTabsFor(const AppConfig(viewer: Viewer.guest, modules: on)).map((t) => t.id), ['welcome', 'account']);
  });

  test('config keeps the training parts when saved on the phone', () {
    final c = AppConfig.fromJson({
      'modules': {'training': true},
      'training': {'records': true, 'measurements': true, 'insights': true, 'ptPreview': false},
    });
    final back = AppConfig.fromJson(c.toJson());
    expect((back.modules.training, back.training.measurements, back.training.ptPreview), (true, true, false));
    expect(AppConfig.fromJson({'training': null}).training.measurements, isFalse);
  });

  testWidgets('My training shows tips, records and workouts; a tip leads to PT', (t) async {
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(transport()))));
    await t.pumpAndSettle();
    expect(find.text('3 visits to reach 50'), findsOneWidget);
    expect(find.text("Bench press hasn't moved"), findsOneWidget);
    await t.tap(find.text('See personal training'));
    await t.pumpAndSettle();
    expect(find.byType(PtPreviewScreen), findsOneWidget);
  });

  testWidgets('log a run from the library', (t) async {
    final tr = transport();
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(tr))));
    await t.pumpAndSettle();
    await t.tap(find.text('Log a workout'));
    await t.pumpAndSettle();
    expect(find.textContaining('Only you can see this'), findsOneWidget);
    await t.tap(find.text('Add exercise'));
    await t.pumpAndSettle();
    await t.tap(find.text('Treadmill run'));
    await t.pumpAndSettle();

    // Nothing typed yet: not sent.
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(tr.of('PUT'), isEmpty);
    expect(find.text('Fill in'), findsOneWidget);

    await t.enterText(find.widgetWithText(TextField, 'km'), '5,5');
    await t.enterText(find.widgetWithText(TextField, 'Minutes'), '30');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final body = tr.of('PUT').single.$3!;
    expect(body['date'], today);
    expect((body['exercises'] as List).single['exerciseId'], 'run1');
    expect((body['exercises'] as List).single['sets'], [
      {'durationSec': 1800, 'distanceM': 5500.0},
    ]);
    expect(find.byType(LogWorkoutScreen), findsNothing);
  });

  testWidgets('a removed set closes first, but is never saved and never the last one', (t) async {
    final tr = transport();
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(tr))));
    await t.pumpAndSettle();
    await t.tap(find.text('Log a workout'));
    await t.pumpAndSettle();
    await t.tap(find.text('Copy my last workout'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add set'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Reps').last, '5');
    final height = t.getSize(find.byType(ClosingRow).first).height;

    await t.tap(find.byIcon(Icons.remove_circle_outline).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(t.getSize(find.byType(ClosingRow).first).height, inExclusiveRange(height / 2, height));
    // The one left cannot be removed while the other is still closing.
    final remove = find.ancestor(of: find.byIcon(Icons.remove_circle_outline).last, matching: find.byType(IconButton));
    expect(t.widget<IconButton>(remove).onPressed, isNull);

    await t.tap(find.text('Save')); // Before it has closed.
    await t.pumpAndSettle();
    final body = tr.of('PUT').single.$3!;
    expect((body['exercises'] as List).single['sets'], [
      {'reps': 5, 'weightKg': 60.0},
    ]);
  });

  testWidgets('typed sets are not lost by a stray back', (t) async {
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(transport()))));
    await t.pumpAndSettle();
    await t.tap(find.text('Log a workout'));
    await t.pumpAndSettle();
    await t.tap(find.text('Copy my last workout'));
    await t.pumpAndSettle();
    expect(find.text('60'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
  });

  Future<void> openDraft(WidgetTester t, CoachingApi a) async {
    await t.pumpWidget(demoApp(session(), TrainingScreen(key: UniqueKey(), api: a)));
    await t.pumpAndSettle();
    await t.tap(find.text('Log a workout'));
    await t.pumpAndSettle();
  }

  /// Types a workout, then the app is gone without Save.
  Future<String> closedWhileTyping(WidgetTester t, CoachingApi a) async {
    await openDraft(t, a);
    await t.tap(find.text('Copy my last workout'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Reps'), '11');
    await t.pumpWidget(const SizedBox()); // Before the delay is over.
    await t.pump();
    return (await a.store.readDraft())!.id;
  }

  testWidgets('a workout the app closed on can be continued, and saving clears it', (t) async {
    final tr = transport();
    final a = api(tr);
    final id = await closedWhileTyping(t, a);
    expect(await CoachingStore('m2').readDraft(), isNull); // Another member on this phone.

    await openDraft(t, a);
    expect(find.text('Continue your workout?'), findsOneWidget);
    await t.tapAt(const Offset(5, 5)); // Closing the question keeps it.
    await t.pumpAndSettle();
    expect(find.byType(LogWorkoutScreen), findsNothing);
    await t.tap(find.text('Log a workout'));
    await t.pumpAndSettle();
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(find.text('11'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(tr.of('PUT').single.$2, '$base/workouts/$id');
    expect(await a.store.readDraft(), isNull);
  });

  group('new records', () {
    TrainingOverview overview({Object? streak = 3}) => TrainingOverview.fromJson({...overviewJson(), 'streakWeeks': streak});
    OwnWorkout sets(List<Map<String, num>> sets, {String id = 'new', String exercise = 'bench1'}) => OwnWorkout(
      id: id,
      date: today,
      exercises: [LoggedExercise.fromJson({...bench, 'exerciseId': exercise, 'sets': sets})],
    );

    test('scores a set as the server does', () {
      const w = TrackingType.repsWeight;
      expect(const TrainingSet(reps: 10, weightKg: 60).score(w), closeTo(80, .001));
      expect(const TrainingSet(reps: 20, weightKg: 60).score(w), const TrainingSet(reps: 12, weightKg: 60).score(w));
      expect(const TrainingSet(reps: 10).score(w), 0);
      expect(const TrainingSet(weightKg: 60).score(w), 0);
      expect(const TrainingSet(durationSec: 90).score(TrackingType.distanceTime), 0);
    });

    test('only a set better than a known best counts', () {
      final found = overview().recordsIn(sets([{'reps': 8, 'weightKg': 62.5}, {'reps': 8, 'weightKg': 65}])).single;
      expect((found.before.weightKg, found.set.weightKg), (60, 65));
      expect(overview().recordsIn(sets([{'reps': 9, 'weightKg': 60}])), hasLength(1)); // More reps count too.
      expect(overview().recordsIn(sets([{'reps': 8, 'weightKg': 60}])), isEmpty);
      expect(overview().recordsIn(sets([{'reps': 8, 'weightKg': 90}], exercise: 'first-time')), isEmpty);
      expect(overview(streak: null).recordsIn(sets([{'reps': 8, 'weightKg': 90}])), isEmpty); // The gym has them off.
    });

    test('a workout waiting on the phone is a best too, but never against itself', () {
      final waiting = overview().withWorkouts([sets([{'reps': 8, 'weightKg': 70}], id: 'waiting')]);
      expect(waiting.recordsIn(sets([{'reps': 8, 'weightKg': 65}])), isEmpty);
      expect(waiting.recordsIn(sets([{'reps': 8, 'weightKg': 70}], id: 'waiting')), hasLength(1));
    });

    for (final (kg, isRecord) in [('65', true), ('60', false)]) {
      testWidgets('saving $kg kg ${isRecord ? 'shows the record' : 'just says it is saved'}', (t) async {
        await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(transport()))));
        await t.pumpAndSettle();
        await t.tap(find.text('Log a workout'));
        await t.pumpAndSettle();
        await t.tap(find.text('Copy my last workout'));
        await t.pumpAndSettle();
        await t.enterText(find.widgetWithText(TextField, '60'), kg);
        await t.tap(find.text('Save'));
        await t.pumpAndSettle();
        expect(find.byType(LogWorkoutScreen), findsNothing);
        if (!isRecord) {
          expect(find.byType(RecordDialog), findsNothing);
          return;
        }
        expect(find.descendant(of: find.byType(RecordDialog), matching: find.text('8 reps × 65 kg')), findsOneWidget);
        expect(find.text('Before: 8 reps × 60 kg'), findsOneWidget);
        await t.tap(find.text('Done'));
        await t.pumpAndSettle();
        expect(find.byType(RecordDialog), findsNothing);
      });
    }

    for (final lang in ['en', 'ar']) {
      testWidgets('the card fits big text on a small phone ($lang)', (t) async {
        t.view.physicalSize = const Size(360 * 3, 740 * 3);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final rec = overview().recordsIn(sets([{'reps': 8, 'weightKg': 65}])).single;
        await t.pumpWidget(demoApp(session(), RecordDialog(records: [rec, rec, rec]), lang: lang, textScale: 2));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  });

  testWidgets('a draft goes away with Start over and with Leave', (t) async {
    final a = api(transport());
    await closedWhileTyping(t, a);
    await openDraft(t, a);
    await t.tap(find.text('Start over'));
    await t.pumpAndSettle();
    expect(find.text('11'), findsNothing);
    expect(await a.store.readDraft(), isNull);

    await t.tap(find.text('Copy my last workout'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(await a.store.readDraft(), isNotNull);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Leave'));
    await t.pumpAndSettle();
    expect(find.byType(LogWorkoutScreen), findsNothing);
    expect(await a.store.readDraft(), isNull);
  });

  testWidgets('a refused workout stays typed and kept; changing a saved one keeps no draft', (t) async {
    final a = api(transport()..failPutWith = ApiException(400, 'no', code: 'LOG_DATE_TOO_OLD'));
    await openDraft(t, a);
    await t.tap(find.text('Copy my last workout'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.byType(LogWorkoutScreen), findsOneWidget);
    expect(await a.store.readDraft(), isNotNull);

    await t.pumpWidget(const SizedBox()); // Takes the first screen off.
    await a.store.writeDraft(null);
    final overview = TrainingOverview.fromJson(overviewJson());
    await t.pumpWidget(demoApp(session(), LogWorkoutScreen(key: UniqueKey(), api: a, overview: overview, workout: workout('abcdef01'))));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Reps'), '12');
    await t.pump(const Duration(seconds: 1));
    expect(await a.store.readDraft(), isNull);
  });

  testWidgets('asking about PT says the coach will see earlier logs, then shows the request', (t) async {
    final tr = transport();
    await t.pumpWidget(demoApp(session(), PtPreviewScreen(api: api(tr))));
    await t.pumpAndSettle();
    await t.tap(find.text("I'm interested in PT"));
    await t.pumpAndSettle();
    expect(find.textContaining('your coach will see the workouts'), findsOneWidget);
    expect(tr.of('POST'), isEmpty);
    await t.tap(find.text('Yes, contact me'));
    await t.pumpAndSettle();
    expect(tr.of('POST').single.$2, '$base/pt/interest');
    expect(find.text("I'm interested in PT"), findsNothing);
    expect(find.textContaining('We got your request'), findsOneWidget);
  });

  testWidgets('shows "Your coach" when the gym limits it, also before one is linked', (t) async {
    for (final (coaches, text) in [(ptJson['coaches'], 'Salma'), (const [], 'The gym will choose one')]) {
      final tr = transport()..routes['$base/pt'] = {...ptJson, 'coaches': coaches, 'ownCoachOnly': true};
      await t.pumpWidget(demoApp(session(), PtPreviewScreen(key: UniqueKey(), api: api(tr))));
      await t.pumpAndSettle();
      await t.drag(find.byType(ListView), const Offset(0, -1500));
      await t.pumpAndSettle();
      expect(find.text('YOUR COACH'), findsOneWidget);
      expect(find.text('OUR COACHES'), findsNothing);
      expect(find.textContaining(text), findsOneWidget);
    }
  });

  testWidgets("shows the coach's note on the workout and when it is opened", (t) async {
    final json = <String, dynamic>{
      ...overviewJson(),
      'workouts': [
        {
          'id': 'workout-1',
          'date': DateKey.add(today, -2),
          'title': 'Push day',
          'notes': '',
          'exercises': [bench],
          'feedback': {'text': 'Lower the bar slower', 'coachName': 'Salma', 'at': '2026-12-16T10:00:00Z'},
        },
      ],
    };
    final tr = transport()..routes[base] = json;
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: api(tr))));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -1500));
    await t.pumpAndSettle();
    expect(find.textContaining('Coach left a note'), findsOneWidget);
    await t.tap(find.text('Push day'));
    await t.pumpAndSettle();
    expect(find.text('Lower the bar slower'), findsOneWidget);
    expect(find.textContaining('From Salma'), findsOneWidget);
  });

  testWidgets('My coach shows the coach and their notes, newest first', (t) async {
    final tr = transport()
      ..routes['/member-portal/coaching/coach'] = {
        'coach': ptJson['coaches'] is List ? (ptJson['coaches'] as List).first : null,
        'notes': [
          {'kind': 'self', 'date': today, 'title': 'Run', 'feedback': {'text': 'Good pace', 'coachName': 'Salma'}},
          {'kind': 'plan', 'date': today, 'title': 'Strength A', 'feedback': {'text': 'Go heavier', 'coachName': 'Salma'}},
          {'kind': 'plan', 'date': today, 'title': 'Old', 'feedback': null},
        ],
      };
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(api: api(tr)))));
    await t.pumpAndSettle();
    expect(find.text('Salma'), findsOneWidget);
    expect(find.text('Good pace'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Go heavier'), 200);
    expect(find.text('Go heavier'), findsOneWidget);
    expect(find.textContaining('Old'), findsNothing);
  });

  testWidgets('My coach shows progress near the end of PT and asks the gym to renew', (t) async {
    final tr = transport()
      ..routes['/member-portal/coaching/coach'] = {
        'coach': null,
        'notes': [],
        'renewal': {
          'reason': 'few_sessions',
          'requested': false,
          'sessionsLeft': 2,
          'endsOn': '2026-12-31',
          'progress': {'workouts': 14, 'ptSessions': 6, 'records': 3, 'weightChangeKg': -2.5},
        },
      }
      ..routes['/member-portal/coaching/renew'] = {};
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(api: api(tr)))));
    await t.pumpAndSettle();
    expect(find.text('2 PT sessions left'), findsOneWidget);
    expect(find.textContaining('14 workouts'), findsOneWidget);
    expect(find.textContaining('-2.5 kg'), findsOneWidget);
    await t.tap(find.text('Ask to renew personal training'));
    await t.pumpAndSettle();
    expect(tr.of('POST').map((c) => c.$2), ['/member-portal/coaching/renew']);
  });

  testWidgets('My coach shrinks a form clip, sends it in parts, then shows it with the coach note', (t) async {
    final tr = transport()
      ..routes['/member-portal/coaching/coach'] = {'coach': null, 'notes': []}
      ..routes['/member-portal/coaching/clips'] = {
        'activePt': true,
        'retentionDays': 7,
        'maxSeconds': 60,
        'clips': [
          {'id': 'c1', 'exercise': 'Squat', 'createdAt': '2026-12-17T10:00:00Z', 'deletesOn': '2026-12-24T10:00:00Z', 'feedback': {'text': 'Knees out', 'coachName': 'Salma'}},
          {'id': 'c0', 'exercise': 'Bench', 'status': 'removed', 'createdAt': '2026-12-16T10:00:00Z', 'feedback': {'text': 'Elbows in', 'coachName': 'Salma'}},
        ],
        // POST answer: the new clip and a link per part.
        'clip': {'id': 'c2', 'status': 'uploading'},
        'upload': {
          'mode': 'parts',
          'parts': [
            {'partNumber': 1, 'size': 40, 'url': 'https://r2.example/p1'},
            {'partNumber': 2, 'size': 24, 'url': 'https://r2.example/p2'},
          ],
        },
      }
      ..routes['/member-portal/coaching/clips/c2/done'] = {'clip': {'id': 'c2', 'status': 'ready'}};
    final uploads = <(String, int, int)>[];
    final coaching = CoachingApi(
      transport: tr,
      store: CoachingStore('m1'),
      uploadClip: (url, headers, body, length, {abort}) async {
        final bytes = await body.fold<int>(0, (n, chunk) => n + chunk.length);
        uploads.add((url, length, bytes));
        return '"etag-${uploads.length}"';
      },
    );
    final shrinker = _FakeShrinker(seconds: 42);
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(
      api: coaching,
      pickVideo: (source, max) async => XFile.fromData(Uint8List.fromList(List.filled(64, 1)), name: 'lift.mp4'),
      shrinker: shrinker,
    ))));
    await t.pumpAndSettle();
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Knees out'), findsOneWidget);
    // A clip whose video the coach deleted keeps its note.
    expect(find.text('Elbows in'), findsOneWidget);
    expect(find.text('Your coach deleted the video. Their note stays here.'), findsOneWidget);

    await t.tap(find.text('Send a form clip'));
    await t.pumpAndSettle();
    expect(find.text('Camera tips for a small, clear video'), findsOneWidget);
    expect(find.textContaining('Up to 60 seconds and 100 MB'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Exercise (optional)'), 'Deadlift');
    await t.tap(find.text('Record (up to 60 s)'));
    await t.pumpAndSettle();

    expect(shrinker.shrunk, isTrue);
    expect(uploads, [('https://r2.example/p1', 40, 40), ('https://r2.example/p2', 24, 24)]);
    final start = tr.of('POST').firstWhere((c) => c.$2 == '/member-portal/coaching/clips');
    expect(start.$3, {'exercise': 'Deadlift', 'note': '', 'sizeBytes': 64, 'multipart': true, 'durationSeconds': 42});
    final done = tr.of('POST').firstWhere((c) => c.$2 == '/member-portal/coaching/clips/c2/done');
    expect(done.$3, {
      'parts': [
        {'partNumber': 1, 'etag': '"etag-1"'},
        {'partNumber': 2, 'etag': '"etag-2"'},
      ],
    });
    expect(find.text('Sent to your coach'), findsOneWidget);
    expect(shrinker.cleaned, isTrue);
  });

  testWidgets('My coach refuses a gallery video longer than the limit before uploading', (t) async {
    final tr = transport()
      ..routes['/member-portal/coaching/coach'] = {'coach': null, 'notes': []}
      ..routes['/member-portal/coaching/clips'] = {'activePt': true, 'retentionDays': 7, 'maxSeconds': 60, 'clips': []};
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(
      api: api(tr),
      pickVideo: (source, max) async => XFile.fromData(Uint8List.fromList(List.filled(64, 1)), name: 'long.mp4'),
      shrinker: _FakeShrinker(seconds: 95),
    ))));
    await t.pumpAndSettle();
    await t.tap(find.text('Send a form clip'));
    await t.pumpAndSettle();
    await t.tap(find.text('Choose a video'));
    await t.pumpAndSettle();
    expect(find.textContaining('longer than 60 seconds'), findsOneWidget);
    expect(tr.of('POST').where((c) => c.$2 == '/member-portal/coaching/clips'), isEmpty);
  });

  group('form clip parts upload', () {
    Map<String, dynamic> started() => {
      'clip': {'id': 'c9', 'status': 'uploading'},
      'upload': {
        'mode': 'parts',
        'parts': [
          {'partNumber': 1, 'size': 5, 'url': 'u1'},
          {'partNumber': 2, 'size': 3, 'url': 'u2'},
        ],
      },
    };
    Stream<List<int>> read(int a, int b) => Stream.value(List.filled(b - a, 7));

    test('retries only the part that dropped, and reports progress', () async {
      final tr = transport()
        ..routes['/member-portal/coaching/clips'] = started()
        ..routes['/member-portal/coaching/clips/c9/done'] = {'clip': {'id': 'c9', 'status': 'ready'}};
      final calls = <String>[];
      final coaching = CoachingApi(transport: tr, store: CoachingStore('m1'), uploadClip: (url, h, body, len, {abort}) async {
        await body.drain<void>();
        calls.add(url);
        if (url == 'u2' && calls.where((c) => c == 'u2').length == 1) throw ApiException(0, 'No connection');
        return 'e-$url';
      });
      final progress = <int>[];
      final clip = await coaching.sendFormClip(read: read, sizeBytes: 8, onProgress: (sent, _) => progress.add(sent), retryDelay: Duration.zero);
      expect(clip.id, 'c9');
      expect(calls, ['u1', 'u2', 'u2']);
      expect(progress.last, 8);
      expect(progress, containsAllInOrder([5, 8]));
    });

    test('cancel stops the upload and deletes the clip', () async {
      final tr = transport()..routes['/member-portal/coaching/clips'] = started();
      final cancel = ClipCancel();
      final coaching = CoachingApi(transport: tr, store: CoachingStore('m1'), uploadClip: (url, h, body, len, {abort}) async {
        await body.drain<void>();
        cancel.cancel(); // pressed while part 1 was going up
        return 'e-$url';
      });
      await expectLater(coaching.sendFormClip(read: read, sizeBytes: 8, cancel: cancel), throwsA(isA<ClipCancelled>()));
      await Future<void>.delayed(Duration.zero);
      expect(tr.of('DELETE').map((c) => c.$2), contains('/member-portal/coaching/clips/c9'));
      expect(tr.of('POST').where((c) => c.$2.endsWith('/done')), isEmpty);
    });

    test('a lost answer from /done keeps the clip (the server may have finished it)', () async {
      final tr = transport()..routes['/member-portal/coaching/clips'] = started();
      final coaching = CoachingApi(
        transport: _DoneFails(tr),
        store: CoachingStore('m1'),
        uploadClip: (url, h, body, len, {abort}) async {
          await body.drain<void>();
          return 'e-$url';
        },
      );
      await expectLater(coaching.sendFormClip(read: read, sizeBytes: 8), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);
      expect(tr.of('DELETE'), isEmpty);
    });

    test('an expired link is not retried', () async {
      final tr = transport()..routes['/member-portal/coaching/clips'] = started();
      var tries = 0;
      final coaching = CoachingApi(transport: tr, store: CoachingStore('m1'), uploadClip: (url, h, body, len, {abort}) async {
        tries++;
        throw ApiException(403, 'Upload failed');
      });
      await expectLater(coaching.sendFormClip(read: read, sizeBytes: 8, retryDelay: Duration.zero), throwsA(isA<ApiException>()));
      expect(tries, 1);
    });
  });

  testWidgets('My coach books a PT time and cancels a booking, without ever showing a limit', (t) async {
    final soon = DateTime.now().add(const Duration(days: 2));
    final at = DateTime(soon.year, soon.month, soon.day, 18).toUtc().toIso8601String();
    final end = DateTime(soon.year, soon.month, soon.day, 19).toUtc().toIso8601String();
    final later = DateTime(soon.year, soon.month, soon.day + 1, 9).toUtc().toIso8601String();
    final tr = transport()
      ..routes['/member-portal/coaching/coach'] = {'coach': null, 'notes': []}
      ..routes['/member-portal/coaching/pt-sessions'] = {
        'canBook': true,
        'sessionsLeft': 5,
        'cancelCutoffHours': 12,
        'slots': [
          {'id': 's1', 'startAt': at, 'endAt': end, 'available': true},
          {'id': 's2', 'startAt': later, 'endAt': later, 'available': false},
        ],
        'bookings': [
          {'id': 'b1', 'startAt': later, 'status': 'booked', 'canCancel': true},
        ],
      };
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(api: api(tr)))));
    await t.pumpAndSettle();
    expect(find.textContaining('5 sessions left'), findsOneWidget);
    expect(find.textContaining('up to 12 hours before'), findsOneWidget);

    await t.ensureVisible(find.text('6:00 PM'));
    await t.tap(find.text('6:00 PM'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Book'));
    await t.pumpAndSettle();
    expect(tr.of('POST').map((c) => c.$2), contains('/member-portal/coaching/pt-sessions/slots/s1/book'));

    await t.tap(find.widgetWithText(TextButton, 'Cancel'));
    await t.pumpAndSettle();
    expect(tr.of('DELETE').map((c) => c.$2), contains('/member-portal/coaching/pt-sessions/bookings/b1'));
  });

  testWidgets('My coach says where notes will appear when there are none', (t) async {
    final tr = transport()..routes['/member-portal/coaching/coach'] = {'coach': null, 'notes': []};
    await t.pumpWidget(demoApp(session(), Scaffold(body: CoachView(api: api(tr)))));
    await t.pumpAndSettle();
    expect(find.textContaining('the note shows here'), findsOneWidget);
  });

  testWidgets('a workout that waited past the 30 days can still be opened and deleted', (t) async {
    final tr = transport()..failPutWith = ApiException(0, 'offline');
    final a = api(tr);
    await a.saveOwnWorkout(OwnWorkout(id: 'abcdef01', date: DateKey.add(today, -40), title: 'Old one', exercises: [LoggedExercise.fromJson(bench)]));
    tr.failPutWith = ApiException(400, 'no', code: 'LOG_DATE_TOO_OLD');
    await t.pumpWidget(demoApp(session(), TrainingScreen(api: a)));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -1500));
    await t.pumpAndSettle();
    await t.tap(find.text('Old one'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(find.text('Old one'), findsNothing);
  });

  testWidgets('the measurement form says when a coach can see it', (t) async {
    await t.pumpWidget(demoApp(session(), AddMeasurementScreen(api: api(transport()))));
    await t.pumpAndSettle();
    expect(find.textContaining('only while you have personal training'), findsOneWidget);
  });

  testWidgets('without coaching plans, progress uses the training measurements only', (t) async {
    final tr = transport();
    await t.pumpWidget(demoApp(session(), ProgressScreen(api: api(tr))));
    await t.pumpAndSettle();
    expect(tr.calls.map((c) => c.$2), ['$base/measurements']);
    expect(find.text('Weight trend'), findsOneWidget);
  });

  // 200% text on a small phone, and 48dp labelled tap targets, as a11y_test does for the other screens.
  final screens = <String, Widget Function()>{
    'training': () => TrainingScreen(api: api(transport())),
    'log': () => LogWorkoutScreen(
      api: api(transport()),
      overview: TrainingOverview.fromJson(overviewJson()),
      workout: OwnWorkout.fromJson((overviewJson()['workouts'] as List).first),
    ),
    'pt': () => PtPreviewScreen(api: api(transport())),
  };
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final (lang, scale) in [('en', 2.0), ('ar', 2.0), ('en', 1.0)]) {
      testWidgets('$name fits and is tappable ($lang, $scale)', (t) async {
        t.view.physicalSize = const Size(360 * 3, 740 * 3);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final handle = t.ensureSemantics();
        await t.pumpWidget(demoApp(session(), screen(), lang: lang, textScale: scale));
        await t.pumpAndSettle();
        for (var i = 0; i < 6; i++) {
          expect(t.takeException(), isNull);
          if (scale == 1) {
            await expectLater(t, meetsGuideline(androidTapTargetGuideline));
            await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          }
          await t.drag(find.byType(ListView).first, const Offset(0, -400));
          await t.pumpAndSettle();
        }
        handle.dispose();
      });
    }
  }
}

/// Skips native video work: a fixed length, and no shrunk copy (the original is sent).
class _FakeShrinker extends ClipShrinker {
  _FakeShrinker({required double seconds}) : length = seconds;

  final double length;
  bool shrunk = false;
  bool cleaned = false;

  @override
  Future<double?> seconds(String path) async => length;

  @override
  Future<String?> shrink(String path, void Function(double percent) onProgress) async {
    shrunk = true;
    onProgress(100);
    return null;
  }

  @override
  Future<void> cancel() async {}

  @override
  Future<void> cleanup() async => cleaned = true;
}

/// Passes everything to [inner] but drops the connection on /done.
class _DoneFails implements CoachingTransport {
  _DoneFails(this.inner);
  final FakeTransport inner;

  @override
  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      path.endsWith('/done') ? Future.error(ApiException(0, 'No connection')) : inner.post(path, body);
  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) => inner.get(path, query: query);
  @override
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) => inner.put(path, body);
  @override
  Future<Map<String, dynamic>> delete(String path) => inner.delete(path);
  @override
  Future<Map<String, dynamic>> postFile(String path, {required String field, required List<int> bytes, required String filename}) =>
      inner.postFile(path, field: field, bytes: bytes, filename: filename);
}
