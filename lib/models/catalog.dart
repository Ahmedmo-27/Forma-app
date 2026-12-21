/// What the gym offers, from /member-portal/catalog/* (Phase 2, read-only).
///
/// Prices are null when the gym hides them (showPrices off).
library;

num? _num(dynamic v) => v is num ? v : (v == null ? null : num.tryParse('$v'));
int _int(dynamic v) => _num(v)?.toInt() ?? 0;
String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

List<String> _strings(dynamic v) => (v as List? ?? const []).map((e) => '$e').where((e) => e.isNotEmpty).toList();
List<Map<String, dynamic>> _maps(dynamic v) => (v as List? ?? const []).whereType<Map<String, dynamic>>().toList();

/// One class or category's share of a package's class credits (e.g. Upper body 2).
/// [left] is set only on a member's own subscription.
class SessionSplitLine {
  const SessionSplitLine({required this.name, required this.credits, this.left});

  final String name;
  final int credits;
  final int? left;

  factory SessionSplitLine.fromJson(Map<String, dynamic> j) => SessionSplitLine(
        name: '${j['name'] ?? ''}',
        credits: _int(j['credits']),
        left: j['left'] == null ? null : _int(j['left']),
      );

  static List<SessionSplitLine> listFrom(dynamic v) => _maps(v).map(SessionSplitLine.fromJson).toList();
}

class CatalogPromotion {
  const CatalogPromotion({required this.type, required this.quantity, required this.name});

  /// package, product, freeze_days, invitations, pt_sessions, session_credits
  final String type;
  final int quantity;
  final String name;

  factory CatalogPromotion.fromJson(Map<String, dynamic> j) =>
      CatalogPromotion(type: '${j['type'] ?? ''}', quantity: _int(j['quantity']).clamp(1, 9999), name: '${j['name'] ?? ''}');
}

class CatalogPackage {
  const CatalogPackage({
    required this.id,
    required this.name,
    this.description,
    this.category,
    required this.duration,
    required this.sessionBased,
    this.sessionLimit,
    this.price,
    this.freezeLimitDays = 0,
    this.invitationLimit = 0,
    this.ptSessions = 0,
    this.includesOpenGym = true,
    this.opensAllSessions = false,
    this.sessions = const [],
    this.sessionCategories = const [],
    this.sessionCredits = 0,
    this.sessionSplit = const [],
    this.sharedBy,
    this.branches = const [],
    this.promotions = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String? category;

  /// Stored duration such as "1 month" or "3 months".
  final String duration;
  final bool sessionBased;
  final int? sessionLimit;
  final num? price;
  final int freezeLimitDays;
  final int invitationLimit;
  final int ptSessions;
  final bool includesOpenGym;
  final bool opensAllSessions;
  final List<String> sessions;
  final List<String> sessionCategories;
  final int sessionCredits;
  final List<SessionSplitLine> sessionSplit;

  /// People sharing one package, or null when it is not shared.
  final int? sharedBy;
  final List<String> branches;
  final List<CatalogPromotion> promotions;

  /// Months in [duration] ("1 month" → 1, "12 months" → 12), or null when unknown.
  int? get months => int.tryParse(RegExp(r'\d+').firstMatch(duration)?.group(0) ?? '');

  factory CatalogPackage.fromJson(Map<String, dynamic> j) {
    final shared = j['shared'];
    return CatalogPackage(
      id: '${j['id']}',
      name: '${j['name'] ?? ''}',
      description: _str(j['description']),
      category: _str(j['category']),
      duration: '${j['duration'] ?? ''}',
      sessionBased: j['accessType'] == 'sessions',
      sessionLimit: j['sessionLimit'] == null ? null : _int(j['sessionLimit']),
      price: _num(j['price']),
      freezeLimitDays: _int(j['freezeLimitDays']),
      invitationLimit: _int(j['invitationLimit']),
      ptSessions: _int(j['ptSessions']),
      includesOpenGym: j['includesOpenGym'] != false,
      opensAllSessions: j['opensAllSessions'] == true,
      sessions: _strings(j['sessions']),
      sessionCategories: _strings(j['sessionCategories']),
      sessionCredits: _int(j['sessionCredits']),
      sessionSplit: SessionSplitLine.listFrom(j['sessionSplit']),
      sharedBy: shared is Map ? _int(shared['members']) : null,
      branches: _strings(j['branches']),
      promotions: _maps(j['promotions']).map(CatalogPromotion.fromJson).toList(),
    );
  }
}

/// A package category to browse in Shop: how many packages it holds and the
/// lowest price among them (null when prices are hidden or all are free).
class CatalogCategory {
  const CatalogCategory({required this.id, this.name, required this.count, this.minPrice});

  /// Category id, or [none] for packages without a category.
  final String id;

  /// Null for the uncategorised group; the app labels it.
  final String? name;
  final int count;
  final num? minPrice;

  static const none = 'none';

  factory CatalogCategory.fromJson(Map<String, dynamic> j) => CatalogCategory(
        id: '${j['id']}',
        name: _str(j['name']),
        count: _int(j['count']),
        minPrice: _num(j['minPrice']),
      );
}

/// One page of Shop packages; [categories] is only sent with page 1.
class CatalogPackagePage {
  const CatalogPackagePage({
    required this.packages,
    required this.page,
    required this.total,
    required this.hasMore,
    this.categories,
  });

  final List<CatalogPackage> packages;
  final int page;
  final int total;
  final bool hasMore;
  final List<CatalogCategory>? categories;

  factory CatalogPackagePage.fromJson(Map<String, dynamic> j) => CatalogPackagePage(
        packages: _maps(j['packages']).map(CatalogPackage.fromJson).toList(),
        page: _int(j['page']).clamp(1, 1 << 30),
        total: _int(j['total']),
        hasMore: j['hasMore'] == true,
        categories: j['categories'] is List ? _maps(j['categories']).map(CatalogCategory.fromJson).toList() : null,
      );
}

class DropInPrice {
  const DropInPrice({required this.id, required this.name, this.description, this.price, required this.openGym});

  final String id;
  final String name;
  final String? description;
  final num? price;

  /// Gym day pass for a branch (true) or one class (false).
  final bool openGym;
}

class CatalogDropIns {
  const CatalogDropIns({this.enabled = false, this.openGym = const [], this.sessions = const []});

  final bool enabled;
  final List<DropInPrice> openGym;
  final List<DropInPrice> sessions;

  bool get isEmpty => openGym.isEmpty && sessions.isEmpty;

  factory CatalogDropIns.fromJson(Map<String, dynamic> j) => CatalogDropIns(
        enabled: j['enabled'] == true,
        openGym: _maps(j['openGym'])
            .map((o) => DropInPrice(id: '${o['locationId']}', name: '${o['name'] ?? ''}', price: _num(o['price']), openGym: true))
            .toList(),
        sessions: _maps(j['sessions'])
            .map((s) => DropInPrice(
                  id: '${s['sessionId']}',
                  name: '${s['name'] ?? ''}',
                  description: _str(s['description']),
                  price: _num(s['price']),
                  openGym: false,
                ))
            .toList(),
      );
}

class Branch {
  const Branch({required this.id, required this.name});
  final String id;
  final String name;
}

class ScheduleSlot {
  const ScheduleSlot({
    required this.id,
    required this.name,
    this.category,
    required this.branch,
    this.coaches = const [],
    this.coachPhoto,
    this.pictures = true,
    this.look = 'pictures',
    this.icon,
    this.image,
    required this.startAt,
    required this.endAt,
    required this.capacity,
    required this.seatsLeft,
    this.mine = false,
    this.dropInPrice,
    this.dropInAllowed = false,
    this.bookingId,
    this.bookingStatus,
    this.bookingCoveredBy,
    this.bookable,
    this.waitlistCount = 0,
    this.waitlistJoinable = false,
    this.waitlistStatus,
    this.waitlistPosition,
    this.reservationExpiresAt,
  });

  final String id;
  final String name;
  final String? category;
  final Branch branch;
  final List<String> coaches;

  /// Signed link to the first coach's app photo; null when no coach has one.
  final String? coachPhoto;

  /// The gym shows pictures for this class (class photo, icon, coach photo); false is the plain schedule.
  final bool pictures;

  /// 'pictures' (photo, else icon, + coach photo), 'icons' (icon only) or 'plain'.
  final String look;

  /// The icon the gym chose for this class (see classIconFor); null picks one from the name.
  final String? icon;

  /// Signed link to the class photo the gym uploaded; null shows the class icon.
  final String? image;
  final DateTime startAt;
  final DateTime endAt;
  final int capacity;
  final int seatsLeft;

  /// The signed-in person is already on this class.
  final bool mine;
  final bool dropInAllowed;
  final num? dropInPrice;

  /// The viewer's active app booking on this class, if any.
  final String? bookingId;
  final String? bookingStatus;
  final String? bookingCoveredBy;

  /// How the viewer could book it now: "package", "drop_in", or null (cannot).
  final String? bookable;

  /// People waiting for a seat on this (full) class.
  final int waitlistCount;

  /// The viewer can join this class's waitlist now.
  final bool waitlistJoinable;

  /// The viewer's place on the waitlist: "WAITING", "NOTIFIED" (a seat is held
  /// for them until [reservationExpiresAt]), or null.
  final String? waitlistStatus;
  final int? waitlistPosition;
  final DateTime? reservationExpiresAt;

  bool get isFull => seatsLeft <= 0;
  bool get isWaiting => waitlistStatus == 'WAITING';
  bool get hasHeldSpot => waitlistStatus == 'NOTIFIED' && reservationExpiresAt != null;
  bool get isBooked => bookingId != null;

  /// A drop-in already paid, at the gym or by card: the gym cancels it, not the member.
  bool get isPaidBooking => bookingCoveredBy == 'drop_in' && bookingStatus == 'confirmed';

  factory ScheduleSlot.fromJson(Map<String, dynamic> j) {
    final loc = j['location'] is Map ? j['location'] as Map : const {};
    final dropIn = j['dropIn'];
    final booking = j['booking'] is Map ? j['booking'] as Map : null;
    final bookable = j['bookable'];
    return ScheduleSlot(
      id: '${j['id']}',
      name: '${j['name'] ?? ''}',
      category: _str(j['category']),
      branch: Branch(id: '${loc['id'] ?? ''}', name: '${loc['name'] ?? ''}'),
      coaches: _strings(j['coaches']),
      coachPhoto: _str(j['coachPhoto']),
      // Older servers send no flag: pictures on.
      pictures: j['pictures'] != false,
      // Older servers send only `pictures`.
      look: _str(j['look']) ?? (j['pictures'] == false ? 'plain' : 'pictures'),
      icon: _str(j['icon']),
      image: _str(j['image']),
      startAt: DateTime.parse('${j['startAt']}').toLocal(),
      endAt: DateTime.parse('${j['endAt']}').toLocal(),
      capacity: _int(j['capacity']),
      seatsLeft: _int(j['seatsLeft']),
      mine: j['mine'] == true,
      dropInAllowed: dropIn is Map,
      dropInPrice: dropIn is Map ? _num(dropIn['price']) : null,
      bookingId: booking == null ? null : '${booking['id']}',
      bookingStatus: booking == null ? null : _str(booking['status']),
      bookingCoveredBy: booking == null ? null : _str(booking['coveredBy']),
      bookable: bookable == 'package' || bookable == 'drop_in' ? bookable as String : null,
      waitlistCount: _int(j['waitlistCount']),
      waitlistJoinable: j['waitlistJoinable'] == true,
      waitlistStatus: _str(j['waitlistStatus']),
      waitlistPosition: j['waitlistPosition'] == null ? null : _int(j['waitlistPosition']),
      reservationExpiresAt: j['reservationExpiresAt'] == null
          ? null
          : DateTime.tryParse('${j['reservationExpiresAt']}')?.toLocal(),
    );
  }
}

class Schedule {
  const Schedule({this.enabled = false, this.days = 7, this.branches = const [], this.slots = const []});

  final bool enabled;
  final int days;
  final List<Branch> branches;
  final List<ScheduleSlot> slots;

  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
        enabled: j['enabled'] == true,
        days: _int(j['days']) == 0 ? 7 : _int(j['days']),
        branches: _maps(j['locations']).map((l) => Branch(id: '${l['id']}', name: '${l['name'] ?? ''}')).toList(),
        slots: _maps(j['slots']).map(ScheduleSlot.fromJson).toList(),
      );
}
