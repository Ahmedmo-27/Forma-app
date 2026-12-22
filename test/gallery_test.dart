import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/gallery.dart';
import 'package:forma_member/screens/gallery_screen.dart';
import 'package:forma_member/screens/schedule_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/widgets/gallery_section.dart';

class _FakeSession extends SessionController {
  _FakeSession(this.answer);
  GymGallery answer;
  int calls = 0;
  bool fail = false;

  @override
  Future<GymGallery> gallery() async {
    calls++;
    if (fail) throw Exception('offline');
    return answer;
  }
}

Widget _app(SessionController session, {Widget? home}) => SessionScope(
  controller: session,
  child: MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: TenantTheme.build(FormaPalette.forma),
    home: home ?? const Scaffold(body: SingleChildScrollView(child: GallerySection())),
  ),
);

final _gallery = GymGallery.fromJson({
  'enabled': true,
  'branches': [
    {
      'id': 'b1',
      'name': 'Maadi',
      'photos': [
        {'id': 'p1', 'url': 'https://x/1.jpg'},
        {'id': 'p2', 'url': 'https://x/2.jpg'},
      ],
    },
    {'id': 'b2', 'name': 'Empty', 'photos': []},
    {
      'id': 'b3',
      'name': 'Zayed',
      'photos': [
        {'id': 'p3', 'url': 'https://x/3.jpg'},
      ],
    },
  ],
});

void main() {
  test('gallery keeps branches with photos, and is empty when the gym turned it off', () {
    expect(_gallery.branches.map((b) => b.name), ['Maadi', 'Zayed']);
    expect(_gallery.branches.first.photos, ['https://x/1.jpg', 'https://x/2.jpg']);
    final off = GymGallery.fromJson({
      'enabled': false,
      'branches': [
        {
          'id': 'b1',
          'name': 'Maadi',
          'photos': [
            {'id': 'p1', 'url': 'https://x/1.jpg'},
          ],
        },
      ],
    });
    expect(off.isEmpty, isTrue);
  });

  test('schedule slots: pictures on unless the server says off; class photo parsed', () {
    Map<String, dynamic> slot(Map<String, dynamic> extra) => {
      'id': 's1',
      'name': 'Yoga',
      'startAt': '2026-12-22T08:00:00Z',
      'endAt': '2026-12-22T09:00:00Z',
      ...extra,
    };
    expect(ScheduleSlot.fromJson(slot({})).pictures, isTrue);
    expect(ScheduleSlot.fromJson(slot({'pictures': false})).pictures, isFalse);
    expect(ScheduleSlot.fromJson(slot({'image': 'https://x/yoga.jpg'})).image, 'https://x/yoga.jpg');
    // Look: older servers send only `pictures`.
    expect(ScheduleSlot.fromJson(slot({})).look, 'pictures');
    expect(ScheduleSlot.fromJson(slot({'pictures': false})).look, 'plain');
    expect(ScheduleSlot.fromJson(slot({'look': 'icons', 'pictures': true})).look, 'icons');
    // Icon: the gym's choice, else picked from the name; an unknown key falls back to the name.
    expect(classIconFor(ScheduleSlot.fromJson(slot({}))), Icons.self_improvement_rounded);
    expect(classIconFor(ScheduleSlot.fromJson(slot({'icon': 'hiit'}))), Icons.bolt_rounded);
    expect(classIconFor(ScheduleSlot.fromJson(slot({'icon': 'rocket'}))), Icons.self_improvement_rounded);
  });

  testWidgets('Home shows a cover per branch and opens the gallery', (t) async {
    final session = _FakeSession(_gallery)
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(gallery: true);
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();

    expect(find.text('GALLERY'), findsOneWidget);
    expect(find.text('Maadi'), findsOneWidget);
    expect(find.text('2 photos'), findsOneWidget);
    expect(find.text('Empty'), findsNothing);

    await t.tap(find.text('Zayed'));
    await t.pumpAndSettle();
    expect(find.byType(GalleryScreen), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Zayed'), findsOneWidget);
    expect(find.bySemanticsLabel('Photo 1 of 1'), findsOneWidget);
  });

  testWidgets('a failed gallery loads with the next reload; the same photos keep their links until those are old', (t) async {
    GymGallery signed(String sig) => GymGallery(
      branches: [
        GalleryBranch(id: 'b1', name: 'Maadi', photos: ['https://x/1.jpg?sig=$sig']),
      ],
    );
    final session = _FakeSession(signed('a'))
      ..fail = true
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(gallery: true);
    var now = DateTime(2026, 12, 22, 8);
    Future<void> show(int reloads) => withClock(Clock(() => now), () async {
      await t.pumpWidget(_app(session, home: Scaffold(body: GallerySection(reloads: reloads))));
      await t.pumpAndSettle();
    });
    String link() => t.widget<AppImage>(find.byType(AppImage)).url;

    await show(0);
    expect(find.text('Maadi'), findsNothing);
    session.fail = false;
    await show(1);
    expect(link(), endsWith('sig=a'));

    session.answer = signed('b');
    await show(2);
    expect(link(), endsWith('sig=a'));
    now = now.add(const Duration(hours: 13));
    await show(3);
    expect(link(), endsWith('sig=b'));
  });

  testWidgets('a zoomed photo is dragged, not swiped to the next one', (t) async {
    await t.pumpWidget(_app(_FakeSession(_gallery), home: const GalleryViewer(title: 'Maadi', photos: ['https://x/1.jpg', 'https://x/2.jpg'])));
    await t.pumpAndSettle();
    final center = t.getCenter(find.byType(PageView));
    final a = await t.startGesture(center - const Offset(0, 40));
    final b = await t.startGesture(center + const Offset(0, 40));
    await a.moveBy(const Offset(0, -120));
    await b.moveBy(const Offset(0, 120));
    await a.up();
    await b.up();
    await t.pumpAndSettle();
    final zoom = t.widget<InteractiveViewer>(find.byType(InteractiveViewer)).transformationController!;
    expect(zoom.value.getMaxScaleOnAxis(), greaterThan(1.5));

    final before = zoom.value.getTranslation().x;
    await t.dragFrom(center, const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(find.text('Photo 1 of 2'), findsOneWidget);
    expect(zoom.value.getTranslation().x, lessThan(before));

    zoom.value = Matrix4.identity();
    await t.pump();
    await t.dragFrom(center, const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(find.text('Photo 2 of 2'), findsOneWidget);
  });

  testWidgets('screen readers can open a cover and a photo', (t) async {
    final session = _FakeSession(_gallery)
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig(gallery: true);
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();
    t.semantics.tap(find.semantics.byLabel('Maadi, 2 photos'));
    await t.pumpAndSettle();
    expect(find.byType(GalleryScreen), findsOneWidget);
    t.semantics.tap(find.semantics.byLabel('Photo 2 of 2'));
    await t.pumpAndSettle();
    expect(find.byType(GalleryViewer), findsOneWidget);
  });

  testWidgets('nothing shows and nothing is asked while the gym has the Gallery off', (t) async {
    final session = _FakeSession(_gallery)
      ..status = SessionStatus.signedIn
      ..appConfig = const AppConfig();
    await t.pumpWidget(_app(session));
    await t.pumpAndSettle();

    expect(session.calls, 0);
    expect(find.text('GALLERY'), findsNothing);
  });
}
