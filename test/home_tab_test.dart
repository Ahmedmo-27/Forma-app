import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/models/occupancy.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/forma_roles.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';

class _FakeSession extends SessionController {
  _FakeSession({this.failProfile = false, this.bookings, this.busyness});
  final bool failProfile;
  final MyBookings? bookings;
  final GymOccupancy? busyness;
  int profileCalls = 0;

  @override
  Future<MemberProfile> refreshProfile() async {
    profileCalls++;
    if (failProfile) throw Exception('offline');
    return profile!;
  }

  @override
  Future<MyBookings> myBookings() async => bookings ?? const MyBookings();

  @override
  Future<GymOccupancy> occupancy() async => busyness ?? const GymOccupancy(branches: []);
}

MemberProfile _profile() {
  final now = DateTime.now();
  return MemberProfile.fromJson({
    'member': {
      'id': 'm1', 'name': 'Ahmed Mostafa', 'memberId': 1042, 'checkInCode': '1042', 'branch': 'Nasr City',
      'pt': {'total': 10, 'used': 6, 'left': 4, 'expiresAt': now.add(const Duration(days: 50)).toIso8601String()},
    },
    'currentSubscription': {
      'id': 's1', 'packageName': 'Pro 3 months', 'status': 'active', 'accessType': 'sessions',
      'startDate': now.subtract(const Duration(days: 72)).toIso8601String(),
      'endDate': now.add(const Duration(days: 18, hours: 2)).toIso8601String(),
      'sessionLimit': 20, 'sessionsUsed': 8, 'sessionsLeft': 12,
    },
    'subscriptions': [],
  });
}

Widget _app(SessionController session, {String lang = 'en', Brightness brightness = Brightness.light}) => SessionScope(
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
        theme: TenantTheme.build(FormaPalette.forma, brightness: brightness),
        home: const Scaffold(body: HomeTab()),
      ),
    );

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('brand block shows the package scoreboard and the pass ($lang)', (t) async {
      final session = _FakeSession()
        ..status = SessionStatus.signedIn
        ..profile = _profile();
      await t.pumpWidget(_app(session, lang: lang));
      await t.pumpAndSettle();

      expect(find.byType(Stat), findsNWidgets(3)); // sessions, days, PT
      expect(find.text('12/20'), findsOneWidget);
      expect(find.text('${session.profile!.currentSubscription!.daysLeft}'), findsOneWidget);
      final bar = t.widget<SegmentedBar>(find.byType(SegmentedBar));
      expect((bar.total, bar.filled, bar.onBrand), (20, 12, true));
      expect(find.text('#1042'), findsOneWidget);
      expect(find.byType(SubscriptionStatusChip), findsOneWidget);
    });
  }

  testWidgets('tapping the QR opens it full screen on white', (t) async {
    final session = _FakeSession()
      ..status = SessionStatus.signedIn
      ..profile = _profile();
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();

    await t.tap(find.byType(QrImageView));
    await t.pumpAndSettle();
    final scaffold = t.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, Colors.white);
    expect(find.text('#1042'), findsOneWidget); // only the full-screen one is visible
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(find.byType(SegmentedBar), findsOneWidget);
  });

  testWidgets('in dark mode the full-screen QR close button is still dark on white', (t) async {
    final session = _FakeSession()
      ..status = SessionStatus.signedIn
      ..profile = _profile();
    await t.pumpWidget(_app(session, brightness: Brightness.dark));
    await t.pumpAndSettle();
    await t.tap(find.byType(QrImageView));
    await t.pumpAndSettle();

    final close = find.widgetWithIcon(IconButton, Icons.close);
    final bar = FormaRoles.of(t.element(close)).bar;
    expect(t.widget<IconButton>(close).style!.backgroundColor!.resolve({}), bar);
    expect(bar.computeLuminance(), lessThan(.1));
    expect(t.getSize(close).width, greaterThanOrEqualTo(48));
  });

  testWidgets('a failed load shows an alert with retry, not the raw error', (t) async {
    final session = _FakeSession(failProfile: true)..status = SessionStatus.signedIn;
    await t.pumpWidget(_app(session));
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);

    await t.drag(find.byType(ListView), const Offset(0, 300));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Could not load your membership.'), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);

    final before = session.profileCalls;
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(session.profileCalls, before + 1);
  });

  testWidgets('the next booked class shows when booking is on', (t) async {
    final start = DateTime.now().add(const Duration(days: 1));
    final session = _FakeSession(
      bookings: MyBookings.fromJson({
        'upcoming': [
          {
            'id': 'b1', 'slotId': 's1', 'name': 'Spinning', 'status': 'confirmed', 'coveredBy': 'package',
            'startAt': start.toIso8601String(), 'endAt': start.add(const Duration(minutes: 60)).toIso8601String(),
          },
        ],
      }),
    )
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(modules: AppModules(booking: true))
      ..profile = _profile();
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();

    expect(find.text('NEXT CLASS'), findsOneWidget);
    expect(find.text('Spinning'), findsOneWidget);
    expect(find.text('60 min'), findsOneWidget);
    expect(find.text('Booked'), findsOneWidget);
  });

  testWidgets('no busyness card when the gym has not switched it on', (t) async {
    final session = _FakeSession()
      ..status = SessionStatus.signedIn
      ..profile = _profile();
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();
    expect(find.text('HOW BUSY IS THE GYM'), findsNothing);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('busyness card shows the level, headcount and peak hours ($lang)', (t) async {
      final session = _FakeSession(
        busyness: GymOccupancy.fromJson({
          'defaultLocationId': 'l2',
          'branches': [
            {'locationId': 'l1', 'name': 'Maadi', 'level': 'quiet', 'isPeakNow': false, 'today': []},
            {
              'locationId': 'l2', 'name': 'Nasr City', 'level': 'busy', 'count': 42, 'percent': 70, 'isPeakNow': true,
              'currentPeak': {'start': '17:00', 'end': '21:00'},
              'today': [{'start': '17:00', 'end': '21:00'}],
            },
          ],
        }),
      )
        ..status = SessionStatus.signedIn
        ..profile = _profile();
      await t.pumpWidget(_app(session, lang: lang));
      await t.pumpAndSettle();

      final l10n = AppLocalizations.of(t.element(find.byType(HomeTab)));
      expect(find.text(l10n.gymBusynessTitle.toUpperCase()), findsOneWidget);
      expect(find.text(l10n.busyBusy), findsOneWidget);
      expect(find.text(l10n.busyNowWithCount(42)), findsOneWidget);
      expect(find.text(l10n.capacityNow(70)), findsOneWidget);
      expect(find.text(l10n.peakNowChip), findsOneWidget);
      expect(find.text('Nasr City'), findsWidgets);

      // Switching branch shows that branch's level; it has no headcount.
      await t.tap(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
      await t.tap(find.text('Maadi').last);
      await t.pumpAndSettle();
      expect(find.text(l10n.busyQuiet), findsOneWidget);
      expect(find.text(l10n.busyNowHint), findsOneWidget);
      expect(find.text(l10n.noPeakToday), findsOneWidget);
    });
  }
}
