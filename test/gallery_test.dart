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
import 'package:forma_member/widgets/gallery_section.dart';

class _FakeSession extends SessionController {
  _FakeSession(this.answer);
  final GymGallery answer;
  int calls = 0;

  @override
  Future<GymGallery> gallery() async {
    calls++;
    return answer;
  }
}

Widget _app(SessionController session) => SessionScope(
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
    home: const Scaffold(body: SingleChildScrollView(child: GallerySection())),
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
