import 'package:clock/clock.dart';

import 'catalog.dart';

DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value.toString())?.toLocal();
int? _int(dynamic value) => value == null ? null : (value is num ? value.toInt() : int.tryParse('$value'));

/// GET /api/member-portal/me
class MemberProfile {
  const MemberProfile({
    required this.member,
    required this.subscriptions,
    this.currentSubscription,
  });

  final Member member;
  final Subscription? currentSubscription;
  final List<Subscription> subscriptions;

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    final subs = (json['subscriptions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Subscription.fromJson)
        .toList();
    final current = json['currentSubscription'];
    return MemberProfile(
      member: Member.fromJson(json['member'] as Map<String, dynamic>? ?? const {}),
      currentSubscription: current is Map<String, dynamic> ? Subscription.fromJson(current) : null,
      subscriptions: subs,
    );
  }
}

class Member {
  const Member({
    required this.id,
    required this.name,
    this.memberId,
    this.systemId,
    this.isGuest = false,
    this.username,
    this.photoUrl,
    this.checkInCode,
    this.barcode,
    this.phone,
    this.gender,
    this.birthdate,
    this.status,
    this.branch,
    this.coach,
    this.blocked = false,
    this.suspendedUntil,
    this.freeze,
    this.freezeDaysUsed = 0,
    this.invitationsUsed = 0,
    this.pt,
  });

  final String id;
  final String name;
  final int? memberId;

  /// Everyone in the gym's system has one; guests sign in with it ("gym.g512").
  final int? systemId;

  /// Not subscribed yet: no member ID, no check-in code.
  final bool isGuest;
  final String? username;

  /// The picture the member set in the app, a day-long signed link. Not the gym's check-in photo.
  final String? photoUrl;

  /// Same value reception scans at check-in.
  final String? checkInCode;
  final String? barcode;
  final String? phone;
  final String? gender;
  final DateTime? birthdate;
  final String? status;
  final String? branch;
  final String? coach;
  final bool blocked;
  final DateTime? suspendedUntil;
  final FreezePeriod? freeze;
  final int freezeDaysUsed;
  final int invitationsUsed;
  final PtSummary? pt;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  factory Member.fromJson(Map<String, dynamic> json) {
    final phones = json['phone'];
    return Member(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      memberId: _int(json['memberId']),
      systemId: _int(json['systemId']),
      isGuest: json['viewer'] == 'guest',
      username: json['username'] as String?,
      photoUrl: json['photoUrl'] as String?,
      checkInCode: json['checkInCode']?.toString(),
      barcode: json['barcode']?.toString(),
      phone: phones is List ? phones.whereType<String>().join(', ') : phones?.toString(),
      gender: json['gender'] as String?,
      birthdate: _date(json['birthdate']),
      status: json['status'] as String?,
      branch: json['branch'] as String?,
      coach: json['coach'] as String?,
      blocked: json['blocked'] == true,
      suspendedUntil: _date(json['suspendedUntil']),
      freeze: json['freeze'] is Map<String, dynamic> ? FreezePeriod.fromJson(json['freeze']) : null,
      freezeDaysUsed: _int(json['freezeDaysUsed']) ?? 0,
      invitationsUsed: _int(json['invitationsUsed']) ?? 0,
      pt: json['pt'] is Map<String, dynamic> ? PtSummary.fromJson(json['pt']) : null,
    );
  }
}

class FreezePeriod {
  const FreezePeriod({this.startDate, this.endDate});
  final DateTime? startDate;
  final DateTime? endDate;

  factory FreezePeriod.fromJson(Map<String, dynamic> json) =>
      FreezePeriod(startDate: _date(json['startDate']), endDate: _date(json['endDate']));
}

class PtSummary {
  const PtSummary({required this.total, required this.used, required this.left, this.expiresAt});
  final int total;
  final int used;
  final int left;
  final DateTime? expiresAt;

  factory PtSummary.fromJson(Map<String, dynamic> json) => PtSummary(
        total: _int(json['total']) ?? 0,
        used: _int(json['used']) ?? 0,
        left: _int(json['left']) ?? 0,
        expiresAt: _date(json['expiresAt']),
      );
}

/// Package states from subscriptionState() on the backend.
enum SubscriptionStatus { active, upcoming, expired, completed, usedUp, closed, cancelled, refunded, transferred, unknown }

SubscriptionStatus _status(String? raw) => switch (raw) {
      'active' => SubscriptionStatus.active,
      'upcoming' => SubscriptionStatus.upcoming,
      'expired' => SubscriptionStatus.expired,
      'completed' => SubscriptionStatus.completed,
      'used_up' => SubscriptionStatus.usedUp,
      'closed' => SubscriptionStatus.closed,
      'cancelled' => SubscriptionStatus.cancelled,
      'refunded' => SubscriptionStatus.refunded,
      'transferred' => SubscriptionStatus.transferred,
      _ => SubscriptionStatus.unknown,
    };

class Subscription {
  const Subscription({
    required this.id,
    required this.packageName,
    required this.status,
    this.accessType,
    this.startDate,
    this.endDate,
    this.sessionLimit,
    this.sessionsUsed,
    this.sessionsLeft,
    this.sessionCredits = 0,
    this.sessionCreditsUsed = 0,
    this.sessionSplit = const [],
    this.freezeLimitDays = 0,
    this.invitationLimit = 0,
  });

  final String id;
  final String packageName;
  final SubscriptionStatus status;
  final String? accessType;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? sessionLimit;
  final int? sessionsUsed;
  final int? sessionsLeft;
  final int sessionCredits;
  final int sessionCreditsUsed;
  final List<SessionSplitLine> sessionSplit;
  final int freezeLimitDays;
  final int invitationLimit;

  bool get isSessionBased => sessionLimit != null;

  /// No visit count to use up (no limit, or a limit of 0): unlimited check-ins.
  bool get unlimitedVisits => (sessionLimit ?? 0) <= 0;

  int? get daysLeft {
    final end = endDate;
    if (end == null) return null;
    final diff = end.difference(clock.now());
    return diff.isNegative ? 0 : (diff.inHours / 24).ceil();
  }

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: (json['id'] ?? '').toString(),
        packageName: (json['packageName'] ?? 'Package').toString(),
        status: _status(json['status'] as String?),
        accessType: json['accessType'] as String?,
        startDate: _date(json['startDate']),
        endDate: _date(json['endDate']),
        sessionLimit: _int(json['sessionLimit']),
        sessionsUsed: _int(json['sessionsUsed']),
        sessionsLeft: _int(json['sessionsLeft']),
        sessionCredits: _int(json['sessionCredits']) ?? 0,
        sessionCreditsUsed: _int(json['sessionCreditsUsed']) ?? 0,
        sessionSplit: SessionSplitLine.listFrom(json['sessionSplit']),
        freezeLimitDays: _int(json['freezeLimitDays']) ?? 0,
        invitationLimit: _int(json['invitationLimit']) ?? 0,
      );
}
