import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/attendance_tab.dart';
import 'package:forma_member/screens/my_actions_tabs.dart';
import 'package:forma_member/screens/packages_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:forma_member/widgets/visit_calendar.dart';

Map<String, dynamic> _order(String id, String status, String mode, {Map<String, dynamic>? online, String? rejection}) => {
      'id': id, 'orderNo': 'AO-$id', 'kind': 'package', 'status': status, 'paymentMode': mode, 'amount': 900,
      'item': {'name': 'Gold $id'}, 'createdAt': DateTime.now().toIso8601String(),
      'online': ?online, 'rejectionReason': ?rejection,
    };

class _Session extends SessionController {
  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> checkIns = [];
  int total = 0;
  Map<String, dynamic> requests = {'requests': [], 'freeze': {'hasPackage': true, 'canFreeze': true, 'daysLeft': 10}};

  @override
  Future<List<MyOrder>> myOrders() async => orders.map(MyOrder.fromJson).toList();

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async =>
      AttendancePage.fromJson({'items': checkIns, 'page': page, 'limit': limit, 'total': total});

  @override
  Future<MyRequests> myRequests() async => MyRequests.fromJson(requests);
}

Widget _app(SessionController session, Widget body, {String lang = 'en'}) => SessionScope(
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
        home: Scaffold(body: body),
      ),
    );

_Session _session() => _Session()
  ..status = SessionStatus.signedIn
  ..appConfig = const AppConfig(modules: AppModules(purchases: true, requests: true));

void main() {
  testWidgets('an open order at the gym shows its code big and is on the pay step', (t) async {
    final s = _session()..orders = [_order('1', 'pending_payment', 'at_gym')];
    await t.pumpWidget(_app(s, const MyOrdersView()));
    await t.pumpAndSettle();

    expect(find.byType(OrderCode), findsOneWidget);
    final stepper = t.widget<OrderStepper>(find.byType(OrderStepper));
    expect((stepper.steps.length, stepper.current, stepper.errorAt), (3, 1, null));
  });

  testWidgets('InstaPay orders have a gym-check step; a rejected screenshot fails the pay step', (t) async {
    final s = _session()
      ..orders = [
        _order('1', 'awaiting_verification', 'instapay'),
        _order('2', 'pending_payment', 'instapay', rejection: 'Wrong amount'),
      ];
    await t.pumpWidget(_app(s, const MyOrdersView()));
    await t.pumpAndSettle();

    final steppers = t.widgetList<OrderStepper>(find.byType(OrderStepper)).toList();
    expect((steppers[0].steps.length, steppers[0].current), (4, 2));
    expect(steppers[1].errorAt, 1);
    expect(find.text('Gym checks'), findsNWidgets(2));
  });

  testWidgets('closed orders get no stepper and no big code', (t) async {
    final s = _session()..orders = [_order('1', 'cancelled', 'at_gym'), _order('2', 'expired', 'online')];
    await t.pumpWidget(_app(s, const MyOrdersView()));
    await t.pumpAndSettle();
    expect(find.byType(OrderStepper), findsNothing);
    expect(find.byType(OrderCode), findsNothing);
  });

  testWidgets('check-ins are grouped by month with a count once the month is complete', (t) async {
    // Tall enough for both months, below the calendar and the badges.
    t.view.physicalSize = const Size(800, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 2, 9);
    final lastMonth = DateTime(now.year, now.month - 1, 20, 9);
    final s = _session()
      ..checkIns = [
        {'id': 'a', 'at': thisMonth.toIso8601String(), 'kind': 'gym'},
        {'id': 'b', 'at': thisMonth.toIso8601String(), 'kind': 'session', 'sessionName': 'Spin'},
        {'id': 'c', 'at': lastMonth.toIso8601String(), 'kind': 'pt'},
      ]
      ..total = 3;
    await t.pumpWidget(_app(s, const AttendanceTab()));
    await t.pumpAndSettle();

    expect(find.byType(ListGroup), findsNWidgets(2));
    // The month counts; the calendar has a 1 and a 2 of its own.
    Finder count(String n) => find.byElementPredicate((e) =>
        e.widget is Text && (e.widget as Text).data == n && e.findAncestorWidgetOfExactType<VisitCalendar>() == null);
    expect(count('2'), findsOneWidget);
    expect(count('1'), findsOneWidget);
    expect(find.text('Spin'), findsOneWidget);
  });

  testWidgets('requests: freeze and PT are rows; a waiting request disables its row', (t) async {
    final s = _session()
      ..requests = {
        'requests': [
          {'id': 'r1', 'type': 'pt_session', 'status': 'pending', 'createdAt': DateTime.now().toIso8601String()},
        ],
        'freeze': {'hasPackage': true, 'canFreeze': true, 'daysLeft': 10},
      };
    await t.pumpWidget(_app(s, const MyRequestsView()));
    await t.pumpAndSettle();

    final rows = t.widgetList<ListRow>(find.byType(ListRow)).toList();
    expect(rows[0].onTap, isNotNull); // freeze
    expect(rows[1].onTap, isNull); // PT already waiting
    expect(find.byType(StatusChip), findsOneWidget);
  });

  testWidgets('a session package shows its stat and segmented bar', (t) async {
    final s = _session()
      ..profile = MemberProfile.fromJson({
        'member': {'id': 'm1', 'name': 'Ahmed'},
        'subscriptions': [
          {'id': 's1', 'packageName': '12 sessions', 'status': 'active', 'accessType': 'sessions',
           'sessionLimit': 12, 'sessionsUsed': 4, 'sessionsLeft': 8},
        ],
      });
    await t.pumpWidget(_app(s, const PackagesTab(), lang: 'ar'));
    await t.pumpAndSettle();

    expect(find.text('8/12'), findsOneWidget);
    final bar = t.widget<SegmentedBar>(find.byType(SegmentedBar));
    expect((bar.total, bar.filled), (12, 8));
  });
}
