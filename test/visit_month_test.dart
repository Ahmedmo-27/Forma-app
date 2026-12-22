import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/attendance_tab.dart';
import 'package:forma_member/screens/packages_tab.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/widgets/share_month.dart';
import 'package:forma_member/widgets/visit_calendar.dart';

import 'support/demo_session.dart';

/// [visits], newest first, in pages of three whatever the app asks for.
class _Visits extends DemoSession {
  _Visits(this.visits);
  final List<DateTime> visits;
  final asked = <int>[];

  /// Pages from this one on fail.
  int failFrom = 99;

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async {
    asked.add(page);
    if (page >= failFrom) throw Exception('offline');
    return AttendancePage.fromJson({
      'items': [
        for (final v in visits.skip((page - 1) * 3).take(3)) {'id': '$v', 'at': v.toIso8601String(), 'kind': 'gym'},
      ],
      'page': page,
      'limit': 3,
      'total': visits.length,
    });
  }
}

void main() {
  final now = DateTime(2026, 12, 8, 10); // A Tuesday.
  VisitCalendar calendar(WidgetTester t) => t.widget(find.byType(VisitCalendar));

  testWidgets('the calendar loads older pages until its month is whole, then lets it be shared', (t) async {
    await withClock(Clock.fixed(now), () async {
      final s = _Visits([
        DateTime(2026, 12, 8, 9), DateTime(2026, 12, 6, 9), DateTime(2026, 12, 6, 19), //
        DateTime(2026, 12, 2, 9), DateTime(2026, 11, 20, 9), DateTime(2026, 11, 3, 9), //
        DateTime(2026, 11, 1, 9),
      ]);
      await t.pumpWidget(demoApp(s, const Scaffold(body: AttendanceTab())));
      await t.pumpAndSettle();
      expect(s.asked, [1, 2]); // Page 2 reaches November, so December is whole.
      expect(calendar(t).days, {8, 6, 2});
      expect((calendar(t).onNext, calendar(t).onShare == null), (null, false));

      await t.tap(find.byTooltip('Previous month'));
      await t.pumpAndSettle();
      expect(s.asked, [1, 2, 3]);
      expect(calendar(t).days, {20, 3, 1});
      expect(calendar(t).onPrevious, isNull); // Nothing before the first visit.
      expect(find.bySemanticsLabel('3 days trained, November 2026'), findsOneWidget);
    });
  });

  testWidgets('a month that could not load says so in the calendar, not "0 days"', (t) async {
    await withClock(Clock.fixed(now), () async {
      final s = _Visits([
        for (final d in [8, 6, 2]) DateTime(2026, 12, d, 9),
        for (final d in [20, 3, 1]) DateTime(2026, 11, d, 9),
      ])..failFrom = 2;
      await t.pumpWidget(demoApp(s, const Scaffold(body: AttendanceTab())));
      await t.pumpAndSettle();
      final retry = find.descendant(of: find.byType(VisitCalendar), matching: find.text('Try again'));
      expect(retry, findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('days trained')), findsNothing);
      s.failFrom = 99;
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(find.text('Try again'), findsNothing);
      expect(find.bySemanticsLabel('3 days trained, December 2026'), findsOneWidget);
    });
  });

  testWidgets('swiping the badges loads no more check-ins', (t) async {
    t.view.physicalSize = const Size(400, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await withClock(Clock.fixed(now), () async {
      // December is whole on page 1; more pages follow.
      final s = _Visits([
        DateTime(2026, 12, 8, 9), DateTime(2026, 12, 6, 9), DateTime(2026, 11, 20, 9), //
        for (var d = 19; d > 0; d--) DateTime(2026, 11, d, 9),
      ]);
      await t.pumpWidget(demoApp(s, const Scaffold(body: AttendanceTab())));
      await t.pumpAndSettle();
      expect(s.asked, [1]);
      final badges = find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal);
      await t.drag(badges, const Offset(-3000, 0), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(s.asked, [1]);
    });
  });

  testWidgets('no access to the camera says so, not that the picture is broken', (t) async {
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(
        body: ShareMonthSheet(
          month: now,
          stats: const [(12, 'Gym visits')],
          pick: (_) async => throw PlatformException(code: 'camera_access_denied'),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await t.tap(find.text('Take photo'));
    await t.pumpAndSettle();
    expect(find.textContaining('Allow access in Settings'), findsOneWidget);
  });

  testWidgets('weeks start on Saturday', (t) async {
    await t.pumpWidget(demoApp(DemoSession(), Scaffold(body: VisitCalendar(month: now, today: now, days: const {5}))));
    // 5 December 2026 is a Saturday: first in its row, with Friday the 11th last.
    expect(t.getCenter(find.text('5')).dy, t.getCenter(find.text('11')).dy);
    expect(t.getCenter(find.text('5')).dx, lessThan(t.getCenter(find.text('6')).dx));
    expect(t.getCenter(find.text('4')).dy, lessThan(t.getCenter(find.text('5')).dy));
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('calendar, packages and the share sheet fit 200% text on a small phone ($lang)', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await withClock(Clock.fixed(now), () async {
        final s = _Visits([now, DateTime(2026, 11, 2)]);
        await t.pumpWidget(demoApp(s, const Scaffold(body: AttendanceTab()), lang: lang, textScale: 2));
        await t.pumpAndSettle();
        await t.pumpWidget(demoApp(s, const Scaffold(body: PackagesTab()), lang: lang, textScale: 2));
        await t.pumpAndSettle();
        await t.pumpWidget(demoApp(
          s,
          Scaffold(body: ShareMonthSheet(month: now, days: const {1, 8}, stats: const [(12, 'Gym visits'), (9, 'Weeks in a row')], records: Future.value(3))),
          lang: lang,
          textScale: 2,
        ));
        await t.pumpAndSettle();
      });
    });
  }

  testWidgets('sharing sends one PNG, the same size on every phone', (t) async {
    Uint8List? sent;
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(body: ShareMonthSheet(month: now, stats: const [(12, 'Gym visits')], send: (png) async => sent = png)),
    ));
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(find.text('Share'));
      for (var i = 0; i < 100 && sent == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final image = (await (await ui.instantiateImageCodec(sent!)).getNextFrame()).image;
      expect((image.width, image.height), (1080, 1920));
    });
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNotNull);
  });

  testWidgets('an own photo goes behind the numbers; an unreadable one keeps the gym colours', (t) async {
    var file = Uint8List.fromList([1, 2, 3]);
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(body: ShareMonthSheet(month: now, stats: const [(12, 'Gym visits')], pick: (_) async => file)),
    ));
    await t.pumpAndSettle();
    Future<void> choose() async {
      await t.runAsync(() async {
        await t.tap(find.text('Choose photo'));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await t.pumpAndSettle();
    }

    await choose();
    expect((find.byType(BrandBlock).evaluate().length, find.byType(AppAlert).evaluate().length), (1, 1));

    file = File('design-system/next_class_photo.png').readAsBytesSync();
    await choose();
    expect((find.byType(BrandBlock).evaluate().length, find.byType(AppAlert).evaluate().length), (0, 0));

    await t.tap(find.text('Gym colours'));
    await t.pumpAndSettle();
    expect(find.byType(BrandBlock), findsOneWidget);
  });

  testWidgets('a drag moves the photo and leaves the sheet open; the photo never uncovers an edge', (t) async {
    // Tall sheet, as on a phone; twice as tall as wide so there is room to move up and down.
    final photo = await t.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xFF00FF00), BlendMode.src);
      final image = await recorder.endRecording().toImage(100, 400);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => ShareMonthSheet(month: now, stats: const [(1, 'Gym visits')], pick: (_) async => photo),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(find.text('Choose photo'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await t.pumpAndSettle();
    double top() => t.widget<InteractiveViewer>(find.byType(InteractiveViewer)).transformationController!.value.getTranslation().y;
    // 360 wide makes it 1440 tall, centred over 640.
    expect(top(), -400);
    Future<void> drag(double dy) async {
      final g = await t.startGesture(t.getCenter(find.byType(InteractiveViewer)));
      for (var i = 0; i < 20; i++) {
        await g.moveBy(Offset(0, dy / 20));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await t.pumpAndSettle();
    }

    await drag(60);
    expect(find.byType(ShareMonthSheet), findsOneWidget);
    expect(top(), inExclusiveRange(-400, 0));
    for (var i = 0; i < 6; i++) {
      await drag(250);
    }
    expect(find.byType(ShareMonthSheet), findsOneWidget);
    expect(top(), closeTo(0, .01));
  });

  testWidgets('see-through has no background, says it was saved, and closes', (t) async {
    Uint8List? saved;
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => ShareMonthSheet(month: now, days: const {1}, stats: const [(1, 'Gym visits')], send: (png) async => saved = png),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('See-through'));
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(find.text('Save to photos'));
      for (var i = 0; i < 100 && saved == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final image = (await (await ui.instantiateImageCodec(saved!)).getNextFrame()).image;
      final pixels = (await image.toByteData())!;
      expect(pixels.getUint8(3), 0); // The corner's alpha: the preview's dark backing is not in the picture.
    });
    await t.pumpAndSettle();
    expect(find.byType(ShareMonthSheet), findsNothing);
    expect(find.textContaining('Saved to your photos'), findsOneWidget);
  });

  testWidgets('a failed share closes the sheet and says so', (t) async {
    await t.pumpWidget(demoApp(
      DemoSession(),
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => ShareMonthSheet(month: now, stats: const [(1, 'Gym visits')], send: (_) => throw Exception('no')),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(find.text('Share'));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await t.pumpAndSettle();
    expect(find.byType(ShareMonthSheet), findsNothing);
    expect(find.text('Could not share the picture. Try again.'), findsOneWidget);
  });

  testWidgets('only the package in use is a pass', (t) async {
    Map<String, dynamic> sub(String status) => {
      'id': status, 'packageName': status, 'status': status, 'accessType': 'sessions',
      'sessionLimit': 10, 'sessionsUsed': 4, 'sessionsLeft': 6,
      'endDate': now.add(const Duration(days: 5)).toIso8601String(),
    };
    final s = DemoSession()
      ..profile = MemberProfile.fromJson({
        'member': {'id': 'm1', 'name': 'A'},
        'subscriptions': [sub('active'), sub('upcoming'), sub('expired')],
      });
    t.view.physicalSize = const Size(400, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await withClock(Clock.fixed(now), () async {
      await t.pumpWidget(demoApp(s, const Scaffold(body: PackagesTab())));
      await t.pumpAndSettle();
    });
    expect(find.ancestor(of: find.text('active'), matching: find.byType(BrandBlock)), findsOneWidget);
    expect(find.byType(BrandBlock), findsOneWidget);
    expect(find.ancestor(of: find.text('upcoming'), matching: find.byType(SurfaceCard)), findsOneWidget);
    expect(find.ancestor(of: find.text('expired'), matching: find.byType(SurfaceCard)), findsNothing);
    expect(find.text('DAYS LEFT'), findsOneWidget);
  });
}
