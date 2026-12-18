import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/help/help_page.dart';
import 'package:forma_member/help/tour_catalog.dart';
import 'package:forma_member/help/tour_controller.dart';
import 'package:forma_member/help/tour_overlay.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/package_detail_screen.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/demo_session.dart';
import 'training_test.dart' show overviewJson;

const _member = AppConfig();
const _guest = AppConfig(viewer: Viewer.guest, modules: AppModules(catalog: true, purchases: true));
const _full = AppConfig(
  modules: AppModules(catalog: true, booking: true, purchases: true, requests: true, coaching: true, training: true),
);
const _small = AppConfig(modules: AppModules(coaching: true, training: true));

final _en = lookupAppLocalizations(const Locale('en'));

List<String> _ids(AppConfig c) => [for (final s in availableScenarios(c, null)) s.id];
List<String> _overview(AppConfig c) => [for (final s in scenarioById('app-overview')!.stepsFor(c, null)) s.target];

void main() {
  group('catalog rules', () {
    test('a member with nothing on: Home, Packages, Check-ins, Account, then ?', () {
      expect(_overview(_member), ['nav_home', 'nav_packages', 'nav_checkins', 'nav_account', 'shellHelp']);
      expect(_ids(_member), [
        'app-overview',
        'show-qr',
        'class-scan',
        'home-today',
        'my-packages',
        'my-checkins',
        'profile-photo',
        'language-appearance',
        'change-password',
      ]);
    });

    test('guests see Welcome and their own tabs, never member-only ones', () {
      expect(_overview(_guest), [
        'nav_welcome',
        'nav_shop',
        'nav_schedule',
        'nav_activity',
        'nav_account',
        'shellHelp',
      ]);
    });

    test('overview follows the bar: Coaching and Training only when they got a tab', () {
      // Full gym: 5 tabs already, so no Coaching / Training tab.
      expect(_overview(_full), ['nav_home', 'nav_shop', 'nav_schedule', 'nav_activity', 'nav_account', 'shellHelp']);
      // Small gym: Coaching takes the fifth place, so Training has no tab.
      expect(_overview(_small), [
        'nav_home',
        'nav_coaching',
        'nav_packages',
        'nav_checkins',
        'nav_account',
        'shellHelp',
      ]);
    });

    test('destinations resolve like a notification tap', () {
      expect(resolveTab(_guest, 'home'), ('welcome', null));
      expect(resolveTab(_full, 'bookings'), ('activity', 'bookings'));
      expect(resolveTab(_member, 'packages'), ('packages', null));
      expect(resolveTab(_member, 'bookings'), isNull);
      expect(resolveTab(_full, 'coaching'), isNull);
    });

    test('a tour whose required screen is missing is hidden; an optional step is dropped', () {
      final sc = TourScenario(
        id: 't',
        section: TourSection.classes,
        title: (l) => '',
        subtitle: (l) => '',
        steps: [
          TourStep(target: 'a', tab: 'account', title: (l) => '', body: (l) => ''),
          TourStep(target: 'b', tab: 'bookings', optional: true, title: (l) => '', body: (l) => ''),
        ],
      );
      expect([for (final s in sc.stepsFor(_member, null)) s.target], ['a']);
      final required = TourScenario(
        id: 'r',
        section: TourSection.classes,
        title: (l) => '',
        subtitle: (l) => '',
        steps: [TourStep(target: 'b', tab: 'bookings', title: (l) => '', body: (l) => '')],
      );
      expect(required.isAvailable(_member, null), isFalse);
      expect(required.isAvailable(_full, null), isTrue);
    });

    test('guests get no member-only tours', () {
      final ids = _ids(_guest);
      for (final id in ['show-qr', 'class-scan', 'home-today', 'my-packages', 'my-checkins']) {
        expect(ids, isNot(contains(id)));
      }
      expect(ids, contains('browse-packages')); // Catalog on, no payment mode set up.
    });

    group('packages and payments', () {
      List<String> buy(AppConfig c) => [
        for (final s in scenarioById('buy-package')!.stepsFor(c, null))
          if (s.target.startsWith('detailPay_')) s.title(_en) else s.target,
      ];
      const catalogOnly = AppConfig(modules: AppModules(catalog: true, purchases: true));
      const instapay = InstapayDetails(ipa: 'gym@instapay', proofWithinHours: 12);

      test('catalog with no way to pay: browse only', () {
        expect(_ids(catalogOnly), contains('browse-packages'));
        expect(_ids(catalogOnly), isNot(contains('buy-package')));
        expect(_ids(_member), isNot(contains('browse-packages'))); // No catalog at all.
      });

      test('each payment mode gets its own step, the choice step only with more than one', () {
        const atGym = AppConfig(modules: AppModules(catalog: true, purchases: true), paymentModes: ['at_gym']);
        expect(buy(atGym), ['shopCategories', 'categoryPackage0', 'detailPrice', 'Pay at the gym']);
        expect(_ids(atGym), isNot(contains('browse-packages')));

        const all = AppConfig(
          modules: AppModules(catalog: true, purchases: true),
          paymentModes: ['online', 'instapay', 'at_gym'],
          onlineProvider: 'paymob',
          instapay: instapay,
        );
        expect(buy(all), [
          'shopCategories',
          'categoryPackage0',
          'detailPrice',
          'detailPay',
          'Pay by card',
          'Pay by InstaPay',
          'Pay at the gym',
        ]);
      });

      test('a mode the gym listed but never set up is left out', () {
        // InstaPay without details, card without a known provider: no way to pay at all.
        const half = AppConfig(
          modules: AppModules(catalog: true, purchases: true),
          paymentModes: ['instapay', 'online'],
        );
        expect(_ids(half), isNot(contains('buy-package')));
        expect(_ids(half), contains('browse-packages'));
      });

      test('texts carry the gym\'s own hours', () {
        const c = AppConfig(
          modules: AppModules(catalog: true, purchases: true),
          paymentModes: ['instapay', 'at_gym'],
          instapay: instapay,
          holdHours: 72,
        );
        final texts = [for (final s in scenarioById('buy-package')!.stepsFor(c, null)) s.text(_en, c)];
        expect(texts, contains(contains('within 12 hours')));
        expect(texts, contains(contains('for 72 hours')));
      });
    });

    group('coaching and training', () {
      const coach = ['coaching-today', 'coaching-plan', 'my-coach'];
      const full = AppConfig(
        modules: AppModules(
          catalog: true,
          booking: true,
          purchases: true,
          requests: true,
          coaching: true,
          training: true,
        ),
      );

      test('coaching: its own tab, or the Home card when the member has an active PT', () {
        expect(_ids(const AppConfig(modules: AppModules(coaching: true))), containsAll(coach));
        // Full bar: no Coaching tab, and without PT Home has no card either.
        expect(_ids(full), isNot(contains('coaching-today')));
        final withPt = [for (final s in availableScenarios(full, demoProfile(pt: true))) s.id];
        expect(withPt, containsAll(coach));
        expect(scenarioById('coaching-today')!.stepsFor(full, demoProfile(pt: true)).first.target, 'homeCoaching');
      });

      test('guests get no coaching or training tours', () {
        const guest = AppConfig(
          viewer: Viewer.guest,
          modules: AppModules(coaching: true, training: true),
          training: TrainingParts(measurements: true, ptPreview: true),
        );
        final ids = [for (final s in availableScenarios(guest, demoProfile(guest: true, pt: true))) s.id];
        for (final id in [...coach, 'log-workout', 'pt-preview', 'my-progress']) {
          expect(ids, isNot(contains(id)));
        }
      });

      test('training: PT preview needs its switch; progress follows the Account row', () {
        const plain = AppConfig(modules: AppModules(training: true));
        expect(_ids(plain), contains('log-workout'));
        expect(_ids(plain), isNot(contains('pt-preview')));
        expect(_ids(plain), isNot(contains('my-progress')));
        const both = AppConfig(
          modules: AppModules(training: true),
          training: TrainingParts(measurements: true, ptPreview: true),
        );
        expect(_ids(both), containsAll(['pt-preview', 'my-progress']));
        expect(_ids(const AppConfig(modules: AppModules(coaching: true))), contains('my-progress'));
      });

      test("the ? of Coaching and My training lists their tours, even when they open from Home's card", () {
        final p = demoProfile(pt: true);
        final coachingIds = [
          for (final s in availableScenarios(full, p))
            if (s.tabsFor(full, p).contains('coaching')) s.id,
        ];
        expect(coachingIds, coach);
        final trainingIds = [
          for (final s in availableScenarios(full, p))
            if (s.tabsFor(full, p).contains('training')) s.id,
        ];
        expect(trainingIds, ['log-workout']);
      });
    });

    group('classes, orders and requests', () {
      test('a full gym gets every class, order and request tour; drop-ins need a way to pay', () {
        final ids = _ids(_full);
        for (final id in ['book-class', 'waitlist', 'my-bookings', 'track-order', 'freeze-request', 'pt-request']) {
          expect(ids, contains(id));
        }
        expect(ids, isNot(contains('drop-in')));
      });

      test('booking without a Schedule tab keeps My bookings only', () {
        const noCatalog = AppConfig(modules: AppModules(booking: true));
        expect(_ids(noCatalog), contains('my-bookings'));
        expect(_ids(noCatalog), isNot(contains('book-class')));
        const noClasses = AppConfig(modules: AppModules(catalog: true, booking: true), hasSchedule: false);
        expect(_ids(noClasses), isNot(contains('book-class')));
        expect(_ids(noClasses), isNot(contains('waitlist')));
      });

      test('drop-ins: booking, drop-ins on, and card or pay at the gym (not InstaPay)', () {
        const base = AppModules(catalog: true, booking: true, purchases: true);
        expect(_ids(const AppConfig(modules: base, paymentModes: ['at_gym'])), contains('drop-in'));
        expect(
          _ids(const AppConfig(modules: base, paymentModes: ['at_gym'], hasDropIns: false)),
          isNot(contains('drop-in')),
        );
        expect(
          _ids(
            const AppConfig(
              modules: base,
              paymentModes: ['instapay'],
              instapay: InstapayDetails(ipa: 'x'),
            ),
          ),
          isNot(contains('drop-in')),
        );
        const c = AppConfig(modules: base, paymentModes: ['at_gym']);
        final text = scenarioById('drop-in')!.stepsFor(c, null).last.text(_en, c);
        expect(text, contains('reception'));
        expect(text, isNot(contains('card')));
      });

      test('guests: bookings and orders, never member requests', () {
        const guest = AppConfig(
          viewer: Viewer.guest,
          modules: AppModules(catalog: true, booking: true, purchases: true, requests: true),
        );
        final ids = _ids(guest);
        expect(ids, containsAll(['book-class', 'my-bookings', 'track-order']));
        expect(ids, isNot(contains('freeze-request')));
        expect(ids, isNot(contains('pt-request')));
      });

      test('the booking text carries the gym\'s window, limit and cut-off', () {
        const c = AppConfig(
          modules: AppModules(catalog: true, booking: true),
          bookingWindowDays: 10,
          maxActiveBookings: 4,
          cancelCutoffHours: 6,
        );
        final text = scenarioById('book-class')!.stepsFor(c, null).last.text(_en, c);
        expect(text, allOf(contains('10 days'), contains('4 bookings'), contains('6 hours')));
      });
    });

    test('the ? button of Account offers the Account tours', () {
      final account = [
        for (final s in availableScenarios(_member, null))
          if (s.tabsFor(_member, null).contains('account')) s.id,
      ];
      expect(account, ['profile-photo', 'language-appearance', 'change-password']);
    });
  });

  testWidgets('a tour switches to the Account tab, spotlights each row, and finishes', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final session = DemoSession()..lastUsername = 'gym.42';
    final tours = TourController.instance;
    await t.pumpWidget(
      SessionScope(
        controller: session,
        child: MaterialApp(
          navigatorKey: tours.navigatorKey,
          navigatorObservers: [tours.observer],
          builder: (context, child) => TourOverlay(child: child!),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: TenantTheme.build(FormaPalette.forma),
          home: const HomeShell(),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(seconds: 1));
    // First run: the overview is offered once. Not now.
    expect(find.text('Take a quick tour?'), findsOneWidget);
    await t.tap(find.text('Not now'));
    await t.pumpAndSettle();

    final semantics = t.ensureSemantics();
    // Labels a screen reader can reach right now.
    bool reachable(String label) {
      var found = false;
      bool visit(SemanticsNode n) {
        if (n.label.startsWith(label)) found = true;
        n.visitChildren(visit);
        return true;
      }

      visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
      return found;
    }

    expect(reachable('Home'), isTrue);
    tours.start('language-appearance');
    await t.pump(); // A frame first, as on a phone: the Account tab is shown before it is measured.
    await t.pump(const Duration(milliseconds: 400));
    // The app under the scrim is hidden from screen readers too.
    expect(reachable('Home'), isFalse);
    expect(reachable('Next'), isTrue);
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Pick Arabic or English, or follow your phone\'s language.'), findsOneWidget);
    expect(tours.hole(scroll: false), isNotNull);

    await t.tap(find.text('Next'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Step 2 of 2'), findsOneWidget);
    await t.tap(find.text('Done'));
    await t.pump(const Duration(milliseconds: 100));
    expect(tours.active, isFalse);
    semantics.dispose();
    expect(await tours.completed(), {'language-appearance'});

    // The gym switches Shop off mid-overview: the tour stops instead of waiting on a missing tab.
    tours.start('app-overview');
    await t.pump(const Duration(milliseconds: 400));
    expect(tours.active, isTrue);
    session
      ..appConfig = const AppConfig(modules: AppModules(booking: true, purchases: true, requests: true))
      ..notifyListeners();
    await t.pump(const Duration(milliseconds: 400));
    expect(tours.active, isFalse);

    // The ? on Account offers its three tours as a list.
    await t.tap(find.byTooltip('Help & tutorials'));
    await t.pumpAndSettle();
    expect(find.byType(HelpPage), findsOneWidget);
    expect(find.text('Your profile picture'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  for (final guest in [false, true]) {
    testWidgets('every tour a ${guest ? 'guest' : 'member'} can run finds each target', (t) async {
      final session = DemoSession(guest: guest);
      await _pumpShell(t, session);
      final ids = [for (final s in availableScenarios(session.appConfig, session.profile)) s.id];
      expect(ids, isNotEmpty);
      for (final id in ids) {
        final shown = await _runTour(t, id);
        expect(shown, isNotEmpty, reason: id);
        // Back to the shell for the next tour (a tour may end on a pushed screen).
        TourController.instance.navigatorKey.currentState!.popUntil((r) => r.isFirst);
        await t.pump(const Duration(milliseconds: 600));
      }
      await t.pumpWidget(const SizedBox());
    });
  }

  // A small gym has Coaching as a tab; a full bar sends coaching through Home's card and training through its own card.
  for (final (small, phone) in [(true, false), (false, false), (false, true)]) {
    testWidgets('coaching and training tours run ${small ? 'from their tabs' : 'through the Home cards'}'
        '${phone ? ', scrolled to on a small phone' : ''}', (t) async {
      final session = _CoachSession(small: small);
      await _pumpShell(t, session, small: phone);
      final ids = [
        for (final s in availableScenarios(session.appConfig, session.profile))
          if (s.section == TourSection.coaching || s.section == TourSection.training) s.id,
      ];
      expect(ids, ['coaching-today', 'coaching-plan', 'my-coach', 'log-workout', 'pt-preview', 'my-progress']);
      bool tab(String id) => shellTabsFor(session.appConfig).any((t) => t.id == id);
      expect(tab('coaching'), small);
      for (final id in ids) {
        final shown = await _runTour(t, id);
        expect(shown.first, switch (id) {
          'my-progress' => 'accountProgress',
          'log-workout' || 'pt-preview' => tab('training') ? 'nav_training' : 'homeTraining',
          _ => small ? 'nav_coaching' : 'homeCoaching',
        }, reason: id);
        if (id == 'coaching-plan') {
          // "Done" on My plan opens that inner tab.
          await t.pump(const Duration(milliseconds: 600));
          final key = TourKeys.of(small ? 'coachingTab_plan' : 'coachingScreen_plan');
          final bar = t.widget<TabBar>(find.ancestor(of: find.byKey(key), matching: find.byType(TabBar)));
          expect(bar.controller!.index, 1);
        }
        TourController.instance.navigatorKey.currentState!.popUntil((r) => r.isFirst);
        await t.pump(const Duration(milliseconds: 600));
      }
      await t.pumpWidget(const SizedBox());
    });
  }

  for (final (layout, make) in [('category tiles', _TwoCategorySession.new), ('a flat list', DemoSession.new)]) {
    testWidgets('buy-package from $layout walks into a package and explains each way to pay, without buying', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({'tour_offered_gym.42': true});
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final session = make()..lastUsername = 'gym.42';
      final tours = TourController.instance;
      await t.pumpWidget(
        SessionScope(
          controller: session,
          child: MaterialApp(
            navigatorKey: tours.navigatorKey,
            navigatorObservers: [tours.observer],
            builder: (context, child) => TourOverlay(child: child!),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: TenantTheme.build(FormaPalette.forma),
            home: const HomeShell(),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      final tiles = find.byType(CategoryTiles, skipOffstage: false).evaluate().isNotEmpty;
      expect(tiles, layout == 'category tiles');

      tours.start('buy-package');
      final titles = <String>[];
      for (var i = 0; i < 12 && tours.active; i++) {
        // Each step settles (tab switch, push, data) before its card shows.
        for (var w = 0; w < 30 && tours.waiting; w++) {
          await t.pump(const Duration(milliseconds: 150));
        }
        await t.pump(const Duration(milliseconds: 400));
        expect(tours.noTarget, isFalse, reason: 'step ${tours.current?.target} found nothing on screen');
        titles.add(tours.current!.title(_en));
        await t.tap(find.byType(FilledButton).last);
      }
      await t.pump(const Duration(milliseconds: 400));
      expect(titles, [
        'Browse packages',
        'Open a package',
        'Price and what\'s included',
        'How to pay',
        'Pay by card',
        'Pay by InstaPay',
        'Pay at the gym',
      ]);
      expect(tours.active, isFalse);
      // Ends on the package, nothing ordered.
      expect(find.byType(PackageDetailScreen), findsOneWidget);
      expect(find.byType(ShopCategoryScreen, skipOffstage: false), tiles ? findsOneWidget : findsNothing);
      await t.pumpWidget(const SizedBox());
    });
  }
}

/// [small]: a 360×640 phone with text at 130 %, where cards further down Home start below the screen.
Future<void> _pumpShell(WidgetTester t, DemoSession session, {bool small = false}) async {
  SharedPreferences.setMockInitialValues({'tour_offered_gym.42': true});
  t.view.physicalSize = small ? const Size(1080, 1920) : const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  if (small) {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  }
  session.lastUsername = 'gym.42';
  final tours = TourController.instance;
  await t.pumpWidget(
    SessionScope(
      controller: session,
      child: MaterialApp(
        navigatorKey: tours.navigatorKey,
        navigatorObservers: [tours.observer],
        builder: (context, child) => TourOverlay(child: child!),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: TenantTheme.build(FormaPalette.forma),
        home: const HomeShell(),
      ),
    ),
  );
  await t.pump(const Duration(seconds: 1));
}

/// Runs the tour to the end; returns the targets that showed a spotlight.
Future<List<String>> _runTour(WidgetTester t, String id) async {
  final tours = TourController.instance;
  tours.start(id);
  final shown = <String>[];
  for (var i = 0; i < 15 && tours.active; i++) {
    // Settled: the card shows a spotlight two checks in a row (a tab switch can briefly show the old list).
    for (var w = 0, steady = 0; w < 40 && steady < 2; w++) {
      await t.pump(const Duration(milliseconds: 150));
      steady = !tours.active || tours.noTarget || (!tours.waiting && tours.hole(scroll: false) != null)
          ? steady + 1
          : 0;
    }
    await t.pump(const Duration(milliseconds: 400));
    if (!tours.active) break; // Trailing optional steps that never showed.
    expect(tours.noTarget, isFalse, reason: '$id: step ${tours.current?.target} found nothing on screen');
    shown.add(tours.current!.target);
    await t.tap(find.byType(FilledButton).last);
  }
  await t.pump(const Duration(milliseconds: 400));
  expect(tours.active, isFalse, reason: '$id did not finish');
  return shown;
}

/// Coaching and training on, with an active PT; the training overview comes from a fake server.
class _CoachSession extends DemoSession {
  _CoachSession({required bool small})
    : super(
        pt: true,
        api: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((req) async {
            if (req.url.path.endsWith('/member-portal/training')) {
              return http.Response(jsonEncode(overviewJson()), 200, headers: {'content-type': 'application/json'});
            }
            return http.Response('{"message":"not in this test"}', 404, headers: {'content-type': 'application/json'});
          }),
        ),
      ) {
    const parts = TrainingParts(measurements: true, ptPreview: true);
    appConfig = small
        ? const AppConfig(modules: AppModules(coaching: true, training: true), training: parts)
        : const AppConfig(
            modules: AppModules(
              catalog: true,
              booking: true,
              purchases: true,
              requests: true,
              coaching: true,
              training: true,
            ),
            training: parts,
            paymentModes: ['at_gym'],
          );
  }
}

/// Packages in two categories: Shop opens on category tiles.
class _TwoCategorySession extends DemoSession {
  @override
  Future<List<CatalogPackage>> catalogPackages() async => [
    CatalogPackage.fromJson({
      'id': 'm1',
      'name': 'Monthly',
      'duration': '1 month',
      'accessType': 'unlimited',
      'price': 900,
      'category': 'Gym',
    }),
    CatalogPackage.fromJson({
      'id': 'c1',
      'name': 'Yoga 8',
      'duration': '1 month',
      'accessType': 'sessions',
      'sessionLimit': 8,
      'price': 700,
      'category': 'Classes',
    }),
  ];
}
