import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'support/catalog_paging.dart';

void main() {
  group('AppConfig.fromJson', () {
    test('reads the server config', () {
      final c = AppConfig.fromJson({
        'viewer': 'guest',
        'modules': {'catalog': true, 'booking': false, 'purchases': false, 'requests': true},
        'paymentModes': ['at_gym'],
        'guestsEnabled': true,
        'catalog': {'showPrices': false, 'contactWhatsapp': ' +20 100 '},
        'booking': {'windowDays': 14, 'cancelCutoffHours': 0, 'maxActiveBookings': 5},
      });
      expect(c.isGuest, isTrue);
      expect(c.modules.catalog, isTrue);
      expect(c.modules.requests, isTrue);
      expect(c.paymentModes, ['at_gym']);
      expect(c.showPrices, isFalse);
      expect(c.contactWhatsapp, '+20 100');
      expect(c.bookingWindowDays, 14);
      expect(c.cancelCutoffHours, 0);
    });

    test('falls back to a plain member with nothing extra', () {
      final c = AppConfig.fromJson({});
      expect(c.isGuest, isFalse);
      expect(c.modules.catalog, isFalse);
      expect(c.paymentModes, isEmpty);
      expect(c.contactWhatsapp, isNull);
    });

    test('survives a round trip through the cache', () {
      const original = AppConfig(viewer: Viewer.guest, modules: AppModules(booking: true), contactWhatsapp: '+201');
      final again = AppConfig.fromJson(original.toJson());
      expect(again.isGuest, isTrue);
      expect(again.modules.booking, isTrue);
      expect(again.contactWhatsapp, '+201');
    });
  });

  group('shellTabsFor', () {
    test('members get home, packages, check-ins and account', () {
      expect(shellTabsFor(AppConfig.fallback).map((t) => t.id), ['home', 'packages', 'checkins', 'account']);
    });

    test('guests get welcome and account only', () {
      expect(shellTabsFor(const AppConfig(viewer: Viewer.guest)).map((t) => t.id), ['welcome', 'account']);
    });

    test('the catalog adds Shop and Schedule and folds packages and check-ins into My activity', () {
      const member = AppConfig(modules: AppModules(catalog: true));
      expect(shellTabsFor(member).map((t) => t.id), ['home', 'shop', 'schedule', 'activity', 'account']);
      const guest = AppConfig(viewer: Viewer.guest, modules: AppModules(catalog: true));
      expect(shellTabsFor(guest).map((t) => t.id), ['welcome', 'shop', 'schedule', 'account']);
    });

    test('no Schedule tab for gyms without classes', () {
      const config = AppConfig(modules: AppModules(catalog: true), hasSchedule: false);
      expect(shellTabsFor(config).map((t) => t.id), ['home', 'shop', 'activity', 'account']);
      expect(shellTabsFor(config).length, lessThanOrEqualTo(5));
    });

    test('bookings, orders and requests join My activity; guests never get requests', () {
      const all = AppModules(catalog: true, booking: true, purchases: true, requests: true);
      const member = AppConfig(modules: all, paymentModes: ['at_gym']);
      expect(activitySectionsFor(member), ['packages', 'checkins', 'bookings', 'orders', 'requests']);
      expect(shellTabsFor(member).length, 5);
      const guest = AppConfig(viewer: Viewer.guest, modules: all, paymentModes: ['at_gym']);
      expect(activitySectionsFor(guest), ['bookings', 'orders']);
      expect(shellTabsFor(guest).map((t) => t.id), ['welcome', 'shop', 'schedule', 'activity', 'account']);
    });

    test('requests alone (no catalog) still groups My activity', () {
      const config = AppConfig(modules: AppModules(requests: true));
      expect(shellTabsFor(config).map((t) => t.id), ['home', 'activity', 'account']);
    });
  });

  group('phase 3', () {
    test('canPayAtGym needs purchases and the at_gym mode', () {
      expect(const AppConfig(modules: AppModules(purchases: true), paymentModes: ['at_gym']).canPayAtGym, isTrue);
      expect(const AppConfig(modules: AppModules(purchases: true)).canPayAtGym, isFalse);
      expect(const AppConfig(paymentModes: ['at_gym']).canPayAtGym, isFalse);
      final c = AppConfig.fromJson({
        'modules': {'purchases': true},
        'paymentModes': ['at_gym'],
        'atGym': {'holdHours': 24},
      });
      expect(c.holdHours, 24);
      expect(AppConfig.fromJson(c.toJson()).holdHours, 24);
    });

    test('only session-level 403s end the session', () {
      expect(ApiException(403, 'x', code: 'SLOT_FULL').endsSession, isFalse);
      expect(ApiException(403, 'x', code: 'APP_MODULE_DISABLED').endsSession, isFalse);
      expect(ApiException(403, 'x', code: 'MEMBER_BLOCKED').endsSession, isFalse);
      expect(ApiException(403, 'x', code: 'MOBILE_APP_NOT_ENABLED').endsSession, isTrue);
      expect(ApiException(403, 'x').endsSession, isTrue);
      expect(ApiException(409, 'x').endsSession, isFalse);
    });

    test('bookings, orders and requests parse', () {
      final b = MyBookings.fromJson({
        'upcoming': [
          {
            'id': 'b1', 'slotId': 's1', 'name': 'Yoga', 'startAt': '2026-12-08T10:00:00Z', 'endAt': '2026-12-08T11:00:00Z',
            'status': 'reserved', 'coveredBy': 'drop_in', 'order': {'id': 'o1', 'orderNo': 'AO-ABCDE', 'status': 'pending_payment', 'amount': 150},
          },
        ],
        'past': [],
      });
      expect(b.upcoming.single.isActive, isTrue);
      expect(b.upcoming.single.isDropIn, isTrue);
      expect(b.upcoming.single.order?.amount, 150);

      final o = MyOrder.fromJson({
        'id': 'o2', 'orderNo': 'AO-XYZ23', 'kind': 'package', 'status': 'pending_payment', 'amount': null,
        'item': {'name': '3 months'}, 'expiresAt': '2026-12-09T10:00:00Z', 'createdAt': '2026-12-07T10:00:00Z',
      });
      expect(o.isOpen, isTrue);
      expect(o.amount, isNull);
      expect(o.itemName, '3 months');

      final r = MyRequests.fromJson({
        'requests': [
          {'id': 'r1', 'type': 'freeze', 'status': 'pending', 'freeze': {'startDate': '2026-12-10', 'days': 5}, 'createdAt': '2026-12-07'},
        ],
        'freeze': {'hasPackage': true, 'canFreeze': true, 'daysLeft': 9, 'maxStartDays': 60},
      });
      expect(r.hasPending('freeze'), isTrue);
      expect(r.hasPending('pt_session'), isFalse);
      expect(r.requests.single.freezeDays, 5);
      expect(r.freeze.daysLeft, 9);
    });
  });

  group('catalog models', () {
    test('reads a package with hidden price and gifts', () {
      final p = CatalogPackage.fromJson({
        'id': 'p1',
        'name': 'Gold',
        'duration': '3 months',
        'accessType': 'sessions',
        'sessionLimit': 12,
        'price': null,
        'sessions': ['Yoga'],
        'shared': {'members': 2},
        'promotions': [
          {'type': 'freeze_days', 'quantity': 5, 'name': ''},
        ],
      });
      expect(p.months, 3);
      expect(p.sessionBased, isTrue);
      expect(p.price, isNull);
      expect(p.sharedBy, 2);
      expect(p.promotions.single.type, 'freeze_days');
    });

    test('reads schedule slots with seats and drop-in price', () {
      final s = Schedule.fromJson({
        'enabled': true,
        'days': 7,
        'locations': [
          {'id': 'l1', 'name': 'Maadi'},
        ],
        'slots': [
          {
            'id': 's1',
            'name': 'Spin',
            'location': {'id': 'l1', 'name': 'Maadi'},
            'coaches': ['Sara'],
            'startAt': '2026-12-08T16:00:00.000Z',
            'endAt': '2026-12-08T17:00:00.000Z',
            'capacity': 10,
            'seatsLeft': 0,
            'mine': false,
            'dropIn': {'price': 150},
          },
        ],
      });
      final slot = s.slots.single;
      expect(slot.isFull, isTrue);
      expect(slot.dropInPrice, 150);
      expect(slot.branch.name, 'Maadi');
      expect(s.branches.single.id, 'l1');
    });

    test('reads catalog flags from the config', () {
      final c = AppConfig.fromJson({
        'catalog': {'hasSchedule': false, 'hasDropIns': true},
      });
      expect(c.hasSchedule, isFalse);
      expect(c.hasDropIns, isTrue);
      expect(AppConfig.fromJson(c.toJson()).hasSchedule, isFalse);
    });
  });

  testWidgets('a guest sees the Arabic welcome tab, right to left', (tester) async {
    final session = SessionController()
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(viewer: Viewer.guest, contactWhatsapp: '+201000000000')
      ..profile = MemberProfile.fromJson({
        'member': {'id': 'm1', 'name': 'Omar Ali', 'systemId': 512, 'viewer': 'guest', 'username': 'leap.g512'},
        'subscriptions': [],
      });

    await tester.pumpWidget(SessionScope(
      controller: session,
      child: MaterialApp(
        locale: const Locale('ar'),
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
    ));
    await tester.pumpAndSettle();

    expect(find.text('حساب ضيف'), findsOneWidget);
    expect(find.text('الحساب'), findsOneWidget); // Account tab label
    expect(find.text('الباقات'), findsNothing); // no Packages tab for guests
    expect(Directionality.of(tester.element(find.byType(HomeShell))), TextDirection.rtl);
  });

  testWidgets('Shop lists packages and drop-ins in Arabic', (tester) async {
    final session = _FakeCatalogSession()
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(modules: AppModules(catalog: true), contactWhatsapp: '+201000000000');

    await tester.pumpWidget(SessionScope(
      controller: session,
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: TenantTheme.build(FormaPalette.forma),
        home: const Scaffold(body: ShopTab()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Gold'), findsOneWidget);
    expect(find.text('1,250 EGP'), findsOneWidget);
    expect(find.text('3 أشهر'), findsOneWidget); // duration
    expect(find.text('دخول غير محدود للجيم'), findsOneWidget);
    expect(find.text('تذكرة يوم للجيم'), findsOneWidget);
    expect(find.text('للاشتراك أو الحجز، تفضّل بزيارة الاستقبال.'), findsOneWidget);
  });
}

class _FakeCatalogSession extends SessionController {

  @override
  Future<CatalogPackagePage> catalogPackagePage({String? category, String? search, int page = 1, int limit = 10}) async =>
      pageLocally(await catalogPackages(), category: category, search: search, page: page, limit: limit);

  @override
  Future<List<CatalogPackage>> catalogPackages() async => [
        CatalogPackage.fromJson({'id': 'p1', 'name': 'Gold', 'duration': '3 months', 'accessType': 'unlimited', 'price': 1250}),
      ];

  @override
  Future<CatalogDropIns> catalogDropIns() async => CatalogDropIns.fromJson({
        'enabled': true,
        'openGym': [
          {'locationId': 'l1', 'name': 'Main', 'price': 100},
        ],
        'sessions': [],
      });
}
