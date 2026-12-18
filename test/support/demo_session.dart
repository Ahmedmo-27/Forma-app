import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_actions.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';

import 'catalog_paging.dart';

/// A signed-in member at a gym with every module on and realistic data, for
/// screen-level checks (text scale, goldens). Nothing touches the network.
class DemoSession extends SessionController {
  DemoSession({bool guest = false, bool pt = false, super.api}) {
    status = SessionStatus.signedIn;
    appConfig = AppConfig(
      viewer: guest ? Viewer.guest : Viewer.member,
      modules: const AppModules(catalog: true, booking: true, purchases: true, requests: true),
      paymentModes: const ['online', 'instapay', 'at_gym'],
      onlineProvider: 'paymob',
      instapay: const InstapayDetails(ipa: 'gym@instapay', mobile: '01000000000', accountName: 'Mind Gym'),
      contactWhatsapp: '+20 101 234 5678',
    );
    profile = demoProfile(guest: guest, pt: pt);
  }

  @override
  Future<MemberProfile> refreshProfile() async => profile!;

  @override
  Future<CatalogPackagePage> catalogPackagePage({
    String? category,
    String? search,
    int page = 1,
    int limit = 10,
  }) async => pageLocally(await catalogPackages(), category: category, search: search, page: page, limit: limit);

  @override
  Future<List<CatalogPackage>> catalogPackages() async => [demoPackage, ...demoMorePackages];

  @override
  Future<CatalogDropIns> catalogDropIns() async => CatalogDropIns.fromJson({'enabled': false});

  @override
  Future<Schedule> catalogSchedule({String? branchId}) async => Schedule.fromJson({
    'enabled': true,
    'days': 7,
    'slots': [
      _slot('s1', 'Spinning', 7),
      _slot('s2', 'Functional strength & conditioning', 9, booking: {'id': 'b1', 'status': 'confirmed'}),
      _slot('s3', 'Yoga', 18, seats: 0, bookable: null),
    ],
  });

  @override
  Future<MyBookings> myBookings() async => const MyBookings();

  @override
  Future<List<MyOrder>> myOrders() async => [demoOrder()];

  @override
  Future<MyRequests> myRequests() async => MyRequests.fromJson({
    'requests': [],
    'freeze': {'hasPackage': true, 'canFreeze': true, 'daysLeft': 10},
  });

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async => AttendancePage.fromJson({
    'items': [
      {'id': 'a', 'at': _fixed.subtract(const Duration(days: 1)).toIso8601String(), 'kind': 'gym'},
      {
        'id': 'b',
        'at': _fixed.subtract(const Duration(days: 3)).toIso8601String(),
        'kind': 'session',
        'sessionName': 'Spinning',
      },
    ],
    'page': page,
    'limit': limit,
    'total': 2,
  });
}

/// Fixed "now" for content that ends up in goldens.
final _fixed = DateTime(2026, 12, 8, 10);

Map<String, dynamic> _slot(
  String id,
  String name,
  int hour, {
  int seats = 5,
  Map<String, dynamic>? booking,
  String? bookable = 'package',
}) {
  final now = clock.now();
  final start = DateTime(now.year, now.month, now.day + 1, hour);
  return {
    'id': id,
    'name': name,
    'location': {'id': 'l1', 'name': 'Nasr City'},
    'coaches': ['Salma'],
    'startAt': start.toUtc().toIso8601String(),
    'endAt': start.add(const Duration(minutes: 60)).toUtc().toIso8601String(),
    'capacity': 10,
    'seatsLeft': seats,
    'booking': ?booking,
    'bookable': bookable,
  };
}

/// [pt]: an active personal-training package (Home then shows the Coaching card).
MemberProfile demoProfile({bool guest = false, bool pt = false}) {
  final now = clock.now();
  return MemberProfile.fromJson({
    'member': {
      'id': 'm1',
      'name': 'Abdelrahman Mohamed',
      'username': 'mindgym.1042',
      'memberId': guest ? null : 1042,
      'systemId': 77,
      'viewer': guest ? 'guest' : 'member',
      'checkInCode': guest ? null : '1042',
      'phone': '01012345678',
      'branch': 'Nasr City',
      'coach': 'Salma',
      if (pt) 'pt': {'total': 10, 'used': 2, 'left': 8},
    },
    if (!guest)
      'currentSubscription': {
        'id': 's1',
        'packageName': 'Pro 3 months',
        'status': 'active',
        'accessType': 'sessions',
        'startDate': now.subtract(const Duration(days: 72)).toIso8601String(),
        'endDate': now.add(const Duration(days: 18, hours: 2)).toIso8601String(),
        'sessionLimit': 20,
        'sessionsUsed': 8,
        'sessionsLeft': 12,
      },
    'subscriptions': guest
        ? []
        : [
            {
              'id': 's1',
              'packageName': 'Pro 3 months',
              'status': 'active',
              'accessType': 'sessions',
              'sessionLimit': 20,
              'sessionsUsed': 8,
              'sessionsLeft': 12,
            },
          ],
  });
}

final demoPackage = CatalogPackage.fromJson({
  'id': 'p1',
  'name': 'Gold',
  'duration': '3 months',
  'accessType': 'unlimited',
  'price': 2400,
  'opensAllSessions': true,
  'freezeLimitDays': 14,
  'invitationLimit': 2,
  'ptSessions': 1,
  'sessionCredits': 3,
  'promotions': [
    {'type': 'pt_sessions', 'quantity': 2},
  ],
});

final demoMorePackages = [
  CatalogPackage.fromJson({
    'id': 'p2',
    'name': '12 sessions',
    'duration': '1 month',
    'accessType': 'sessions',
    'sessionLimit': 12,
    'price': 900,
  }),
];

MyOrder demoOrder({String mode = 'instapay', String status = 'pending_payment'}) => MyOrder.fromJson({
  'id': 'o1',
  'orderNo': 'AO-7K2Q9',
  'kind': 'package',
  'status': status,
  'paymentMode': mode,
  'amount': 2400,
  'item': {'name': 'Gold'},
  'expiresAt': _fixed.add(const Duration(days: 1)).toUtc().toIso8601String(),
  'createdAt': _fixed.toUtc().toIso8601String(),
});

/// The app around one screen, as main.dart builds it.
Widget demoApp(
  SessionController session,
  Widget home, {
  String lang = 'en',
  FormaPalette? palette,
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) => SessionScope(
  controller: session,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(lang),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: TenantTheme.build(palette ?? FormaPalette.forma, brightness: brightness),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  ),
);
