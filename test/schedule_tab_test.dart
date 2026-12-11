import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/screens/schedule_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';

DateTime _at(int dayOffset, int hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + dayOffset, hour);
}

Map<String, dynamic> _slot(String id, String name, DateTime start,
        {int seats = 5, Map<String, dynamic>? booking, String? bookable = 'package', Map<String, dynamic> extra = const {}}) =>
    {
      'id': id,
      'name': name,
      'location': {'id': 'l1', 'name': 'Maadi'},
      'coaches': ['Salma'],
      'startAt': start.toUtc().toIso8601String(),
      'endAt': start.add(const Duration(minutes: 60)).toUtc().toIso8601String(),
      'capacity': 10,
      'seatsLeft': seats,
      'booking': ?booking,
      'bookable': bookable,
      ...extra,
    };

class _Session extends SessionController {
  _Session(this.slots, {this.fail = false});
  final List<Map<String, dynamic>> slots;
  final bool fail;
  final booked = <String>[];
  final joined = <String>[];
  final left = <String>[];

  @override
  Future<void> joinWaitlist(String slotId) async => joined.add(slotId);

  @override
  Future<void> leaveWaitlist(String slotId) async => left.add(slotId);

  @override
  Future<Schedule> catalogSchedule({String? branchId}) async {
    if (fail) throw Exception('offline');
    return Schedule.fromJson({'enabled': true, 'days': 7, 'slots': slots});
  }

  @override
  Future<MyBooking> bookSlot(String slotId, {String? paymentMode}) async {
    booked.add(slotId);
    return MyBooking.fromJson({'id': 'b1', 'slotId': slotId, 'name': 'Spinning', 'status': 'confirmed'});
  }
}

Widget _app(SessionController session, {String lang = 'en'}) => SessionScope(
      controller: session,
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
        home: const Scaffold(body: ScheduleTab()),
      ),
    );

_Session _session(List<Map<String, dynamic>> slots, {bool fail = false}) => _Session(slots, fail: fail)
  ..status = SessionStatus.signedIn
  ..appConfig = const AppConfig(modules: AppModules(catalog: true, booking: true));

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('day strip opens on the first day with classes ($lang)', (t) async {
      final session = _session([
        _slot('s1', 'Spinning', _at(1, 18)),
        _slot('s2', 'Yoga', _at(3, 9)),
      ]);
      await t.pumpWidget(_app(session, lang: lang));
      await t.pumpAndSettle();

      expect(find.text('Spinning'), findsOneWidget);
      expect(find.text('Yoga'), findsNothing);
      await t.tap(find.text('${_at(3, 9).day}'));
      await t.pumpAndSettle();
      expect(find.text('Yoga'), findsOneWidget);
      expect(find.text('Spinning'), findsNothing);
    });
  }

  testWidgets('a day without classes says so', (t) async {
    final session = _session([_slot('s1', 'Spinning', _at(2, 18))]);
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();
    await t.tap(find.text('${_at(0, 0).day}'));
    await t.pumpAndSettle();
    expect(find.text('No classes on this day.'), findsOneWidget);
  });

  testWidgets('rows show Book, Booked and Full', (t) async {
    final session = _session([
      _slot('s1', 'Spinning', _at(1, 7)),
      _slot('s2', 'Yoga', _at(1, 9), booking: {'id': 'b9', 'status': 'confirmed'}),
      _slot('s3', 'HIIT', _at(1, 11), seats: 0, bookable: null),
    ]);
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Book'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, 'Booked'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, 'Full'), findsOneWidget);
    expect(find.text('Cancel booking'), findsOneWidget);

    await t.tap(find.widgetWithText(FilledButton, 'Book'));
    await t.pumpAndSettle();
    await t.tap(find.text('Book it'));
    await t.pumpAndSettle();
    expect(session.booked, ['s1']);
  });

  testWidgets('full classes offer the waitlist, a place in line, and a held spot to claim', (t) async {
    final held = DateTime.now().add(const Duration(minutes: 20));
    final session = _session([
      _slot('s1', 'Spinning', _at(1, 7), seats: 0, bookable: null, extra: {'waitlistJoinable': true, 'waitlistCount': 3}),
      _slot('s2', 'Yoga', _at(1, 9), seats: 0, bookable: null, extra: {'waitlistStatus': 'WAITING', 'waitlistPosition': 2}),
      _slot('s3', 'HIIT', _at(1, 11), seats: 0, extra: {
        'waitlistStatus': 'NOTIFIED',
        'reservationExpiresAt': held.toUtc().toIso8601String(),
      }),
    ]);
    await t.pumpWidget(_app(session));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));

    expect(find.widgetWithText(OutlinedButton, 'Join waitlist'), findsOneWidget);
    expect(find.textContaining('3 waiting'), findsOneWidget);
    expect(find.widgetWithText(StatusChip, '#2 on waitlist'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Claim spot'), findsOneWidget);
    expect(find.textContaining('Held for you · '), findsOneWidget);
    expect(find.text('Leave waitlist'), findsNWidgets(2));

    await t.tap(find.widgetWithText(OutlinedButton, 'Join waitlist'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Join waitlist').last);
    await t.pump(const Duration(milliseconds: 500));
    expect(session.joined, ['s1']);

    await t.tap(find.widgetWithText(FilledButton, 'Claim spot'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Book it'));
    await t.pump(const Duration(milliseconds: 500));
    expect(session.booked, ['s3']);
  });

  testWidgets('a failed load offers to try again', (t) async {
    final session = _session(const [], fail: true);
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();
    expect(find.text('Could not load the class schedule. Pull to try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
