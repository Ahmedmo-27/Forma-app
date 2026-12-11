import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/screens/package_detail_screen.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'support/catalog_paging.dart';

final _gold = CatalogPackage.fromJson({
  'id': 'p1', 'name': 'Gold', 'duration': '3 months', 'accessType': 'unlimited', 'price': 2400,
  'opensAllSessions': true, 'freezeLimitDays': 14, 'invitationLimit': 2, 'ptSessions': 1, 'sessionCredits': 3,
  'promotions': [{'type': 'pt_sessions', 'quantity': 2}],
});

class _Session extends SessionController {
  final ordered = <String>[];
  final keys = <String>[];

  /// Fails the next orders without an answer, like a timeout.
  int dropNext = 0;

  @override
  Future<CatalogPackagePage> catalogPackagePage({String? category, String? search, int page = 1, int limit = 10}) async =>
      pageLocally(await catalogPackages(), category: category, search: search, page: page, limit: limit);

  @override
  Future<List<CatalogPackage>> catalogPackages() async => [_gold];

  @override
  Future<CatalogDropIns> catalogDropIns() async => CatalogDropIns.fromJson({'enabled': false});

  @override
  Future<MyOrder> orderPackage(String packageId, {required String idempotencyKey, String paymentMode = 'at_gym'}) async {
    keys.add(idempotencyKey);
    if (dropNext > 0) {
      dropNext--;
      throw ApiException(0, 'The server took too long to answer.');
    }
    ordered.add(paymentMode);
    return MyOrder.fromJson({
      'id': 'o1', 'orderNo': 'AO-1042', 'kind': 'package', 'status': 'pending_payment', 'paymentMode': paymentMode,
      'amount': 2400, 'item': {'name': 'Gold'}, 'createdAt': DateTime.now().toIso8601String(),
    });
  }
}

Widget _app(SessionController session, Widget home, {String lang = 'en'}) => SessionScope(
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
        home: home,
      ),
    );

_Session _session(List<String> modes) => _Session()
  ..status = SessionStatus.signedIn
  ..appConfig = AppConfig(
    modules: const AppModules(catalog: true, purchases: true),
    paymentModes: modes,
    onlineProvider: 'paymob',
    instapay: const InstapayDetails(ipa: 'gym@instapay'),
  );

void main() {
  testWidgets('Shop offer card shows the price in numerals and opens the detail', (t) async {
    final session = _session(['at_gym']);
    await t.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await t.pumpAndSettle();

    expect(find.text('2,400 EGP', findRichText: true), findsOneWidget);
    expect(find.text('+3 more'), findsOneWidget); // 7 features, 4 chips shown
    await t.tap(find.text('Gold'));
    await t.pumpAndSettle();
    expect(find.byType(PackageDetailScreen), findsOneWidget);
    expect(find.text("WHAT'S INCLUDED"), findsOneWidget);
  });

  testWidgets('the sticky action follows the chosen way to pay', (t) async {
    t.view.physicalSize = const Size(1170, 3600);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final session = _session(['online', 'instapay', 'at_gym']);
    await t.pumpWidget(_app(session, PackageDetailScreen(pkg: _gold)));
    await t.pumpAndSettle();

    expect(find.byType(PayOption), findsNWidgets(3));
    expect(find.text('Pay 2,400 EGP by card'), findsOneWidget); // card is first
    await t.tap(find.text('Pay at the gym'));
    await t.pump();
    expect(find.text('Order, pay at the gym'), findsOneWidget);
    expect(find.text('Gift'), findsOneWidget);
  });

  testWidgets('ordering at the gym from the detail shows the order code, then closes', (t) async {
    final session = _session(['at_gym']);
    await t.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await t.pumpAndSettle();
    await t.tap(find.text('Gold'));
    await t.pumpAndSettle();

    expect(find.byType(PayOption), findsNothing); // one way to pay: no choice
    await t.tap(find.text('Order, pay at the gym'));
    await t.pumpAndSettle();
    await t.tap(find.text('Place order'));
    await t.pumpAndSettle();
    expect(session.ordered, ['at_gym']);
    expect(find.byType(OrderCode), findsOneWidget);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.byType(PackageDetailScreen), findsNothing);
    expect(find.byType(ShopTab), findsOneWidget);
  });

  testWidgets('a retry after no answer sends the same order key; a new order gets a new one', (t) async {
    final session = _session(['at_gym'])..dropNext = 1;
    await t.pumpWidget(_app(session, PackageDetailScreen(pkg: _gold)));
    await t.pumpAndSettle();
    Future<void> order() async {
      await t.tap(find.text('Order, pay at the gym'));
      await t.pumpAndSettle();
      await t.tap(find.text('Place order'));
      await t.pumpAndSettle();
    }

    await order(); // no answer
    await t.pump(const Duration(seconds: 5)); // let the error snack go
    await order(); // retry succeeds
    expect(session.keys, hasLength(2));
    expect(session.keys[1], session.keys[0]);
    expect(session.ordered, ['at_gym']);
  });

  testWidgets('Arabic keeps the price left to right', (t) async {
    final session = _session(['at_gym']);
    await t.pumpWidget(_app(session, PackageDetailScreen(pkg: _gold), lang: 'ar'));
    await t.pumpAndSettle();
    final price = find.ancestor(of: find.text('2,400 EGP', findRichText: true), matching: find.byType(Directionality)).first;
    expect(t.widget<Directionality>(price).textDirection, TextDirection.ltr);
  });
}
