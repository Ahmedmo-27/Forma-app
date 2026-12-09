import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/screens/shop_tab.dart';
import 'package:forma_member/state/package_pager.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';

import 'support/catalog_paging.dart';

CatalogPackage _pkg(int i, String? category, num price) => CatalogPackage.fromJson({
  'id': 'p$i',
  'name': '${category ?? 'Plain'} pack $i',
  'category': category,
  'duration': '1 month',
  'accessType': 'unlimited',
  'price': price,
});

/// 23 strength packages, 2 yoga, 1 without a category.
final _catalog = [
  for (var i = 0; i < 23; i++) _pkg(i, 'Strength', 500 + i * 10),
  _pkg(100, 'Yoga', 300),
  _pkg(101, 'Yoga', 450),
  _pkg(102, null, 200),
];

class _Session extends SessionController {
  _Session(this.all);
  final List<CatalogPackage> all;
  final calls = <String>[];

  @override
  Future<CatalogPackagePage> catalogPackagePage({
    String? category,
    String? search,
    int page = 1,
    int limit = 10,
  }) async {
    calls.add('${category ?? '*'}|${search ?? ''}|$page');
    return pageLocally(all, category: category, search: search, page: page, limit: limit);
  }

  @override
  Future<CatalogDropIns> catalogDropIns() async => CatalogDropIns.fromJson({'enabled': false});
}

Widget _app(SessionController session) => SessionScope(
  controller: session,
  child: MaterialApp(
    locale: const Locale('en'),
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
);

void main() {
  testWidgets('opens on category tiles with counts and lowest prices', (tester) async {
    await tester.pumpWidget(_app(_Session(_catalog)));
    await tester.pumpAndSettle();

    expect(find.text('BROWSE BY CATEGORY'), findsOneWidget);
    expect(find.text('All packages'), findsOneWidget);
    expect(find.text('26 packages'), findsOneWidget);
    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('23 packages'), findsOneWidget);
    expect(find.text('From 500 EGP'), findsOneWidget);
    expect(find.text('Yoga'), findsOneWidget);
    expect(find.text('From 300 EGP'), findsOneWidget);
    expect(find.text('Other packages'), findsOneWidget);
    // No package cards until a category is opened.
    expect(find.text('Strength pack 0'), findsNothing);
  });

  testWidgets('a category loads a page at a time as you scroll', (tester) async {
    final session = _Session(_catalog);
    await tester.pumpWidget(_app(session));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Strength'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 10 of 23'), findsOneWidget);
    expect(find.text('Strength pack 0'), findsOneWidget);
    expect(session.calls.last, 'Strength||1');

    // Scroll to the end until every page has loaded.
    for (var i = 0; i < 20 && !find.text('Strength pack 22').evaluate().isNotEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
    }
    expect(find.text('Strength pack 22'), findsOneWidget);
    expect(session.calls.where((c) => c.startsWith('Strength|')), ['Strength||1', 'Strength||2', 'Strength||3']);
    expect(find.text('Yoga pack 100'), findsNothing);
  });

  testWidgets('search narrows the list', (tester) async {
    final session = _Session(_catalog);
    await tester.pumpWidget(_app(session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All packages'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'yoga');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Yoga pack 100'), findsOneWidget);
    expect(find.text('Yoga pack 101'), findsOneWidget);
    expect(find.text('Strength pack 0'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No packages match your search.'), findsOneWidget);
  });

  testWidgets('one category: packages listed in Shop itself, paged', (tester) async {
    final session = _Session([for (var i = 0; i < 12; i++) _pkg(i, null, 100 + i)]);
    await tester.pumpWidget(_app(session));
    await tester.pumpAndSettle();
    expect(find.text('BROWSE BY CATEGORY'), findsNothing);
    expect(find.text('Plain pack 0'), findsOneWidget);
    for (var i = 0; i < 10 && find.text('Plain pack 11').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
    }
    expect(find.text('Plain pack 11'), findsOneWidget);
    expect(session.calls, ['*||1', '*||2']);
  });

  test('pager drops an older answer when a newer refresh started', () async {
    final pending = <int, Future<CatalogPackagePage>>{};
    var n = 0;
    final pager = PackagePager(({String? category, String? search, required int page}) {
      final id = ++n;
      return pending[id] = Future.delayed(
        Duration(milliseconds: id == 1 ? 50 : 1),
        () => pageLocally(_catalog, search: search, page: page),
      );
    });
    final first = pager.refresh(search: 'strength');
    final second = pager.refresh(search: 'yoga');
    await Future.wait([first, second]);
    expect(pager.items.map((p) => p.name), ['Yoga pack 100', 'Yoga pack 101']);
    pager.dispose();
  });
}
