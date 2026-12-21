import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/main.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/occupancy.dart';
import 'package:forma_member/screens/attendance_tab.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/screens/login_screen.dart';
import 'package:forma_member/screens/my_actions_tabs.dart';
import 'package:forma_member/screens/schedule_tab.dart';
import 'package:forma_member/state/package_pager.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/widgets/gym_busyness_card.dart';
import 'package:forma_member/widgets/progress_card.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'support/demo_session.dart';

final _quiet = GymOccupancy.fromJson({
  'defaultLocationId': 'a',
  'branches': [
    {'locationId': 'a', 'name': 'Maadi', 'level': 'quiet', 'percent': 20},
  ],
});

/// Answers when the test says so.
class _SlowSession extends DemoSession {
  final occupancyGate = Completer<GymOccupancy>();
  final branchGates = <String?, Completer<void>>{};
  bool failAttendance = false;
  Completer<void>? bookGate;
  bool booked = false;
  bool cancelled = false;

  @override
  Future<MyBooking> bookSlot(String slotId, {String? paymentMode}) async {
    await bookGate?.future;
    booked = true;
    return MyBooking.fromJson({'id': 'b1', 'slotId': slotId, 'name': 'Class', 'status': 'confirmed'});
  }

  @override
  Future<void> cancelBooking(String id) async => cancelled = true;

  @override
  Future<MyBookings> myBookings() async {
    Map<String, dynamic> b(String id, String name, int days, String status) => {
      'id': id,
      'slotId': id,
      'name': name,
      'status': status,
      'startAt': DateTime.now().add(Duration(days: days)).toUtc().toIso8601String(),
      'endAt': DateTime.now().add(Duration(days: days, hours: 1)).toUtc().toIso8601String(),
    };
    return MyBookings.fromJson({
      'upcoming': [if (!cancelled) b('b1', 'Spinning', 1, 'confirmed'), b('b2', 'Yoga', 2, 'confirmed')],
      'past': [if (cancelled) b('b1', 'Spinning', 1, 'cancelled')],
    });
  }

  @override
  Future<GymOccupancy> occupancy() => occupancyGate.future;

  @override
  Future<Schedule> catalogSchedule({String? branchId}) async {
    await branchGates[branchId]?.future;
    final at = DateTime.now().add(const Duration(days: 1));
    return Schedule.fromJson({
      'enabled': true,
      'days': 7,
      'locations': [
        {'id': 'a', 'name': 'Maadi'},
        {'id': 'b', 'name': 'Zayed'},
      ],
      'slots': [
        {
          'id': 's-$branchId',
          'name': 'Class at ${branchId ?? 'all'}',
          'startAt': at.toUtc().toIso8601String(),
          'endAt': at.add(const Duration(hours: 1)).toUtc().toIso8601String(),
          'capacity': 10,
          'seatsLeft': 5,
          'bookable': 'package',
          if (booked) 'booking': {'id': 'b1', 'status': 'confirmed'},
        },
      ],
    });
  }

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) {
    if (failAttendance) throw Exception('offline');
    return super.attendance(page: page, limit: limit);
  }
}

/// Phase E (design-system/UI_PLAN.md): the causes of stutter and jumps stay fixed.
void main() {
  test('the same colours give the same theme, so a refresh does not animate the app', () {
    // Parsed twice, as a profile refresh does.
    FormaPalette gym(String primary) => FormaPalette.fromTenant({'primary': primary});
    expect(TenantTheme.build(gym('#0F766E')), same(TenantTheme.build(gym('#0F766E'))));
    expect(TenantTheme.build(gym('#0F766E')), isNot(same(TenantTheme.build(gym('#B91C1C')))));
    expect(
      TenantTheme.build(gym('#0F766E')),
      isNot(same(TenantTheme.build(gym('#0F766E'), brightness: Brightness.dark))),
    );
  });

  testWidgets('pictures are decoded near the size they are shown at', (t) async {
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const MaterialApp(home: AppImage('https://example.test/a.png', width: 56, height: 56, fallback: Text('none'))),
    );
    final image = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect((image.width, image.height), (56 * 3 * 2, null));
    await t.pumpAndSettle();
    expect(find.text('none'), findsOneWidget); // Tests have no network.
  });

  for (final reduceMotion in [false, true]) {
    testWidgets('splash gives way to sign-in, then Home (reduce motion: $reduceMotion)', (t) async {
      if (reduceMotion) {
        t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      }
      final logo = find.byWidgetPredicate(
        (w) => w is Image && w.image == const AssetImage('assets/branding/app_icon_foreground.png'),
      );
      final session = DemoSession()..status = SessionStatus.restoring;
      await t.pumpWidget(FormaMemberApp(session: session));
      expect(logo, findsOneWidget);

      Future<void> become(SessionStatus status) async {
        session.status = status;
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        session.notifyListeners();
        await t.pump();
      }

      await become(SessionStatus.signedOut);
      expect(find.byType(LoginScreen), findsOneWidget); // There at once; only its look fades.
      await t.pump(const Duration(milliseconds: 100));
      expect(logo, reduceMotion ? findsNothing : findsOneWidget); // Still fading out over it.
      await t.pumpAndSettle();
      expect(logo, findsNothing);

      await become(SessionStatus.signedIn);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(HomeShell), findsOneWidget);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('content fades in once, and at once with reduce motion', (t) async {
    double opacity() => t.widget<Opacity>(find.descendant(of: find.byType(FadeIn), matching: find.byType(Opacity))).opacity;
    Widget app({bool still = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: FadeIn(key: ValueKey(still), child: const Text('x')),
      ),
    );
    await t.pumpWidget(app());
    expect(opacity(), 0);
    await t.pumpAndSettle();
    expect(opacity(), 1);
    await t.pumpWidget(app());
    expect(opacity(), 1); // A rebuild does not play it again.
    await t.pumpWidget(app(still: true));
    await t.pump();
    expect(opacity(), 1);
  });

  testWidgets('Home: the pass shows at once; the cards below wait for each other, up to a limit', (t) async {
    final session = _SlowSession();
    await t.pumpWidget(demoApp(session, const Scaffold(body: HomeTab())));
    await t.pump(const Duration(milliseconds: 500));
    // The class has answered, busyness has not: nothing pops in yet, and the QR is ready.
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('NEXT CLASS', skipOffstage: false), findsNothing);
    expect(find.byType(Skeleton, skipOffstage: false), findsWidgets);

    // Busyness is too slow: the rest shows without it.
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(find.byType(Skeleton, skipOffstage: false), findsNothing);
    expect(find.text('NEXT CLASS', skipOffstage: false), findsOneWidget);

    // When it does answer, it opens in steps instead of pushing the page at once.
    double height() => t.getSize(find.byType(LateContent, skipOffstage: false).at(1)).height;
    expect(height(), 0);
    session.occupancyGate.complete(_quiet);
    await t.pump(); // The answer arrives,
    await t.pump(); // then the card is laid out.
    await t.pump(const Duration(milliseconds: 80));
    final midway = height();
    await t.pumpAndSettle();
    expect(find.byType(GymBusynessCard, skipOffstage: false), findsOneWidget);
    expect(midway, greaterThan(0));
    expect(midway, lessThan(height()));
  });

  testWidgets('Home: the cards show together as soon as all have answered, busyness second', (t) async {
    final session = _SlowSession();
    await t.pumpWidget(demoApp(session, const Scaffold(body: HomeTab())));
    await t.pump(const Duration(milliseconds: 300));
    session.occupancyGate.complete(_quiet);
    await t.pump();
    await t.pump();
    double top(Finder f) => t.getTopLeft(f).dy;
    final busy = top(find.byType(GymBusynessCard, skipOffstage: false));
    expect(busy, greaterThan(top(find.text('NEXT CLASS', skipOffstage: false))));
    expect(busy, lessThan(top(find.byType(ProgressCard, skipOffstage: false))));
    expect(find.byType(Skeleton, skipOffstage: false), findsNothing);
    await t.pumpAndSettle();
  });

  testWidgets('Schedule: the old branch stays, locked, and the last branch picked wins', (t) async {
    final session = _SlowSession();
    await t.pumpWidget(demoApp(session, const Scaffold(body: ScheduleTab())));
    await t.pumpAndSettle();
    final a = session.branchGates['a'] = Completer();
    final b = session.branchGates['b'] = Completer();

    await t.tap(find.text('Maadi'));
    await t.pump();
    expect(find.text('Class at all'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Book').hitTestable(), findsNothing);

    await t.tap(find.text('Zayed'));
    b.complete();
    await t.pumpAndSettle();
    a.complete(); // Late: must not replace the branch on screen.
    await t.pumpAndSettle();
    expect(find.text('Class at b'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    final broken = session.branchGates['a'] = Completer();
    await t.tap(find.text('Maadi'));
    broken.completeError(Exception('offline'));
    await t.pumpAndSettle();
    expect(find.text('Class at b'), findsNothing); // Not another branch's classes under this name.
    session.branchGates.remove('a');
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Class at a'), findsOneWidget);
  });

  testWidgets('Check-ins: a failed refresh keeps the list, and Try again works', (t) async {
    // Tall enough for the list, below the calendar and the badges.
    t.view.physicalSize = const Size(800, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final session = _SlowSession();
    await t.pumpWidget(demoApp(session, const Scaffold(body: AttendanceTab())));
    await t.pumpAndSettle();
    expect(find.textContaining('Spinning'), findsOneWidget);

    session.failAttendance = true;
    await t.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(find.textContaining('Spinning'), findsOneWidget);
    session.failAttendance = false;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('Spinning'), findsOneWidget); // Replaced, not added twice.
  });

  test('Shop: a search keeps the packages on screen until the answer, or drops them if it fails', () async {
    var gate = Completer<CatalogPackagePage>();
    final pager = PackagePager(({category, search, required page}) => gate.future);
    addTearDown(pager.dispose);
    CatalogPackagePage page(List<CatalogPackage> p) => CatalogPackagePage(packages: p, page: 1, total: p.length, hasMore: false);

    final first = pager.refresh();
    expect((pager.initialLoading, pager.refreshing), (true, false));
    gate.complete(page([demoPackage]));
    await first;

    gate = Completer();
    final second = pager.refresh(search: '12');
    expect((pager.initialLoading, pager.refreshing, pager.items.single.id), (false, true, 'p1'));
    gate.complete(page(demoMorePackages));
    await second;
    expect((pager.refreshing, pager.items.single.id), (false, 'p2'));

    gate = Completer();
    final third = pager.refresh();
    gate.completeError(Exception('offline'));
    await third;
    expect((pager.failed, pager.items.isEmpty), (true, true));
  });

  testWidgets('tabs fade in and keep their state', (t) async {
    await t.pumpWidget(demoApp(DemoSession(), const HomeShell()));
    await t.pumpAndSettle();
    final home = t.state(find.byType(HomeTab));
    double opacity() => t
        .widget<FadeTransition>(
          find.ancestor(of: find.byType(IndexedStack).first, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;
    expect(opacity(), 1);
    await t.tap(find.text('Shop'));
    await t.pump();
    expect(opacity(), lessThan(.5));
    await t.pumpAndSettle();
    expect(opacity(), 1);
    expect(t.state(find.byType(HomeTab, skipOffstage: false)), same(home));
  });

  testWidgets('the check-in QR grows into the full-screen page, on white all the way', (t) async {
    await t.pumpWidget(demoApp(DemoSession(), const Scaffold(body: HomeTab())));
    await t.pumpAndSettle();
    final small = t.getSize(find.byType(QrImageView)).width;
    await t.tap(find.byType(QrImageView));
    await t.pump();
    var widest = small;
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 20));
      for (final e in find.byType(QrImageView).evaluate()) {
        final tile = find.ancestor(of: find.byWidget(e.widget), matching: find.byType(Container)).first;
        expect((t.widget<Container>(tile).decoration! as BoxDecoration).color, Colors.white);
        final size = t.getSize(tile);
        expect(size.width, closeTo(size.height, .01)); // Never stretched.
        widest = t.getSize(find.byWidget(e.widget)).width;
      }
    }
    expect(widest, greaterThan(small));
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(QrImageView)).width, 260);
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(QrImageView)).width, small);
  });

  for (final (lang, side) in [('en', 1), ('ar', -1)]) {
    testWidgets('Schedule: a later day comes in from its own side ($lang)', (t) async {
      await t.pumpWidget(demoApp(_SlowSession(), const Scaffold(body: ScheduleTab()), lang: lang));
      await t.pumpAndSettle();
      final day = DateTime.now().add(const Duration(days: 2));
      final header = find.byType(SectionHeader);
      final rest = t.getTopLeft(header).dx;
      await t.tap(find.text('${day.day}'));
      await t.pump();
      expect((t.getTopLeft(header).dx - rest).sign, side);
      await t.pumpAndSettle();
      expect(t.getTopLeft(header).dx, rest);
    });
  }

  testWidgets('booking: Book, spinner, Booked in the same place, without Book flashing back', (t) async {
    final session = _SlowSession()..bookGate = Completer();
    await t.pumpWidget(demoApp(session, const Scaffold(body: ScheduleTab())));
    await t.pumpAndSettle();
    final name = t.getRect(find.text('Class at all'));
    await t.tap(find.text('Book'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Book').hitTestable(), findsNothing);
    expect(t.getRect(find.text('Class at all')), name);

    final reload = session.branchGates[null] = Completer();
    session.bookGate!.complete();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget); // Booked, but the list is not back yet.
    reload.complete();
    await t.pumpAndSettle();
    expect(find.text('Booked'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('My bookings: a cancelled booking closes, the next stays, and it shows under past', (t) async {
    await t.pumpWidget(demoApp(_SlowSession(), const Scaffold(body: MyBookingsView())));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel booking').first);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Cancel booking'));
    await t.pumpAndSettle();
    expect(t.getSize(find.ancestor(of: find.text('Yoga'), matching: find.byType(ClosingRow))).height, greaterThan(50));
    expect(t.getSize(find.ancestor(of: find.text('Spinning'), matching: find.byType(SurfaceCard))).height, greaterThan(50));
    expect(t.getTopLeft(find.text('Spinning')).dy, greaterThan(t.getTopLeft(find.text('Yoga')).dy));
  });

  testWidgets('a row that leaves the screen while closing still reports back', (t) async {
    var closed = false;
    await t.pumpWidget(
      demoApp(
        DemoSession(),
        ClosingRow(
          builder: (_, close) => TextButton(onPressed: () => close().then((_) => closed = true), child: const Text('row')),
        ),
      ),
    );
    await t.tap(find.text('row'));
    await t.pump(const Duration(milliseconds: 40));
    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(closed, isTrue);
  });

  testWidgets('a card shrinks while held, not when the touch becomes a scroll', (t) async {
    await t.pumpWidget(
      demoApp(
        DemoSession(),
        Scaffold(body: ListView(children: [SurfaceCard(onTap: () {}, child: const Text('card')), const SizedBox(height: 2000)])),
      ),
    );
    double scale() => t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    final touch = await t.startGesture(t.getCenter(find.text('card')));
    await t.pump(const Duration(milliseconds: 200));
    expect(scale(), .98);
    await touch.moveBy(const Offset(0, -60));
    await t.pump();
    expect(scale(), 1);
    await touch.up();
    await t.pumpAndSettle();
  });

  testWidgets('numbers count and bars fill to a new value; screen readers hear only the final one', (t) async {
    final semantics = t.ensureSemantics();
    Widget app(int n, {bool still = false}) => MaterialApp(
      theme: TenantTheme.build(FormaPalette.forma),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Material(child: Column(children: [Stat(value: '$n', label: 'left'), SegmentedBar(total: 10, filled: n)])),
      ),
    );
    Finder shown(int n) => find.text('$n', findRichText: true);
    await t.pumpWidget(app(2));
    expect(shown(2), findsOneWidget); // At once the first time.
    await t.pumpWidget(app(9));
    await t.pump(const Duration(milliseconds: 40));
    expect(shown(2), findsNothing);
    expect(shown(9), findsNothing);
    expect(find.bySemanticsLabel('9 left'), findsOneWidget);
    await t.pumpAndSettle();
    expect(shown(9), findsOneWidget);
    await t.pumpWidget(app(4, still: true));
    await t.pump();
    expect(shown(4), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reduce motion: nothing in the shell keeps moving after a tap', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final session = _SlowSession()..occupancyGate.complete(const GymOccupancy(branches: []));
    await t.pumpWidget(demoApp(session, const HomeShell()));
    await t.pumpAndSettle();
    await t.tap(find.text('Schedule'));
    await t.pump();
    for (final fade in t.widgetList<FadeTransition>(
      find.ancestor(of: find.byType(IndexedStack).first, matching: find.byType(FadeTransition)),
    )) {
      expect(fade.opacity.value, 1);
    }
    final day = DateTime.now().add(const Duration(days: 3));
    final rest = t.getTopLeft(find.byType(SectionHeader).hitTestable()).dx;
    await t.tap(find.text('${day.day}'));
    await t.pump();
    expect(t.getTopLeft(find.byType(SectionHeader).hitTestable()).dx, rest);
  });

  testWidgets('switching days and tabs faster than they animate breaks nothing', (t) async {
    await t.pumpWidget(demoApp(DemoSession(), const HomeShell()));
    await t.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      for (final tab in ['Schedule', 'Shop', 'Schedule']) {
        await t.tap(find.text(tab).last);
        await t.pump(const Duration(milliseconds: 30));
      }
      for (final days in [1, 3, 2, 1]) {
        await t.tap(find.text('${DateTime.now().add(Duration(days: days)).day}').hitTestable().first);
        await t.pump(const Duration(milliseconds: 30));
      }
      await t.tap(find.text('Home'));
      await t.pump(const Duration(milliseconds: 30));
      await t.tap(find.byType(QrImageView).hitTestable().first); // Opens and closes mid-flight.
      await t.pump(const Duration(milliseconds: 60));
      await t.binding.handlePopRoute();
      await t.pump(const Duration(milliseconds: 60));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
    }
    expect(t.takeException(), isNull);
  });
}
