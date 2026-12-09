import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/screens/instapay_pay_screen.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'support/catalog_paging.dart';

const _instapayJson = {
  'ipa': 'gym@instapay',
  'mobile': '01000000000',
  'accountName': 'Mind Gym',
  'paymentLink': 'https://ipn.eg/S/gym',
  'instructions': null,
  'proofWithinHours': 12,
};

const _instapayConfig = AppConfig(
  modules: AppModules(catalog: true, purchases: true),
  paymentModes: ['instapay'],
  instapay: InstapayDetails(ipa: 'gym@instapay', mobile: '01000000000', accountName: 'Mind Gym', paymentLink: 'https://ipn.eg/S/gym'),
);

MyOrder _order(Map<String, dynamic> over) => MyOrder.fromJson({
      'id': 'o1',
      'orderNo': 'AO-7K2Q9',
      'kind': 'package',
      'status': 'pending_payment',
      'paymentMode': 'instapay',
      'amount': 900,
      'item': {'name': 'Gold'},
      'expiresAt': '2026-12-08T10:00:00Z',
      'createdAt': '2026-12-07T10:00:00Z',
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

/// A tall phone screen, so the whole payment page is built.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  group('InstaPay config', () {
    test('reads the details and offers InstaPay only with purchases on', () {
      final c = AppConfig.fromJson({
        'modules': {'purchases': true},
        'paymentModes': ['instapay'],
        'instapay': _instapayJson,
      });
      expect(c.canPayInstapay, isTrue);
      expect(c.canPayAtGym, isFalse);
      expect(c.canOrderPackages, isTrue);
      expect(c.instapay!.ipa, 'gym@instapay');
      expect(c.instapay!.proofWithinHours, 12);

      final off = AppConfig.fromJson({'modules': {'purchases': false}, 'paymentModes': ['instapay'], 'instapay': _instapayJson});
      expect(off.canPayInstapay, isFalse);
      expect(AppConfig.fromJson({'modules': {'purchases': true}, 'paymentModes': ['instapay']}).canPayInstapay, isFalse);
    });

    test('ignores a payment link that is not https', () {
      final d = InstapayDetails.fromJson({'paymentLink': 'javascript:alert(1)', 'ipa': ' '});
      expect(d.paymentLink, isNull);
      expect(d.ipa, isNull);
    });

    test('survives a round trip through the cache', () {
      final again = AppConfig.fromJson(_instapayConfig.toJson());
      expect(again.canPayInstapay, isTrue);
      expect(again.instapay!.accountName, 'Mind Gym');
    });
  });

  test('names an upload by its content', () {
    expect(imageExtension([0xFF, 0xD8, 0xFF, 0xE0]), 'jpg');
    expect(imageExtension([0x89, 0x50, 0x4E, 0x47, 0x0D]), 'png');
    expect(imageExtension([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]), 'webp');
    expect(imageExtension([0x00, 0x00, 0x00, 0x18, 0x66, 0x74, 0x79, 0x70]), isNull); // HEIC
    expect(imageExtension([]), isNull);
  });

  group('InstaPay orders', () {
    test('know what the member has left to do', () {
      final waiting = _order({});
      expect(waiting.needsProof, isTrue);
      expect(waiting.isInProgress, isTrue);

      final checking = _order({'status': 'awaiting_verification', 'proofUploadedAt': '2026-12-07T11:00:00Z'});
      expect(checking.needsProof, isFalse);
      expect(checking.isOpen, isFalse);
      expect(checking.isInProgress, isTrue);
      expect(checking.proofUploadedAt, isNotNull);

      final rejected = _order({'rejectionReason': 'Amount does not match'});
      expect(rejected.needsProof, isTrue);
      expect(rejected.rejectionReason, 'Amount does not match');

      final atGym = _order({'paymentMode': 'at_gym'});
      expect(atGym.needsProof, isFalse);
    });
  });

  testWidgets('the payment screen shows the amount, reference and where to send it', (tester) async {
    _phone(tester);
    final session = SessionController()
      ..status = SessionStatus.signedIn
      ..appConfig = _instapayConfig;
    await tester.pumpWidget(_app(session, InstapayPayScreen(order: _order({}))));
    await tester.pumpAndSettle();
    expect(find.text('900 EGP'), findsOneWidget);
    expect(find.text('AO-7K2Q9'), findsOneWidget);
    expect(find.text('gym@instapay'), findsOneWidget);
    expect(find.text('01000000000'), findsOneWidget);
    expect(find.text('Mind Gym'), findsOneWidget);
    expect(find.text('Open InstaPay'), findsOneWidget);
    // The upload action is pinned under the page, always on screen.
    expect(find.widgetWithText(InkWell, 'Send screenshot'), findsOneWidget);
  });

  testWidgets('a rejected screenshot shows the reason and asks for a new one, in Arabic', (tester) async {
    _phone(tester);
    final session = SessionController()
      ..status = SessionStatus.signedIn
      ..appConfig = _instapayConfig;
    await tester.pumpWidget(_app(
      session,
      InstapayPayScreen(order: _order({'rejectionReason': 'المبلغ غير مطابق'})),
      locale: const Locale('ar'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('لم يتمكن الجيم من قبول لقطة الشاشة: المبلغ غير مطابق'), findsOneWidget);
    expect(find.text('إرسال لقطة شاشة جديدة'), findsOneWidget);
    // The pay step of the stepper shows it failed.
    expect(tester.widget<OrderStepper>(find.byType(OrderStepper)).errorAt, 1);
  });

  testWidgets('once sent, the screen only shows the check is under way', (tester) async {
    final session = SessionController()
      ..status = SessionStatus.signedIn
      ..appConfig = _instapayConfig;
    await tester.pumpWidget(_app(session, InstapayPayScreen(order: _order({'status': 'awaiting_verification'}))));
    await tester.pumpAndSettle();

    expect(find.text('Screenshot sent. The gym is checking your payment.'), findsOneWidget);
    // "Send screenshot" stays only as a done step of the stepper, not as an action.
    expect(find.widgetWithText(InkWell, 'Send screenshot'), findsNothing);
    expect(find.text('gym@instapay'), findsNothing);
    expect(tester.widget<OrderStepper>(find.byType(OrderStepper)).current, 2);
  });

  testWidgets('Shop offers "Buy with InstaPay" when it is the only way to pay', (tester) async {
    final session = _FakeShopSession()
      ..status = SessionStatus.signedIn
      ..appConfig = _instapayConfig;
    await tester.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await tester.pumpAndSettle();

    expect(find.text('Buy with InstaPay'), findsOneWidget);
    expect(find.text('Buy here and pay by InstaPay.'), findsOneWidget);
  });

  testWidgets('Shop asks how to pay when the gym takes both', (tester) async {
    final session = _FakeShopSession()
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(
        modules: AppModules(catalog: true, purchases: true),
        paymentModes: ['at_gym', 'instapay'],
        instapay: InstapayDetails(ipa: 'gym@instapay'),
      );
    await tester.pumpWidget(_app(session, const Scaffold(body: ShopTab())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
    expect(find.text('How do you want to pay?'), findsOneWidget);
    expect(find.text('Pay at the gym'), findsOneWidget);
    expect(find.text('Pay by InstaPay'), findsOneWidget);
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
