import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/core/health_sync.dart';
import 'package:forma_member/core/phone_health.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/health.dart';
import 'package:forma_member/screens/health_screen.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/demo_session.dart';

final _now = DateTime(2026, 12, 21, 10);

class _Phone extends PhoneHealth {
  HealthAccess state = HealthAccess.ready;
  bool allows = true;
  List<HealthDay> days = const [HealthDay(date: '2026-12-21', steps: 8200)];
  final reads = <int>[];
  Future<void>? hold;

  @override
  Future<HealthAccess> access() async => state;
  @override
  Future<bool> request() async => allows;
  @override
  Future<List<HealthDay>> read(int days) async {
    reads.add(days);
    await hold;
    return this.days;
  }
}

class _Session extends DemoSession {
  _Session(ApiClient api, this._phone) : super(api: api);
  final _Phone _phone;
  @override
  HealthSync get health => _sync;
  late final _sync = HealthSync(api, phone: _phone);
}

void main() {
  late _Phone phone;
  late List<http.Request> calls;
  late ApiClient api;
  late HealthSync sync;
  late bool offline;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = _Phone();
    calls = [];
    offline = false;
    api = ApiClient(
      httpClient: MockClient((req) async {
        calls.add(req);
        if (offline) throw http.ClientException('offline');
        final days = req.method == 'PUT' ? (jsonDecode(req.body) as Map)['days'] as List : const [];
        return http.Response(
          jsonEncode({'days': [for (final d in days) {...d as Map, 'syncedAt': _now.toUtc().toIso8601String()}]}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    )..token = 't1';
    sync = HealthSync(api, phone: phone);
  });

  Future<T> at<T>(DateTime when, Future<T> Function() run) => withClock(Clock.fixed(when), run);
  List<String> sent() => [for (final c in calls) c.method];

  group('sync', () {
    test('nothing is read or sent before the member connects, or for another member on the phone', () async {
      await sync.syncIfDue('m1');
      expect(await sync.connect('m1'), isTrue);
      await sync.syncIfDue('m2');
      expect(phone.reads, isEmpty);
      expect(calls, isEmpty);
    });

    test('refusing access does not connect', () async {
      phone.allows = false;
      expect(await sync.connect('m1'), isFalse);
      expect(await sync.isConnected('m1'), isFalse);
    });

    test('first a month, then a week again once half an hour has passed', () async {
      await sync.connect('m1');
      await at(_now, () => sync.syncIfDue('m1'));
      await at(_now.add(const Duration(minutes: 10)), () => sync.syncIfDue('m1'));
      await at(_now.add(const Duration(minutes: 31)), () => sync.syncIfDue('m1'));
      expect(phone.reads, [30, 7]);
      expect(sent(), ['PUT', 'PUT']);
      expect(jsonDecode(calls.first.body), {
        'days': [
          {'date': '2026-12-21', 'steps': 8200},
        ],
      });
    });

    test('a failed save is tried again next time', () async {
      await sync.connect('m1');
      offline = true;
      await at(_now, () => sync.syncIfDue('m1'));
      offline = false;
      await at(_now, () => sync.syncIfDue('m1'));
      expect(phone.reads, [30, 30]);
    });

    test('signing out while the phone is being read sends nothing', () async {
      await sync.connect('m1');
      final hold = Completer<void>();
      phone.hold = hold.future;
      final running = sync.sync('m1');
      await pumpEventQueue();
      api.token = 't2';
      hold.complete();
      expect(await running, isNull);
      expect(calls, isEmpty);
    });

    test('disconnecting waits for a running sync, deletes, and stays connected when offline', () async {
      await sync.connect('m1');
      offline = true;
      await expectLater(sync.disconnect('m1'), throwsA(isA<ApiException>()));
      expect(await sync.isConnected('m1'), isTrue);

      offline = false;
      calls.clear();
      final hold = Completer<void>();
      phone.hold = hold.future;
      unawaited(sync.sync('m1'));
      await pumpEventQueue();
      final gone = sync.disconnect('m1');
      hold.complete();
      await gone;
      expect(sent(), ['DELETE']);
      expect(await sync.isConnected('m1'), isFalse);
    });
  });

  group('sums', () {
    DateTime d(int day, int hour, [int minute = 0]) => DateTime(2026, 12, day, hour, minute);

    test('sleep counts to the day it ends, once when two apps recorded it', () {
      expect(
        sleepByDate([
          (from: d(20, 23), to: d(21, 3), stages: true),
          (from: d(21, 2), to: d(21, 7), stages: true), // Overlaps by an hour.
          (from: d(20, 22, 30), to: d(21, 7, 30), stages: false), // The same night as one session.
          (from: d(20, 14), to: d(20, 15), stages: false), // A nap with no stages.
        ]),
        {'2026-12-20': 60, '2026-12-21': 480},
      );
    });

    test('one workout from two apps is kept once; two in a row are both kept', () {
      HealthWorkout w(int hour, int minute, int minutes) =>
          HealthWorkout(type: 'RUNNING', startAt: d(21, hour, minute), minutes: minutes);
      final kept = withoutDoubles([w(7, 0, 40), w(7, 2, 35), w(7, 40, 20)]);
      expect([for (final k in kept) (k.startAt.minute, k.minutes)], [(40, 20), (0, 40)]);
    });

    test('watch apps by their package or bundle id', () {
      expect(healthSourceName('com.sec.android.app.shealth'), 'Samsung Health');
      expect(healthSourceName('com.apple.health.1A2B'), 'Apple Health');
      expect(healthSourceName('com.unknown.app'), isNull);
    });
  });

  group('screen', () {
    Future<void> show(WidgetTester t, {String lang = 'en', double scale = 1}) async {
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        SessionScope(
          controller: _Session(api, phone),
          child: MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: TenantTheme.build(FormaPalette.forma),
            builder: (c, child) =>
                MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
            home: const HealthScreen(),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    for (final (lang, scale) in [('en', 1.0), ('ar', 1.0), ('en', 2.0), ('ar', 2.0)]) {
      testWidgets('connect, see the numbers, disconnect ($lang, $scale)', (t) async {
        final l = lookupAppLocalizations(Locale(lang));
        phone.days = [
          HealthDay(
            date: '2026-12-21',
            steps: 8200,
            sleepMinutes: 425,
            workouts: [HealthWorkout(type: 'RUNNING', startAt: DateTime(2026, 12, 21, 7), minutes: 32, kcal: 310)],
            sources: const ['Samsung Health'],
          ),
        ];
        await show(t, lang: lang, scale: scale);
        expect(find.text(l.healthPointPrivate), findsOneWidget);
        await t.ensureVisible(find.text(l.healthConnectAction));
        await t.pumpAndSettle();
        await t.tap(find.text(l.healthConnectAction));
        await t.pumpAndSettle();
        expect(find.text('8,200'), findsOneWidget);
        expect(find.text('7:05'), findsOneWidget);
        // No heart rate or calories: a dash, never zero.
        expect(find.text('–'), findsNWidgets(2));
        expect(find.text('0'), findsNothing);
        expect(find.text(l.healthRun), findsOneWidget);
        expect(find.textContaining('Samsung Health'), findsOneWidget);

        await t.scrollUntilVisible(find.text(l.healthDisconnect), 200, scrollable: find.byType(Scrollable).first);
        await t.tap(find.text(l.healthDisconnect));
        await t.pumpAndSettle();
        await t.tap(find.widgetWithText(FilledButton, l.healthDisconnect));
        await t.pumpAndSettle();
        expect(sent(), contains('DELETE'));
        expect(find.text(l.healthConnectTitle), findsOneWidget);
      });
    }

    testWidgets('connected but nothing shared: says what to check, not zeros', (t) async {
      phone.days = const [];
      await show(t);
      await t.tap(find.text('Connect'));
      await t.pumpAndSettle();
      expect(find.textContaining('No health data yet'), findsOneWidget);
    });

    testWidgets('while the phone is first read, it does not say there is no data', (t) async {
      final hold = Completer<void>();
      phone.hold = hold.future;
      await show(t);
      await t.tap(find.text('Connect'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(phone.reads, isNotEmpty);
      expect(find.textContaining('No health data yet'), findsNothing);
      expect(find.byType(SkeletonList), findsOneWidget);
      hold.complete();
      await t.pumpAndSettle();
      expect(find.text('8,200'), findsOneWidget);
    });

    testWidgets('back from installing Health Connect: Connect is offered without a refresh', (t) async {
      phone.state = HealthAccess.needsApp;
      await show(t);
      expect(find.text('Get Health Connect'), findsOneWidget);
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      phone.state = HealthAccess.notAllowed;
      for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pumpAndSettle();
      expect(find.text('Connect'), findsOneWidget);
    });

    testWidgets('no Health Connect app, or a phone without it', (t) async {
      phone.state = HealthAccess.needsApp;
      await show(t);
      expect(find.text('Get Health Connect'), findsOneWidget);
      phone.state = HealthAccess.unavailable;
      await t.pumpWidget(const SizedBox());
      await show(t);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
