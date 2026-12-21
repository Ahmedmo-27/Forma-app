import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/models/occupancy.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/forma_roles.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/widgets/gym_busyness_card.dart';

class _FakeSession extends SessionController {
  _FakeSession({this.failProfile = false, this.bookings, this.busyness});
  final bool failProfile;
  MyBookings? bookings;
  final GymOccupancy? busyness;
  int profileCalls = 0;
  int busynessCalls = 0;
  bool failBookings = false;

  @override
  Future<MemberProfile> refreshProfile() async {
    profileCalls++;
    if (failProfile) throw Exception('offline');
    return profile!;
  }

  @override
  Future<MyBookings> myBookings() async {
    if (failBookings) throw Exception('offline');
    return bookings ?? const MyBookings();
  }

  @override
  Future<GymOccupancy> occupancy() async {
    busynessCalls++;
    return busyness ?? const GymOccupancy(branches: []);
  }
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

Widget _app(SessionController session, {String lang = 'en', Brightness brightness = Brightness.light, Widget home = const HomeTab()}) => SessionScope(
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
        home: Scaffold(body: home),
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

  testWidgets('coming back to Home shows what was booked meanwhile; its timer rests while hidden', (t) async {
    MyBookings booked(String name, DateTime start) => MyBookings.fromJson({
      'upcoming': [
        {
          'id': name, 'slotId': name, 'name': name, 'status': 'confirmed', 'coveredBy': 'package',
          'startAt': start.toIso8601String(), 'endAt': start.add(const Duration(minutes: 60)).toIso8601String(),
        },
      ],
    });
    final now = DateTime.now();
    final session = _FakeSession()
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(modules: AppModules(booking: true))
      ..profile = _profile();
    final tab = ValueNotifier(0);
    addTearDown(tab.dispose);
    await t.pumpWidget(_app(
      session,
      home: ValueListenableBuilder(
        valueListenable: tab,
        builder: (_, i, _) => IndexedStack(index: i, children: const [HomeTab(), SizedBox()]),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('NEXT CLASS'), findsNothing);

    Future<void> awayAndBack() async {
      tab.value = 1;
      await t.pumpAndSettle();
      final calls = session.busynessCalls;
      await t.pump(const Duration(minutes: 5));
      expect(session.busynessCalls, calls);
      tab.value = 0;
      await t.pumpAndSettle();
    }

    session.bookings = booked('Spinning', now.add(const Duration(days: 1)));
    await awayAndBack();
    expect(find.text('Spinning'), findsOneWidget);
    // No connection: the last answer stays.
    session.failBookings = true;
    await awayAndBack();
    expect(find.text('Spinning'), findsOneWidget);
    // Over already.
    session
      ..failBookings = false
      ..bookings = booked('Yoga', now.subtract(const Duration(hours: 3)));
    await awayAndBack();
    expect(find.text('NEXT CLASS'), findsNothing);
  });

  group('the next class', () {
    MyBookings booked(Duration until, {String? image}) {
      final start = DateTime.now().add(until);
      return MyBookings.fromJson({
        'upcoming': [
          {
            'id': 'b1', 'slotId': 's1', 'name': 'Functional strength & conditioning', 'status': 'reserved', 'coveredBy': 'drop_in',
            'startAt': start.toIso8601String(), 'endAt': start.add(const Duration(minutes: 60)).toIso8601String(),
            'image': image,
          },
        ],
      });
    }

    _FakeSession session(MyBookings b) => _FakeSession(bookings: b)
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(modules: AppModules(booking: true))
      ..profile = _profile();

    // A little under the minute: some seconds pass before the card is drawn.
    const slack = Duration(seconds: 20);
    for (final (until, label) in [
      (const Duration(minutes: 45), 'Starts in 45 min'),
      (const Duration(hours: 2), 'Starts in 2h'),
      (const Duration(hours: 2, minutes: 15), 'Starts in 2h 15m'),
      (const Duration(minutes: -10), 'On now'),
      (const Duration(days: 2), null),
    ]) {
      testWidgets('says "$label" $until before', (t) async {
        await t.pumpWidget(_app(session(booked(until - slack))));
        await t.pumpAndSettle();
        expect(find.text('Functional strength & conditioning'), findsOneWidget);
        expect(find.byType(AppImage), findsNothing);
        expect(label == null ? find.textContaining('Starts in') : find.text(label), label == null ? findsNothing : findsOneWidget);
      });
    }

    testWidgets('shows the class photo, and keeps the link while it is the same picture', (t) async {
      final s = session(booked(const Duration(hours: 3), image: 'https://x/a.jpg?sig=1'));
      final tab = ValueNotifier(0);
      addTearDown(tab.dispose);
      await t.pumpWidget(_app(
        s,
        home: ValueListenableBuilder(
          valueListenable: tab,
          builder: (_, i, _) => IndexedStack(index: i, children: const [HomeTab(), SizedBox()]),
        ),
      ));
      await t.pumpAndSettle();
      Future<String> urlAfter(String image) async {
        s.bookings = booked(const Duration(hours: 3), image: image);
        tab.value = 1;
        await t.pumpAndSettle();
        tab.value = 0;
        await t.pumpAndSettle();
        return t.widget<AppImage>(find.byType(AppImage)).url;
      }

      expect(await urlAfter('https://x/a.jpg?sig=2'), 'https://x/a.jpg?sig=1');
      expect(await urlAfter('https://x/b.jpg?sig=3'), 'https://x/b.jpg?sig=3');
    });

    for (final lang in ['en', 'ar']) {
      testWidgets('the photo card fits 200% text on a small phone ($lang)', (t) async {
        t.view.physicalSize = const Size(360 * 3, 740 * 3);
        t.view.devicePixelRatio = 3;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(_app(session(booked(const Duration(hours: 3), image: 'https://x/a.jpg')), lang: lang));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(find.byType(AppImage), 300, scrollable: find.byType(Scrollable).first);
        expect(t.takeException(), isNull);
      });
    }
  });

  group('the button to the Shop', () {
    Map<String, dynamic> sub({int days = 30, int left = 12, String status = 'active'}) => {
      'id': 's1', 'packageName': 'Pro', 'status': status, 'sessionLimit': 20, 'sessionsLeft': left,
      'endDate': DateTime.now().add(Duration(days: days, hours: -1)).toIso8601String(),
    };
    final cases = <(String, Map<String, dynamic>?, List<Object>, Map<String, dynamic>, bool, String?)>[
      ('no package', null, [], {}, true, 'Browse packages'),
      ('plenty left', sub(), [], {}, true, null),
      ('7 days left', sub(days: 7), [], {}, true, 'Renew package'),
      ('8 days left', sub(days: 8), [], {}, true, null),
      ('2 sessions left', sub(left: 2), [], {}, true, 'Renew package'),
      ('3 sessions left', sub(left: 3), [], {}, true, null),
      ('next package waiting', sub(days: 2), [sub(status: 'upcoming')], {}, true, null),
      ('frozen', sub(days: 2), [], {'freeze': {'endDate': null}}, true, null),
      ('on hold', null, [], {'blocked': true}, true, null),
      ('gym without a Shop', null, [], {}, false, null),
    ];
    for (final (name, current, subs, member, shop, label) in cases) {
      testWidgets('$name → ${label ?? 'none'}', (t) async {
        final session = _FakeSession()
          ..status = SessionStatus.signedIn
          ..profile = MemberProfile.fromJson({
            'member': {'id': 'm1', 'name': 'Ahmed', 'checkInCode': '1042', ...member},
            'currentSubscription': current,
            'subscriptions': subs,
          });
        String? opened;
        await t.pumpWidget(_app(
          session,
          home: ShellNavigator(tabIds: ['home', if (shop) 'shop'], select: (id) => opened = id, child: const HomeTab()),
        ));
        await t.pumpAndSettle();
        if (label == null) {
          expect(find.byType(FilledButton), findsNothing);
          return;
        }
        await t.tap(find.widgetWithText(FilledButton, label));
        expect(opened, 'shop');
      });
    }
  });

  testWidgets('no busyness card when the gym has not switched it on', (t) async {
    final session = _FakeSession()
      ..status = SessionStatus.signedIn
      ..profile = _profile();
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();
    expect(find.byType(GymBusynessCard), findsNothing);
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
      // The circle, without a tap.
      expect(find.text('70%'), findsOneWidget);
      expect(find.text(l10n.busyNowWithCount(42)), findsOneWidget);
      expect(find.textContaining('9:00'), findsOneWidget); // Peak hours until.
      expect(find.text('Nasr City'), findsWidgets);

      // Switching branch shows that branch's level; it has no headcount.
      await t.ensureVisible(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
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
