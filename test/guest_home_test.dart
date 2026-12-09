import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/guest_home_tab.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';

SessionController _guest({String? whatsapp}) => SessionController()
  ..status = SessionStatus.signedIn
  ..appConfig = AppConfig(
    viewer: Viewer.guest,
    modules: const AppModules(catalog: true),
    contactWhatsapp: whatsapp,
  )
  ..profile = MemberProfile.fromJson({
    'member': {'id': 'g1', 'name': 'Sara Ali', 'viewer': 'guest', 'systemId': 77},
    'subscriptions': [],
  });

Widget _app(SessionController s, List<String> tabs, ValueChanged<String> select, {String lang = 'en'}) => SessionScope(
      controller: s,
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
        home: Scaffold(body: ShellNavigator(tabIds: tabs, select: select, child: const GuestHomeTab())),
      ),
    );

void main() {
  test('WhatsApp links use the international number', () {
    expect(whatsappUri('01012345678').toString(), 'https://wa.me/201012345678');
    expect(whatsappUri('+20 101 234 5678').toString(), 'https://wa.me/201012345678');
    expect(whatsappUri('0020 1012345678').toString(), 'https://wa.me/201012345678');
    expect(whatsappUri('123'), isNull);
  });

  testWidgets('with a shop, the welcome block sends the guest there', (t) async {
    final picked = <String>[];
    await t.pumpWidget(_app(_guest(whatsapp: '01012345678'), ['welcome', 'shop', 'schedule', 'account'], picked.add));
    await t.pumpAndSettle();

    expect(find.text('Hi, Sara'), findsOneWidget);
    await t.tap(find.text('Browse packages'));
    await t.tap(find.text('See the class schedule'));
    expect(picked, ['shop', 'schedule']);
    expect(find.text('Message the gym on WhatsApp'), findsOneWidget);
  });

  testWidgets('without a shop, there is no button and reception is the way in (Arabic)', (t) async {
    await t.pumpWidget(_app(_guest(), ['welcome', 'account'], (_) {}, lang: 'ar'));
    await t.pumpAndSettle();

    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('زُر الاستقبال'), findsOneWidget);
    expect(find.text('كيف تشترك'), findsOneWidget);
    expect(find.byType(ListRow), findsOneWidget);
  });

  test('guests get Welcome first, then Shop when the catalog is on', () {
    final tabs = shellTabsFor(const AppConfig(viewer: Viewer.guest, modules: AppModules(catalog: true)));
    expect(tabs.take(2).map((t) => t.id), ['welcome', 'shop']);
  });
}
