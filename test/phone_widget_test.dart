import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/core/phone_widget.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/coaching.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Monday 21 Dec 2026; its week started Saturday 19 Dec.
final _now = DateTime(2026, 12, 21, 10);

MyBooking _booking(String id, DateTime start, {String status = 'reserved'}) => MyBooking(
  id: id,
  slotId: id,
  name: id,
  startAt: start,
  endAt: start.add(const Duration(hours: 1)),
  status: status,
  coveredBy: 'package',
);

const _on = AppConfig(modules: AppModules(booking: true));

const _coaching = AppConfig(modules: AppModules(coaching: true));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  Map<String, dynamic> data({AppConfig config = _on, String lang = 'en', MemberProfile? profile, List<MyBooking>? bookings, List<DateTime>? visits, CoachingToday? workout}) =>
      withClock(
        Clock.fixed(_now),
        () => PhoneWidget.data(
          gym: 'Mind Gym',
          config: config,
          palette: FormaPalette.forma,
          lang: lang,
          profile: profile,
          bookings: bookings,
          visits: visits,
          workout: workout,
        ),
      ).map((k, v) => MapEntry(k, jsonDecode(v)));

  test('coming classes in order, each with its end; past and cancelled ones are left out', () {
    final d = data(
      bookings: [
        _booking('Later', DateTime(2026, 12, 23, 18, 30)),
        _booking('Past', DateTime(2026, 12, 20, 18)),
        _booking('Off', DateTime(2026, 12, 21, 12), status: 'cancelled'),
        _booking('Running', DateTime(2026, 12, 21, 9, 30)),
      ],
    );
    expect([for (final c in d['classes']) c['name']], ['Running', 'Later']);
    expect(d['classes'][1]['when'], 'Wed 23 Dec · 6:30 PM');
    expect(d['classes'][1]['until'], DateTime(2026, 12, 23, 19, 30).millisecondsSinceEpoch);
  });

  test('the streak carries the day it breaks: the end of the week after the last visit', () {
    final d = data(visits: [DateTime(2026, 12, 15, 18), DateTime(2026, 12, 8, 18)]);
    expect(d['streak']['text'], '2 Weeks in a row');
    expect(d['streak']['until'], DateTime(2026, 12, 26).millisecondsSinceEpoch);
    expect(data(visits: [DateTime(2026, 12, 8)])['streak'], isEmpty); // Already broken.
  });

  test('what is not loaded yet is left out, so the widget keeps its last answer', () {
    expect(data(config: _coaching).keys, ['look', 'classes', 'actions']);
    expect(data().keys, ['look', 'workout', 'actions']); // Coaching is off, which is known.
  });

  test('booking off, progress off or a guest: that part is emptied', () {
    final bookings = [_booking('Yoga', DateTime(2026, 12, 22))];
    final visits = [_now];
    final none = data(config: const AppConfig(progress: false), bookings: bookings, visits: visits);
    final guest = data(config: AppConfig(viewer: Viewer.guest, modules: _on.modules), bookings: bookings, visits: visits);
    for (final d in [none, guest]) {
      expect(d['classes'], isEmpty);
      expect(d['streak'], isEmpty);
      expect([d['look']['emptyTitle'], d['look']['startStreak']], ['', '']);
    }
  });

  test('Arabic: right to left, Latin digits', () {
    final d = data(lang: 'ar', bookings: [_booking('Yoga', DateTime(2026, 12, 22, 18))]);
    expect(d['look']['rtl'], isTrue);
    expect(d['classes'][0]['when'], contains('6:00'));
  });

  MemberProfile profile({String? code = '1042', Map<String, dynamic>? sub}) =>
      MemberProfile.fromJson({'member': {'id': 'm', 'name': 'Sara', 'checkInCode': code}, 'currentSubscription': sub});

  test('the pass holds the same QR as the app; no code says so instead', () {
    final pass = data(profile: profile())['pass'];
    final qr = QrImage(QrCode.fromData(data: '1042', errorCorrectLevel: QrErrorCorrectLevel.L));
    final rows = List<String>.from(pass['rows'] as List);
    expect(rows, hasLength(qr.moduleCount));
    for (var y = 0; y < rows.length; y++) {
      expect(rows[y], hasLength(rows.length));
      for (var x = 0; x < rows.length; x++) {
        expect(rows[y][x] == '1', qr.isDark(y, x));
      }
    }
    expect(pass['code'], '#1042');
    expect(data(profile: profile(code: null))['pass'], {'empty': 'No member ID yet'});
  });

  test('this month counts to the goal and ends with the month; unlimited check-ins have no goal', () {
    final visits = [DateTime(2026, 12, 20), DateTime(2026, 12, 3), DateTime(2026, 11, 30)];
    final month = data(visits: visits)['month'];
    expect([month['count'], month['goal']], [2, 12]);
    expect(month['until'], DateTime(2027).millisecondsSinceEpoch);
    expect(data(visits: visits, profile: profile(sub: {'status': 'active'}))['month']['goal'], 0);
    expect(data(visits: visits, config: const AppConfig(progress: false))['month']['empty'], 'Not available at your gym.');
  });

  test('the package: sessions and days as on Home, a coming one only its start, none says so', () {
    final sub = {
      'packageName': 'Gold',
      'status': 'active',
      'startDate': '2026-12-01T00:00:00',
      'endDate': '2027-01-12T00:00:00',
      'sessionLimit': 12,
      'sessionsLeft': 5,
    };
    final p = data(profile: profile(sub: sub))['package'];
    expect([p['name'], p['left'], p['limit'], p['detail']], ['Gold', 5, 12, 'Ends 12 Jan 2027']);
    expect(p['end'], DateTime(2027, 1, 12).millisecondsSinceEpoch);
    final coming = data(profile: profile(sub: {...sub, 'status': 'upcoming'}))['package'];
    expect(coming['detail'], 'Starts 1 Dec 2026');
    expect(coming.containsKey('end'), isFalse);
    final unlimited = data(profile: profile(sub: {...sub, 'sessionLimit': null}))['package'];
    expect(unlimited.containsKey('limit'), isFalse);
    expect(data(profile: profile())['package']['empty'], startsWith('No active package'));
  });

  group('workout', () {
    CoachingToday today({Object? day, Map<String, dynamic> plan = const {'id': 'p'}, List entries = const []}) => CoachingToday.fromJson({
      'date': '2026-12-21',
      'today': '2026-12-21',
      'workout': {
        'available': true,
        'plan': plan,
        'day': day,
        'days': [
          {'key': 'b', 'name': 'Legs', 'weekdays': [3], 'exerciseCount': 5, 'setCount': 15},
        ],
        'log': {'entries': entries},
      },
    });
    final push = {
      'key': 'a',
      'name': 'Push',
      'exercises': [
        {'name': {'en': 'Bench'}, 'sets': [{'reps': 8}, {'reps': 8}]},
      ],
    };

    test('today with its ticks, then the planned days, each until its midnight', () {
      final days = data(
        config: _coaching,
        workout: today(day: push, entries: [{'exerciseIdx': 0, 'setIdx': 1, 'done': true}]),
      )['workout']['days'] as List;
      expect(days, hasLength(7));
      expect(days[0], {'name': 'Push', 'detail': '1 exercise', 'done': 1, 'total': 2, 'day': 'M', 'rest': false, 'until': DateTime(2026, 12, 22).millisecondsSinceEpoch});
      expect(data(config: _coaching, lang: 'ar', workout: today(day: push))['workout']['days'][0]['day'], 'ن');
      expect([days[1]['name'], days[1]['total']], ['Rest day', 0]);
      expect([days[2]['name'], days[2]['detail'], days[2]['total']], ['Legs', '5 exercises', 15]); // Wednesday
    });

    test('all sets done says so; days after the plan ends are left out', () {
      final days = data(
        config: _coaching,
        workout: today(day: push, plan: {'id': 'p', 'endDate': '2026-12-22'}, entries: [for (final s in [0, 1]) {'exerciseIdx': 0, 'setIdx': s, 'done': true}]),
      )['workout']['days'] as List;
      expect(days[0]['detail'], 'Workout complete. Well done!');
      expect(days, hasLength(2));
    });

    test('no plan gives the reason; coaching off empties it', () {
      final none = CoachingToday.fromJson({'date': '2026-12-21', 'workout': {'available': false, 'reason': 'pt_expired'}});
      expect(data(config: _coaching, workout: none)['workout']['empty'], startsWith('Your PT period ended'));
      expect(data(workout: today(day: push))['workout']['empty'], 'Not available at your gym.');
    });
  });

  test('quick buttons: only what this person can open here', () {
    List<Object?> sections(AppConfig c, {String lang = 'en'}) => [for (final i in data(config: c, lang: lang)['actions']['items'] ?? []) i['section']];
    const all = AppConfig(modules: AppModules(catalog: true, booking: true, coaching: true));
    expect(sections(all), ['qr', 'scan', 'schedule', 'workout']);
    for (final s in sections(all)) {
      expect(canOpenSection(all, '$s'), isTrue);
    }
    expect(sections(_on), ['qr', 'scan']);
    expect(data(config: const AppConfig(viewer: Viewer.guest))['actions']['empty'], isNotEmpty);
    expect(data(config: all)['actions']['items'][2]['label'], 'Book');
    expect(data(config: _on, profile: profile(code: null))['actions']['items'], hasLength(1)); // No code, no QR button.
  });

  group('session', () {
    late List<MethodCall> calls;
    late SessionController session;
    late Future<http.Response> Function() bookings;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('forma/phone_widget'),
        (call) async {
          calls.add(call);
          return null;
        },
      );
      bookings = () async => http.Response('{"upcoming":[]}', 200);
      final client = MockClient((r) => r.url.path.endsWith('/bookings') ? bookings() : Future.value(http.Response('{}', 200)));
      session = SessionController(api: ApiClient(httpClient: client, baseUrl: 'https://x.test/api'))
        ..status = SessionStatus.signedIn
        ..appConfig = _on;
      session.api.token = 't';
    });

    test('loading the bookings updates the widget; signing out clears it', () async {
      await session.myBookings();
      expect(calls.last.method, 'save');
      await session.logout();
      expect(calls.last.method, 'clear');
    });

    test('bookings that arrive after signing out do not put the member back', () async {
      bookings = () async {
        await session.logout();
        return http.Response('{"upcoming":[]}', 200);
      };
      await session.myBookings();
      expect(calls.map((c) => c.method), ['clear']);
    });
  });
}
