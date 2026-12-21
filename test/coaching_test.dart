import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:forma_member/core/screen_awake.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/core/coaching_api.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/coaching.dart';
import 'package:forma_member/screens/coaching/add_measurement_screen.dart';
import 'package:forma_member/screens/account_tab.dart';
import 'package:forma_member/screens/coaching/coaching_charts.dart';
import 'package:forma_member/screens/coaching/coaching_screen.dart';
import 'package:forma_member/screens/coaching/progress_view.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/demo_session.dart';

Map<String, dynamic> todayJson({String date = '2026-12-10', bool restDay = false, List<Map<String, dynamic>> entries = const []}) => {
      'date': date,
      'today': '2026-12-10',
      'weekday': 4,
      'workout': {
        'available': true,
        'plan': {'id': 'wp1', 'title': 'Push / Pull', 'version': 2, 'goal': 'hypertrophy'},
        'restDay': restDay,
        'day': restDay
            ? null
            : {
                'key': 'a',
                'name': 'Day A – Push',
                'weekdays': [0, 4],
                'exercises': [
                  {
                    'exerciseKind': 'reference',
                    'exerciseId': 'bench1',
                    'name': {'en': 'Bench press', 'ar': 'بنش برس'},
                    'restSec': 90,
                    'tempo': '3-1-1',
                    'thumbnailUrl': null,
                    'sets': [
                      {'type': 'warmup', 'reps': 15},
                      {'type': 'working', 'reps': 8, 'repsMax': 12, 'targetWeightKg': 60},
                    ],
                  },
                ],
              },
        'days': [
          {'key': 'a', 'name': 'Day A – Push', 'weekdays': [0, 4], 'exerciseCount': 1},
          {'key': 'b', 'name': 'Day B – Pull', 'weekdays': [1], 'exerciseCount': 2},
        ],
        'log': {'entries': entries, 'completedAt': null},
      },
      'nutrition': {
        'available': true,
        'plan': {'id': 'np1', 'title': 'Cut', 'version': 1, 'dayMode': 'training_rest', 'tolerancePct': 5},
        'dayType': {
          'key': 'training',
          'name': 'Training',
          'targets': {'kcal': 2300, 'proteinG': 150, 'carbsG': 200, 'fatG': 60},
          'meals': [
            {
              'name': 'Breakfast',
              'time': '08:00',
              'items': [
                {'name': {'en': 'Oats', 'ar': 'شوفان'}, 'quantity': 80, 'unitLabel': 'g', 'grams': 80, 'kcal': 300, 'proteinG': 10, 'carbsG': 54, 'fatG': 5},
                {
                  'name': {'en': 'Eggs'}, 'quantity': 3, 'unitLabel': 'egg', 'grams': 150, 'kcal': 210, 'proteinG': 18, 'carbsG': 1, 'fatG': 15,
                  'alternatives': [
                    {'name': {'en': 'Greek yogurt'}, 'quantity': 200, 'unitLabel': 'g', 'grams': 200, 'kcal': 190, 'proteinG': 20, 'carbsG': 8, 'fatG': 8},
                  ],
                },
              ],
              'totals': {'kcal': 510, 'proteinG': 28, 'carbsG': 55, 'fatG': 20},
            },
            {
              'name': 'Lunch',
              'items': [
                {'name': {'en': 'Chicken breast'}, 'quantity': 200, 'grams': 200, 'kcal': 330, 'proteinG': 62, 'carbsG': 0, 'fatG': 7},
              ],
              'totals': {'kcal': 330, 'proteinG': 62},
            },
          ],
        },
        'log': {'meals': []},
      },
    };

final plansJson = {
  'workout': {
    'available': true,
    'plan': {'id': 'wp1', 'title': 'Push / Pull', 'version': 2},
    'days': [(todayJson()['workout'] as Map)['day']],
  },
  'nutrition': {'available': false, 'reason': 'pt_expired'},
};

final historyJson = {
  'from': '2026-11-11',
  'to': '2026-12-10',
  'today': '2026-12-10',
  'streak': 2,
  'days': [
    {'date': '2026-12-09', 'workout': {'setsDone': 4, 'setsTotal': 4, 'completed': true}},
    {'date': '2026-12-10', 'nutrition': {'mealsDone': 1, 'mealsTotal': 2}},
  ],
};

final measurementsJson = {
  'items': [
    {'id': 'm2', 'measuredAt': '2026-12-09T08:00:00Z', 'recordedBy': 'member', 'weightKg': 79, 'bodyFatPct': 21, 'canDelete': true, 'deltas': {'weightKg': -3}},
    {'id': 'm1', 'measuredAt': '2026-11-01T08:00:00Z', 'recordedBy': 'staff', 'weightKg': 82, 'bodyFatPct': 24, 'coachComment': 'Good start', 'deltas': {}},
  ],
  'sinceFirst': {'weightKg': -3, 'bodyFatPct': -3},
};

/// Records calls; answers from [routes] or throws [failWith].
class FakeTransport implements CoachingTransport {
  FakeTransport({Map<String, Map<String, dynamic>>? routes}) : routes = routes ?? {};

  final Map<String, Map<String, dynamic>> routes;
  final calls = <(String, String, Map<String, dynamic>?)>[];
  ApiException? failWith;
  ApiException? failPutWith;

  Future<Map<String, dynamic>> _answer(String verb, String path, [Map<String, dynamic>? body]) async {
    calls.add((verb, path, body));
    if (failWith != null) throw failWith!;
    if (verb == 'PUT' && failPutWith != null) throw failPutWith!;
    return routes[path] ?? const {};
  }

  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) => _answer('GET', path, query);
  @override
  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) => _answer('POST', path, body);
  @override
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) => _answer('PUT', path, body);
  @override
  Future<Map<String, dynamic>> delete(String path) => _answer('DELETE', path);
  @override
  Future<Map<String, dynamic>> postFile(String path, {required String field, required List<int> bytes, required String filename}) =>
      _answer('FILE', path, {'field': field, 'filename': filename, 'size': bytes.length});

  List<(String, String, Map<String, dynamic>?)> of(String verb) => calls.where((c) => c.$1 == verb).toList();
}

const base = '/member-portal/coaching';

FakeTransport fullTransport() => FakeTransport(routes: {
      '$base/today': todayJson(),
      '$base/plans': plansJson,
      '$base/history': historyJson,
      '$base/measurements': measurementsJson,
    });

/// Holds the next PUT until [gate] completes, to overlap a flush with a save.
class GatedTransport extends FakeTransport {
  GatedTransport() : super(routes: fullTransport().routes);

  Completer<void>? gate;

  @override
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final g = gate;
    gate = null;
    if (g != null) await g.future;
    return super.put(path, body);
  }
}

/// Holds the day asked for until [gate] completes.
class SlowDayTransport extends FakeTransport {
  SlowDayTransport() : super(routes: fullTransport().routes);

  Completer<void>? gate;

  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    final g = gate;
    if (g != null) await g.future;
    return super.get(path, query: query);
  }
}

CoachingApi apiWith(FakeTransport t) => CoachingApi(transport: t, store: CoachingStore('m1'));

void main() {
  test('exercise detail parses steps, photos and the machine, falling back across languages', () {
    final d = ExerciseDetail.fromJson({
      'exercise': {
        'name': {'en': 'Bench press', 'ar': null},
        'images': [
          {'url': '/media/exercises/fedb/bench/0.webp', 'position': 'start'},
        ],
        'instructions': {'en': ['Lie down.', 'Press.'], 'ar': []},
        'cues': {'en': [], 'ar': ['المرفقين 45']},
        'machine': {'name': {'en': 'Flat bench'}, 'imageUrl': '/media/exercises/fedb/bench/1.webp'},
        'gymMachineLabel': 'Bench 2',
      },
    });
    expect(d.imageUrls, ['/media/exercises/fedb/bench/0.webp']);
    expect(d.instructions.of('ar'), ['Lie down.', 'Press.']);
    expect(d.cues.of('en'), ['المرفقين 45']);
    expect(d.machineName?.of('en'), 'Flat bench');
    expect(d.machineImageUrl, '/media/exercises/fedb/bench/1.webp');
    expect(PlanExercise.fromJson({'exerciseKind': 'reference', 'exerciseId': 'x', 'name': {'en': 'A'}}).hasDetail, isTrue);
    expect(PlanExercise.fromJson({'name': {'en': 'A'}}).hasDetail, isFalse);
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('models', () {
    test('parse today with ticks, targets and totals', () {
      final t = CoachingToday.fromJson(todayJson(entries: [
        {'exerciseIdx': 0, 'setIdx': 1, 'done': true, 'actualReps': 10, 'actualWeightKg': 62.5},
      ]));
      expect(t.workout.plan!.version, 2);
      expect(t.workout.day!.exercises.first.name.of('ar'), 'بنش برس');
      expect(t.workout.day!.exercises.first.sets[1].repsLabel, '8–12');
      expect(t.workout.ticks.doneCount(t.workout.day!), 1);
      expect(t.workout.ticks.toJson().single, containsPair('actualWeightKg', 62.5));
      final day = t.nutrition.dayType!;
      expect(day.targets.kcal, 2300);
      expect(day.meals.first.items[1].alternatives.single.name.of('en'), 'Greek yogurt');
      // Ticking the whole meal counts all its items; a single item counts on its own.
      t.nutrition.ticks.meal(0).done = true;
      t.nutrition.ticks.meal(1).itemsDone.add(0);
      expect(t.nutrition.ticks.eaten(day).kcal, 840);
      expect(t.nutrition.ticks.mealsDone(day), 1);
      expect(t.nutrition.ticks.toJson().first, {'mealIdx': 0, 'done': true, 'itemsDone': <int>[]});
    });

    test('empty reasons, history and measurements', () {
      final empty = CoachingToday.fromJson({
        'date': '2026-12-10',
        'workout': {'available': false, 'reason': 'pt_expired'},
        'nutrition': {'available': false, 'reason': 'hidden'},
      });
      expect(empty.hasAnyPlan, isFalse);
      expect(empty.workout.reason, PlanEmptyReason.ptExpired);
      expect(empty.nutrition.reason, PlanEmptyReason.hidden);
      expect(CoachingPlans.fromJson(plansJson).nutritionReason, PlanEmptyReason.ptExpired);

      final h = CoachingHistory.fromJson(historyJson);
      expect(h.streak, 2);
      expect(h.on('2026-12-09')!.workoutCompleted, isTrue);
      expect(h.on('2026-12-10')!.score, .5);

      final m = MeasurementList.fromJson(measurementsJson);
      expect(m.items.first.deltaWeightKg, -3);
      expect(m.items.first.canDelete, isTrue);
      expect(m.items.last.recordedByMember, isFalse);
      expect(const NewMeasurement(weightKg: 80, bodyFatPct: 20).toJson(), {'weightKg': 80, 'bodyFatPct': 20});
      expect(DateKey.add('2026-12-31', 1), '2027-01-01');
    });

    test('app config carries the coaching module', () {
      final c = AppConfig.fromJson({'modules': {'coaching': true}});
      expect(c.modules.coaching, isTrue);
      expect(AppConfig.fromJson(c.toJson()).modules.coaching, isTrue);
    });
  });

  group('offline queue', () {
    test('keeps ticks on the phone without signal and sends them later', () async {
      final t = fullTransport()..failPutWith = ApiException(0, 'offline');
      final api = apiWith(t);
      final today = (await api.today()).today;
      today.workout.ticks.entry(0, 1).done = true;
      final out = await api.saveWorkout(plan: today.workout.plan!, dayKey: 'a', date: today.date, ticks: today.workout.ticks);
      expect(out, SaveOutcome.queued);
      expect(await api.pendingCount(), 1);

      // A second save for the same day replaces the first in the queue.
      today.workout.ticks.entry(0, 0).done = true;
      await api.saveWorkout(plan: today.workout.plan!, dayKey: 'a', date: today.date, ticks: today.workout.ticks);
      expect(await api.pendingCount(), 1);

      // Offline load: the cached day comes back with the queued ticks on top.
      t.failWith = ApiException(0, 'offline');
      final cached = await api.today();
      expect(cached.offline, isTrue);
      expect(cached.today.workout.ticks.doneCount(cached.today.workout.day!), 2);

      t
        ..failWith = null
        ..failPutWith = null;
      await api.flush();
      expect(await api.pendingCount(), 0);
      final sent = t.of('PUT').last;
      expect(sent.$2, '$base/workout-log');
      expect(sent.$3!['planVersion'], 2);
      expect((sent.$3!['entries'] as List).length, 2);
    });

    test('a save during a slow flush keeps its newer ticks', () async {
      final t = GatedTransport()..failPutWith = ApiException(0, 'offline');
      final api = apiWith(t);
      final today = (await api.today()).today;
      today.workout.ticks.entry(0, 1).done = true;
      await api.saveWorkout(plan: today.workout.plan!, dayKey: 'a', date: today.date, ticks: today.workout.ticks);

      // The flush hangs on a weak signal; meanwhile the member ticks another set.
      final gate = t.gate = Completer<void>();
      final flushing = api.flush();
      await Future<void>.delayed(const Duration(milliseconds: 20)); // the flush is now waiting on its send
      today.workout.ticks.entry(0, 0).done = true;
      final saving = api.saveWorkout(plan: today.workout.plan!, dayKey: 'a', date: today.date, ticks: today.workout.ticks);
      Future<void>.delayed(const Duration(milliseconds: 50), gate.complete);
      await Future.wait([flushing, saving]);

      final queue = await CoachingStore('m1').readQueue();
      expect(queue, hasLength(1));
      expect((queue.single.body['entries'] as List).length, 2);
    });

    test('drops a save the server refuses and reports it', () async {
      final t = fullTransport()..failPutWith = ApiException(409, 'updated', code: 'PLAN_UPDATED');
      final api = apiWith(t);
      final today = (await api.today()).today;
      final out = await api.saveNutrition(plan: today.nutrition.plan!, dayTypeKey: 'training', date: today.date, ticks: today.nutrition.ticks);
      expect(out, SaveOutcome.rejected);
      expect(await api.pendingCount(), 0);
    });

    test('caches per member', () async {
      final t = fullTransport();
      await apiWith(t).today();
      t.failWith = ApiException(0, 'offline');
      final other = CoachingApi(transport: t, store: CoachingStore('m2'));
      expect(() => other.today(), throwsA(isA<ApiException>()));
    });

    test('keeps saved days for two weeks of the gym\'s today, then drops them', () async {
      final store = CoachingStore('m1');
      await store.cacheToday(todayJson(date: '2026-11-25'), isToday: false); // 15 days before today (2026-12-10)
      await store.cacheToday(todayJson(date: '2026-11-26'), isToday: false); // exactly 14 days: kept
      await store.cacheToday(todayJson(), isToday: true);
      expect(await store.cachedToday('2026-11-25'), isNull);
      expect(await store.cachedToday('2026-11-26'), isNotNull);
      expect(await store.cachedToday('2026-12-10'), isNotNull);
      expect(await store.cachedToday(null), isNotNull); // the "last today" copy is never pruned
    });
  });

  group('screens', () {
    Future<void> pump(WidgetTester tester, Widget child, {String lang = 'en', double textScale = 1}) async {
      tester.view.physicalSize = const Size(360 * 3, 740 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(demoApp(DemoSession(), Scaffold(body: child), lang: lang, textScale: textScale));
      await tester.pumpAndSettle();
    }

    testWidgets('a ticked set reaches the home-screen widget; another day does not', (tester) async {
      final seen = <int>[];
      final t = fullTransport();
      final api = CoachingApi(
        transport: t,
        store: CoachingStore('m1'),
        onToday: (d) => seen.add(d.workout.ticks.doneCount(d.workout.day!)),
      );
      await pump(tester, CoachingHome(api: api));
      final before = seen.last;
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(seen.last, before + 1);

      final count = seen.length;
      t.routes['$base/today'] = todayJson(date: '2026-12-09');
      await api.today(date: '2026-12-09');
      expect(seen, hasLength(count));
    });

    final formList = find.descendant(of: find.byType(AddMeasurementScreen), matching: find.byType(Scrollable)).first;

    testWidgets('today: tick a set and it saves after a moment', (tester) async {
      final t = fullTransport();
      await pump(tester, CoachingHome(api: apiWith(t)));
      expect(find.text('Day A – Push'), findsWidgets);
      expect(find.text('Bench press'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Set 2 done'));
      await tester.pump();
      expect(t.of('PUT'), isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(t.of('PUT').single.$3!['entries'], [
        {'exerciseIdx': 0, 'setIdx': 1, 'done': true, 'actualReps': null, 'actualWeightKg': null},
      ]);
      // The rest timer started (90 s). Counting down redraws the rest bar, not the workout.
      final workout = tester.widget(find.text('Bench press'));
      final clock = find.textContaining(RegExp(r'\d:\d\d'));
      double ring() => tester.widgetList<CustomPaint>(find.ancestor(of: clock, matching: find.byType(CustomPaint)))
          .map((p) => p.painter).whereType<RingPainter>().single.progress;
      final before = tester.widget<Text>(clock).data;
      final full = ring();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.widget<Text>(clock).data, isNot(before));
      await tester.pump(const Duration(milliseconds: 300));
      expect(ring(), lessThan(full));
      expect(tester.widget(find.text('Bench press')), same(workout));
      // Skip it.
      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(find.text('Skip'), findsOneWidget); // Sliding out.
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsNothing);
    });

    testWidgets('today: ticks, the finished workout and the end of the rest are felt', (tester) async {
      final felt = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add('${call.arguments}'.split('.').last);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pump(tester, CoachingHome(api: apiWith(fullTransport())));
      await tester.tap(find.bySemanticsLabel('Set 1 done'));
      await tester.pumpAndSettle();
      expect(felt, ['selectionClick']);
      expect(find.byIcon(Icons.emoji_events_outlined), findsNothing);
      for (var i = 0; i < 91; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pumpAndSettle();
      expect(felt, ['selectionClick', 'warningNotification']);
      expect(find.text('Skip'), findsNothing);
      // The last set ends the workout: no rest after it.
      await tester.tap(find.bySemanticsLabel('Set 2 done'));
      await tester.pumpAndSettle();
      expect(felt.skip(2), ['selectionClick', 'successNotification']);
      expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
    });

    testWidgets('today: the rest goes on while the phone is locked, and ends quietly if it ended there', (tester) async {
      final felt = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add('${call.arguments}'.split('.').last);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      var now = DateTime(2026, 12, 10, 18);
      // The clock moves but the ticker does not: what a locked phone does.
      Future<void> lockFor(int seconds) async {
        for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        now = now.add(Duration(seconds: seconds));
        for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await tester.pump();
      }

      await withClock(Clock(() => now), () async {
        await pump(tester, CoachingHome(api: apiWith(fullTransport())));
        await tester.tap(find.bySemanticsLabel('Set 1 done'));
        await tester.pump();
        expect(ScreenAwake.holding, isTrue); // The screen stays on while resting.
        await lockFor(60);
        expect(find.textContaining('0:30'), findsOneWidget);
        await lockFor(60);
        await tester.pumpAndSettle();
        expect(find.text('Skip'), findsNothing);
        expect(ScreenAwake.holding, isFalse);
        expect(felt, ['selectionClick']);
      });
    });

    testWidgets('today: tapping an exercise opens its steps and machine', (tester) async {
      final t = fullTransport();
      t.routes['$base/exercises/reference/bench1'] = {
        'exercise': {
          'name': {'en': 'Bench press'},
          'instructions': {'en': ['Lie on the bench.'], 'ar': []},
          'cues': {'en': ['Elbows at 45°'], 'ar': []},
          'primaryMuscle': 'chest',
          'secondaryMuscles': ['triceps', 'front_delts'],
          'machine': {'name': {'en': 'Flat bench'}, 'imageUrl': null},
        },
      };
      await pump(tester, CoachingHome(api: apiWith(t)));
      await tester.tap(find.text('Bench press'));
      await tester.pumpAndSettle();
      expect(find.text('HOW TO DO IT'), findsOneWidget);
      expect(find.text('Lie on the bench.'), findsOneWidget);
      expect(find.text('Elbows at 45°'), findsOneWidget);
      expect(find.text('Flat bench'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);
      expect(find.textContaining('Triceps'), findsOneWidget);
    });

    testWidgets('today: a tick is saved even when the day changes right after it', (tester) async {
      final t = fullTransport();
      await pump(tester, CoachingHome(api: apiWith(t)));
      await tester.tap(find.bySemanticsLabel('Set 2 done'));
      await tester.pump();
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final put = t.of('PUT').single.$3!;
      expect(put['date'], '2026-12-10');
      expect(put['entries'], hasLength(1));
    });

    testWidgets('today: the old day stays, locked, while another loads', (tester) async {
      final t = SlowDayTransport();
      await pump(tester, CoachingHome(api: apiWith(t)));
      final gate = t.gate = Completer<void>();
      t.routes['$base/today'] = todayJson(date: '2026-12-09');
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(SkeletonList), findsNothing);
      await tester.tap(find.bySemanticsLabel('Set 2 done'), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(t.of('PUT'), isEmpty); // Nothing ticked on the day being left.

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Back to today'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Set 2 done'));
      await tester.pump(const Duration(seconds: 1));
      expect(t.of('PUT').single.$3!['date'], '2026-12-09');
    });

    testWidgets('today: a day that cannot load says so instead of keeping the old one', (tester) async {
      final t = fullTransport();
      await pump(tester, CoachingHome(api: apiWith(t)));
      t.failWith = ApiException(500, 'Server error');
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      expect(find.bySemanticsLabel('Set 2 done'), findsNothing);
    });

    testWidgets('today: rest day offers the plan days', (tester) async {
      final t = fullTransport()..routes['$base/today'] = todayJson(restDay: true);
      await pump(tester, CoachingHome(api: apiWith(t)));
      expect(find.text('Rest day'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Day B – Pull'));
      await tester.pumpAndSettle();
      expect(t.of('GET').last.$3, containsPair('dayKey', 'b'));
    });

    testWidgets('no plan shows why, without content', (tester) async {
      final t = FakeTransport(routes: {
        '$base/today': {'date': '2026-12-10', 'today': '2026-12-10', 'workout': {'available': false, 'reason': 'pt_expired'}, 'nutrition': {'available': false, 'reason': 'none'}},
      });
      await pump(tester, CoachingHome(api: apiWith(t)));
      expect(find.textContaining('PT period ended'), findsOneWidget);
    });

    testWidgets('plan overview, and no Progress tab in Coaching', (tester) async {
      final t = fullTransport();
      await pump(tester, CoachingHome(api: apiWith(t), initialTab: 1));
      expect(find.text('WORKOUT PLAN'), findsOneWidget);
      expect(find.textContaining('PT period ended'), findsOneWidget);
      expect(find.byType(Tab), findsNWidgets(3));
      expect(find.text('My coach'), findsOneWidget);
    });

    testWidgets('my progress screen', (tester) async {
      final t = fullTransport();
      await pump(tester, ProgressScreen(api: apiWith(t)));
      expect(find.text('InBody'), findsOneWidget);
      expect(find.text('2'), findsWidgets); // streak
      expect(find.text('Weight trend'), findsOneWidget);
      // The latest weight shows; tapping the start of the line shows the first one.
      final chart = tester.widget<TrendChart>(find.byType(TrendChart));
      final byDate = [...chart.points]..sort((a, b) => a.at.compareTo(b.at));
      Finder shown(TrendPoint p) =>
          find.descendant(of: find.byType(TrendChart), matching: find.text('${fmtNum(p.value)} kg'));
      expect(shown(byDate.last), findsOneWidget);
      final line = find.descendant(of: find.byType(TrendChart), matching: find.byType(GestureDetector));
      await tester.ensureVisible(line);
      await tester.tapAt(tester.getRect(line).centerLeft + const Offset(5, 0));
      await tester.pump();
      expect(shown(byDate.first), findsOneWidget);
      expect(find.byTooltip('Delete'), findsOneWidget); // only the member's own recent entry
    });

    testWidgets('add measurement needs a weight in range, then posts it', (tester) async {
      final t = fullTransport()..routes['$base/measurements'] = {'id': 'm3', 'weightKg': 78, 'recordedBy': 'member'};
      await pump(tester, AddMeasurementScreen(api: apiWith(t)));
      await tester.scrollUntilVisible(find.text('Save'), 300, scrollable: formList);
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter your weight'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Weight (kg)'), '5');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter a number from 20 to 400'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Weight (kg)'), '78.5');
      await tester.enterText(find.widgetWithText(TextFormField, 'Body fat (%)'), '20');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final post = t.of('POST').single;
      expect(post.$3, containsPair('weightKg', 78.5));
      expect(post.$3, containsPair('bodyFatPct', 20.0));
    });

    testWidgets('a printout over 15 MB is refused before anything is sent', (tester) async {
      final t = fullTransport();
      await pump(
        tester,
        AddMeasurementScreen(
          api: apiWith(t),
          // Only the size is checked first; the bytes are never read.
          pickPrintout: (source) async => _TooBigFile(),
        ),
      );
      expect(find.text('Photo or PDF (up to 40 pages), up to 15 MB'), findsOneWidget);
      await tester.tap(find.text('Choose PDF'));
      await tester.pumpAndSettle();
      expect(find.text('This file is over 15 MB. Choose a smaller one.'), findsOneWidget);
      expect(t.of('FILE'), isEmpty);
      expect(t.of('POST'), isEmpty);
    });

    testWidgets('scanning a printout fills the form, needs a tick, then saves and attaches it', (tester) async {
      final t = fullTransport()
        ..routes['$base/measurements'] = {'id': 'm9', 'weightKg': 82.4, 'recordedBy': 'member'}
        ..routes['$base/measurements/scan'] = {
          'values': {'weightKg': 82.4, 'bodyFatPct': 22.3, 'bmrKcal': 1750, 'proteinKg': 12.4, 'bmi': null},
          'measuredOn': '2026-12-01',
          'found': ['weightKg', 'bodyFatPct', 'bmrKcal', 'proteinKg'],
          'dropped': ['bmi'],
          'unsure': ['bodyFatPct'],
        };
      await pump(
        tester,
        AddMeasurementScreen(api: apiWith(t), pickPrintout: (source) async => XFile.fromData(Uint8List.fromList([1, 2, 3]), path: 'inbody.pdf')),
      );
      await tester.tap(find.text('Choose PDF'));
      await tester.pumpAndSettle();
      expect(t.of('FILE').single.$2, '$base/measurements/scan');
      expect(find.text('82.4'), findsOneWidget);
      expect(find.text('Read from your printout. Check it.'), findsWidgets);
      expect(find.text('Check this one carefully: it was hard to read.'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Body fat (%)'), '21.9'); // the member fixes a misread
      await tester.scrollUntilVisible(find.text("Couldn't read this clearly. Type it from the printout."), 300, scrollable: formList);

      // Not ticked yet: nothing is saved.
      await tester.scrollUntilVisible(find.text('Save'), 300, scrollable: formList);
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(t.of('POST'), isEmpty);
      expect(find.text("Tick the box once you've checked the numbers."), findsOneWidget);

      await tester.tap(find.text('I checked these numbers against my printout'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final post = t.of('POST').single.$3!;
      expect(post, containsPair('weightKg', 82.4));
      expect(post, containsPair('bodyFatPct', 21.9));
      expect(post, containsPair('proteinKg', 12.4));
      expect(post, containsPair('bmrKcal', 1750.0));
      final measuredAt = DateTime.parse(post['measuredAt'] as String).toLocal();
      expect(measuredAt.year, 2026);
      expect(measuredAt.month, 12);
      expect(measuredAt.day, 1);
      expect(t.of('FILE').last.$2, '$base/measurements/m9/scan');
    });

    for (final lang in ['en', 'ar']) {
      testWidgets('coaching fits at 200% text ($lang)', (tester) async {
        final t = fullTransport();
        await pump(tester, CoachingHome(api: apiWith(t)), lang: lang, textScale: 2);
        void noError() {
          final e = tester.takeException();
          expect(e, isNull, reason: e is FlutterError ? e.diagnostics.map((d) => d.toStringDeep()).join('\n') : '$e');
        }

        noError();
        await tester.tap(find.byType(Tab).at(1));
        await tester.pumpAndSettle();
        noError();
      });

      testWidgets('my progress fits at 200% text ($lang)', (tester) async {
        await pump(tester, ProgressScreen(api: apiWith(fullTransport())), lang: lang, textScale: 2);
        final e = tester.takeException();
        expect(e, isNull, reason: e is FlutterError ? e.diagnostics.map((d) => d.toStringDeep()).join('\n') : '$e');
      });
    }
  });

  group('profile', () {
    Future<void> pumpAccount(WidgetTester tester, DemoSession session) async {
      tester.view.physicalSize = const Size(360 * 3, 740 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(demoApp(session, const Scaffold(body: AccountTab())));
      await tester.pumpAndSettle();
    }

    testWidgets('My progress is on the profile page for members when coaching is on', (tester) async {
      await pumpAccount(tester, DemoSession()..appConfig = const AppConfig(modules: AppModules(coaching: true)));
      expect(find.text('InBody'), findsOneWidget);
    });

    testWidgets('no My progress without coaching, or for guests', (tester) async {
      await pumpAccount(tester, DemoSession());
      expect(find.text('InBody'), findsNothing);
      await pumpAccount(tester, DemoSession(guest: true)..appConfig = const AppConfig(viewer: Viewer.guest, modules: AppModules(coaching: true)));
      expect(find.text('InBody'), findsNothing);
    });
  });

  group('shell', () {
    test('a Coaching tab after Home when there is room, members only', () {
      final ids = [for (final t in shellTabsFor(const AppConfig(modules: AppModules(coaching: true)))) t.id];
      expect(ids, ['home', 'coaching', 'packages', 'checkins', 'account']);
      final full = [for (final t in shellTabsFor(const AppConfig(modules: AppModules(catalog: true, booking: true, coaching: true)))) t.id];
      expect(full, isNot(contains('coaching')));
      expect(full.length, 5);
      final guest = [for (final t in shellTabsFor(const AppConfig(viewer: Viewer.guest, modules: AppModules(coaching: true)))) t.id];
      expect(guest, isNot(contains('coaching')));
    });
  });
}

/// A 16 MB "PDF" whose bytes must never be read.
class _TooBigFile extends XFile {
  _TooBigFile() : super('big.pdf');
  @override
  Future<int> length() async => 16 * 1024 * 1024;
  @override
  Future<Uint8List> readAsBytes() => throw StateError('read an oversized file');
}
