import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/screens/card_pay_screen.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/forma_roles.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'support/catalog_paging.dart';

const _cardConfig = AppConfig(
  modules: AppModules(catalog: true, purchases: true),
  paymentModes: ['online', 'at_gym'],
  onlineProvider: 'paymob',
);

MyOrder _order(Map<String, dynamic> over) => MyOrder.fromJson({
      'id': 'o1',
      'orderNo': 'AO-7K2Q9',
      'kind': 'package',
      'status': 'pending_payment',
      'paymentMode': 'online',
      'amount': 900,
      'item': {'name': 'Gold'},
      'expiresAt': '2026-12-08T10:00:00Z',
      'createdAt': '2026-12-07T10:00:00Z',
      'online': {'paidAt': null, 'cardLast4': null, 'lastFailure': null, 'needsGym': false},
      ...over,
    });

Widget _app(SessionController session, Widget home, {Locale locale = const Locale('en')}) => SessionScope(
      controller: session,
      child: MaterialApp(
        locale: locale,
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

/// Stands in for the provider's page: one button that "finishes" the payment.
Widget _fakeCheckout(BuildContext context, CardCheckout checkout, void Function(Uri) onReturn) => Center(
      child: ElevatedButton(
        onPressed: () => onReturn(Uri.parse('${checkout.returnUrl}?success=true')),
        child: Text('FAKE PAYMOB ${checkout.checkoutUrl}'),
      ),
    );

class _FakeCardSession extends SessionController {
  _FakeCardSession({required this.afterPayment});
  final MyOrder afterPayment;
  int checkouts = 0;
  bool paid = false;

  @override
  Future<CardCheckout> startCardCheckout(String orderId) async {
    checkouts++;
    return CardCheckout(
      checkoutUrl: 'https://accept.paymob.com/unifiedcheckout/?x=1',
      returnUrl: 'https://api.forma.test/api/webhooks/paymob/gym/return',
      order: _order({}),
    );
  }

  @override
  Future<MyOrder> order(String orderId) async {
    paid = true;
    return afterPayment;
  }
}

void main() {
  group('card payment config', () {
    test('offers card payments only with a known provider', () {
      final c = AppConfig.fromJson({
        'modules': {'purchases': true},
        'paymentModes': ['at_gym', 'instapay', 'online'],
        'online': {'provider': 'paymob'},
        'instapay': {'ipa': 'gym@instapay'},
      });
      expect(c.canPayOnline, isTrue);
      expect(c.packagePaymentModes, ['online', 'instapay', 'at_gym']);
      expect(c.dropInPaymentModes, ['online', 'at_gym']);

      final unknown = AppConfig.fromJson({'modules': {'purchases': true}, 'paymentModes': ['online'], 'online': {'provider': 'stripe'}});
      expect(unknown.canPayOnline, isFalse);
      expect(unknown.canOrderPackages, isFalse);

      final off = AppConfig.fromJson({'modules': {'purchases': false}, 'paymentModes': ['online'], 'online': {'provider': 'paymob'}});
      expect(off.canPayOnline, isFalse);
    });

    test('survives a round trip through the cache', () {
      expect(AppConfig.fromJson(_cardConfig.toJson()).canPayOnline, isTrue);
    });
  });

  test('card orders know what is left to do', () {
    final open = _order({'online': {'lastFailure': 'Insufficient funds'}});
    expect(open.needsCardPayment, isTrue);
    expect(open.cardFailure, 'Insufficient funds');
    expect(open.isPaid, isFalse);

    final paid = _order({'status': 'paid', 'online': {'cardLast4': '2346', 'needsGym': true}});
    expect(paid.isPaid, isTrue);
    expect(paid.needsGym, isTrue);
    expect(paid.cardLast4, '2346');
    expect(_order({'paymentMode': 'at_gym'}).needsCardPayment, isFalse);

    final ref = OrderRef.fromJson({'id': 'o1', 'orderNo': 'AO-1', 'status': 'pending_payment', 'paymentMode': 'online'})!;
    expect(ref.awaitingCard, isTrue);
  });

  test('the in-app browser stops at the return page and loads only https', () {
    const ret = 'https://api.forma.test/api/webhooks/paymob/gym/return';
    expect(isReturnUrl('$ret?success=true&hmac=abc', ret), isTrue);
    expect(isReturnUrl('https://evil.test/api/webhooks/paymob/gym/return', ret), isFalse);
    expect(isReturnUrl('https://api.forma.test/api/webhooks/paymob/gym', ret), isFalse);
    expect(isAllowedCheckoutUrl('https://accept.paymob.com/unifiedcheckout/'), isTrue);
    expect(isAllowedCheckoutUrl('http://accept.paymob.com/'), isFalse);
    expect(isAllowedCheckoutUrl('intent://pay#Intent;end'), isFalse);
  });

  testWidgets('paying by card adds the package', (tester) async {
    final session = _FakeCardSession(
      afterPayment: _order({'status': 'fulfilled', 'online': {'cardLast4': '2346'}}),
    )
      ..status = SessionStatus.signedIn
      ..appConfig = _cardConfig;
    await tester.pumpWidget(_app(session, CardPayScreen(order: _order({}), checkoutViewBuilder: _fakeCheckout, pollInterval: Duration.zero)));
    await tester.pumpAndSettle();

    expect(find.text('900 EGP'), findsOneWidget);
    await tester.tap(find.text('Pay 900 EGP by card'));
    await tester.pumpAndSettle();
    expect(session.checkouts, 1);
    expect(find.textContaining('FAKE PAYMOB'), findsOneWidget);
    // The provider's page sits under the ink bar.
    final roles = FormaRoles.of(tester.element(find.byType(AppBar)));
    expect(tester.widget<AppBar>(find.byType(AppBar)).backgroundColor, roles.bar);

    await tester.tap(find.textContaining('FAKE PAYMOB'));
    await tester.pumpAndSettle();
    expect(session.paid, isTrue);
    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('Your package has been added.'), findsOneWidget);
    expect(find.text('Card ending 2346'), findsOneWidget);
    // Paid: one action, Done, and no Try again.
    expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(tester.widget<AppBar>(find.byType(AppBar)).backgroundColor, isNull);
  });

  testWidgets('a declined card can be tried again, in Arabic', (tester) async {
    final session = _FakeCardSession(afterPayment: _order({'online': {'lastFailure': 'رصيد غير كافٍ'}}))
      ..status = SessionStatus.signedIn
      ..appConfig = _cardConfig;
    await tester.pumpWidget(_app(
      session,
      CardPayScreen(order: _order({}), checkoutViewBuilder: _fakeCheckout, pollInterval: Duration.zero),
      locale: const Locale('ar'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ادفع 900 جنيه بالبطاقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('FAKE PAYMOB'));
    await tester.pumpAndSettle();

    expect(find.text('لم يكتمل الدفع'), findsOneWidget);
    expect(find.text('لم تتم عملية الدفع: رصيد غير كافٍ'), findsOneWidget);
    expect(find.text('حاول مرة أخرى'), findsOneWidget);
  });

  testWidgets('Shop offers card first when the gym takes cards and pay at the gym', (tester) async {
    final session = _FakeShopSession()
      ..status = SessionStatus.signedIn
      ..appConfig = _cardConfig;
    await tester.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
    expect(find.text('How do you want to pay?'), findsOneWidget);
    expect(find.text('Pay by card now'), findsOneWidget);
    expect(find.text('Pay at the gym'), findsOneWidget);
    expect(find.text('Pay by InstaPay'), findsNothing);
  });

  testWidgets('Shop says "Buy with card" when cards are the only way', (tester) async {
    final session = _FakeShopSession()
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(
        modules: AppModules(catalog: true, purchases: true),
        paymentModes: ['online'],
        onlineProvider: 'paymob',
      );
    await tester.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await tester.pumpAndSettle();
    expect(find.text('Buy with card'), findsOneWidget);
    expect(find.text('Buy here and pay by card.'), findsOneWidget);
  });
}

class _FakeShopSession extends SessionController {

  @override
  Future<CatalogPackagePage> catalogPackagePage({String? category, String? search, int page = 1, int limit = 10}) async =>
      pageLocally(await catalogPackages(), category: category, search: search, page: page, limit: limit);

  @override
  Future<List<CatalogPackage>> catalogPackages() async => [
        CatalogPackage.fromJson({'id': 'p1', 'name': 'Gold', 'duration': '3 months', 'accessType': 'unlimited', 'price': 900}),
      ];

  @override
  Future<CatalogDropIns> catalogDropIns() async => CatalogDropIns.fromJson({'enabled': false});
}
