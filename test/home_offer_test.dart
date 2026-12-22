import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/screens/home_shell.dart';
import 'package:forma_member/ui/ui.dart';

import 'support/demo_session.dart';

class _Session extends DemoSession {
  _Session(this.slots, {this.branches = 1});
  List<Map<String, dynamic>> slots;
  final int branches;
  bool failSchedule = false;
  bool failBookings = false;
  int bookingLoads = 0;
  int schedules = 0;
  final booked = <String>[];
  MyBookings bookings = const MyBookings();

  @override
  Future<Schedule> catalogSchedule({String? branchId}) async {
    schedules++;
    if (failSchedule) throw Exception('offline');
    return Schedule.fromJson({
      'enabled': true, 'days': 7, 'slots': slots,
      'locations': [for (var i = 0; i < branches; i++) {'id': 'l$i', 'name': 'Branch $i'}],
    });
  }

  @override
  Future<MyBookings> myBookings() async {
    bookingLoads++;
    if (failBookings) throw Exception('offline');
    return bookings;
  }

  @override
  Future<MyBooking> bookSlot(String slotId, {String? paymentMode}) async {
    booked.add(slotId);
    bookings = MyBookings.fromJson({'upcoming': [_booking]});
    return bookings.upcoming.first;
  }
}

final _start = DateTime.now().add(const Duration(hours: 3));
final _booking = {
  'id': 'b1', 'slotId': 's2', 'name': 'Yoga', 'status': 'confirmed', 'coveredBy': 'package',
  'startAt': _start.toIso8601String(), 'endAt': _start.add(const Duration(hours: 1)).toIso8601String(),
};

Map<String, dynamic> _slot(String id, String name, int hours, String? bookable, {String? image, num? price}) {
  final start = DateTime.now().add(Duration(hours: hours));
  return {
    'id': id, 'name': name, 'location': {'id': 'l1', 'name': 'Nasr City'},
    'startAt': start.toIso8601String(), 'endAt': start.add(const Duration(hours: 1)).toIso8601String(),
    'capacity': 10, 'seatsLeft': 4, 'bookable': bookable, 'image': image, if (price != null) 'dropIn': {'price': price},
  };
}

/// Tall enough to draw all of Home.
void _tall(WidgetTester t, double width) {
  t.view.physicalSize = Size(width, 3000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  final slots = [
    _slot('s0', 'Full class', 1, null),
    _slot('s1', 'Boxing', 2, 'drop_in', price: 150),
    _slot('s2', 'Yoga', 3, 'package', image: 'https://x/yoga.jpg'),
  ];
  final book = find.widgetWithText(FilledButton, 'Book');

  testWidgets('nothing booked: offers the first class in the package, books it in one tap, then shows it booked', (t) async {
    _tall(t, 400);
    final s = _Session(slots);
    await t.pumpWidget(demoApp(s, const HomeShell()));
    await t.pumpAndSettle();
    expect(find.text('Yoga'), findsOneWidget);
    expect(find.text('In your package'), findsOneWidget);
    expect(find.textContaining('Nasr City'), findsOneWidget); // The member's own branch, under the greeting.
    expect(t.widget<AppImage>(find.byType(AppImage)).url, 'https://x/yoga.jpg');

    await t.ensureVisible(book);
    await t.tap(book);
    await t.pumpAndSettle();
    expect(s.booked, ['s2']);
    expect(book, findsNothing);
    expect(find.text('NEXT CLASS'), findsOneWidget);
    expect(find.text('Booked'), findsOneWidget);
  });

  testWidgets('booked, but the reload fails: the class shows as booked, not offered again', (t) async {
    _tall(t, 400);
    final s = _Session(slots);
    await t.pumpWidget(demoApp(s, const HomeShell()));
    await t.pumpAndSettle();
    s.failBookings = true;
    await t.ensureVisible(book);
    await t.tap(book);
    await t.pumpAndSettle();
    expect(s.booked, ['s2']);
    expect(book, findsNothing);
    expect(find.text('NEXT CLASS'), findsOneWidget);
  });

  testWidgets('a class that ends while Home is open makes way for the next; a scanned check-in loads Home again', (t) async {
    _tall(t, 400);
    Map<String, dynamic> at(String name, DateTime start) => {
      ..._booking, 'id': name, 'name': name,
      'startAt': start.toIso8601String(), 'endAt': start.add(const Duration(hours: 1)).toIso8601String(),
    };
    var now = _start;
    final s = _Session(slots)
      ..bookings = MyBookings.fromJson({'upcoming': [at('Yoga', _start), at('Boxing', _start.add(const Duration(hours: 5)))]});
    await withClock(Clock(() => now), () async {
      await t.pumpWidget(demoApp(s, const HomeShell()));
      await t.pumpAndSettle();
      expect(find.text('On now'), findsOneWidget);
      now = now.add(const Duration(minutes: 61));
      await t.pump(const Duration(minutes: 2));
      await t.pumpAndSettle();
      expect(find.text('On now'), findsNothing);
      expect(find.text('Boxing'), findsOneWidget);

      final loads = s.bookingLoads;
      s.classCheckIns.value++;
      await t.pumpAndSettle();
      expect(s.bookingLoads, greaterThan(loads));
    });
  });

  testWidgets('no class in the package: offers a paid one with its price, and backing out books nothing', (t) async {
    _tall(t, 400);
    final s = _Session(slots.sublist(0, 2), branches: 2);
    await t.pumpWidget(demoApp(s, const HomeShell()));
    await t.pumpAndSettle();
    expect(find.text('Boxing'), findsOneWidget);
    expect(find.text('Drop-in 150 EGP'), findsOneWidget);
    expect(find.textContaining('· Nasr City'), findsOneWidget);

    await t.ensureVisible(book);
    await t.tap(book);
    await t.pumpAndSettle();
    await t.tapAt(const Offset(5, 5)); // Outside the ways to pay.
    await t.pumpAndSettle();
    expect(s.booked, isEmpty);
    expect(t.widget<FilledButton>(book).onPressed, isNotNull);
  });

  testWidgets('nothing to book, or no answer: the plain row; a member with a booking asks for no schedule', (t) async {
    _tall(t, 400);
    final s = _Session(slots.sublist(0, 1));
    await t.pumpWidget(demoApp(s, const HomeShell()));
    await t.pumpAndSettle();
    expect(find.text("No class booked yet. See what's on."), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(demoApp(_Session(slots)..failSchedule = true, const HomeShell()));
    await t.pumpAndSettle();
    expect(find.text("No class booked yet. See what's on."), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    final has = _Session(slots)..bookings = MyBookings.fromJson({'upcoming': [_booking]});
    await t.pumpWidget(demoApp(has, const HomeShell()));
    await t.pumpAndSettle();
    expect(has.schedules, 1); // The Schedule tab's own, not Home's.
  });

  testWidgets('the gym turned the offer off: the plain row, and Home asks for no schedule', (t) async {
    _tall(t, 400);
    expect(AppConfig.fromJson({}).classOffer, isTrue); // Older servers.
    final off = AppConfig.fromJson({'classOffer': false});
    expect(AppConfig.fromJson(off.toJson()).classOffer, isFalse);

    final s = _Session(slots);
    s.appConfig = AppConfig(modules: s.appConfig.modules, classOffer: off.classOffer);
    await t.pumpWidget(demoApp(s, const HomeShell()));
    await t.pumpAndSettle();
    expect(book, findsNothing);
    expect(find.text("No class booked yet. See what's on."), findsOneWidget);
    expect(s.schedules, 1); // The Schedule tab's own.
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('the offer fits 200% text on a small phone ($lang)', (t) async {
      _tall(t, 320);
      for (final offer in [slots.sublist(2), slots.sublist(1, 2)]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(demoApp(_Session(offer, branches: 2), const HomeShell(), lang: lang, textScale: 2));
        await t.pumpAndSettle();
        expect(find.byType(FilledButton).hitTestable(), findsWidgets);
      }
    });
  }
}
