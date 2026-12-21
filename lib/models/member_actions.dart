/// What the member did in the app (Phases 3–5): class bookings, orders paid at
/// the gym, by InstaPay or by card, and freeze / PT requests. From /member-portal/bookings, /orders, /requests.
library;

import 'package:clock/clock.dart';

num? _num(dynamic v) => v is num ? v : (v == null ? null : num.tryParse('$v'));
int _int(dynamic v) => _num(v)?.toInt() ?? 0;
String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _maps(dynamic v) => (v as List? ?? const []).whereType<Map<String, dynamic>>().toList();

/// Short order details shown on a drop-in booking.
class OrderRef {
  const OrderRef({required this.id, required this.orderNo, required this.status, this.amount, this.paymentMode = 'at_gym'});
  final String id;
  final String orderNo;
  final String status;
  final num? amount;

  /// "at_gym" or "online" (paid by card in the app).
  final String paymentMode;

  bool get isOnline => paymentMode == 'online';

  /// A card drop-in the member has not paid yet: the seat is held only briefly.
  bool get awaitingCard => isOnline && status == 'pending_payment';
  bool get paid => status == 'paid' || status == 'fulfilled';

  static OrderRef? fromJson(dynamic j) => j is Map<String, dynamic>
      ? OrderRef(
          id: '${j['id']}',
          orderNo: '${j['orderNo'] ?? ''}',
          status: '${j['status'] ?? ''}',
          amount: _num(j['amount']),
          paymentMode: '${j['paymentMode'] ?? 'at_gym'}',
        )
      : null;
}

class MyBooking {
  const MyBooking({
    required this.id,
    required this.slotId,
    required this.name,
    required this.startAt,
    required this.endAt,
    required this.status,
    required this.coveredBy,
    this.order,
    this.cancelledBy,
    this.image,
  });

  final String id;
  final String slotId;
  final String name;
  final DateTime startAt;
  final DateTime endAt;

  /// reserved, confirmed, attended, cancelled, no_show
  final String status;

  /// "package" (included in their package) or "drop_in" (paid on its own).
  final String coveredBy;
  final OrderRef? order;
  final String? cancelledBy;

  /// Signed link to the class photo, on upcoming classes the gym shows pictures for. Older servers send none.
  final String? image;

  bool get isActive => status == 'reserved' || status == 'confirmed';
  bool get isDropIn => coveredBy == 'drop_in';

  /// A drop-in already paid, at the gym or by card: the gym cancels it, not the member.
  bool get isPaid => isDropIn && (status == 'confirmed' || (order?.paid ?? false));

  factory MyBooking.fromJson(Map<String, dynamic> j) => MyBooking(
        id: '${j['id']}',
        slotId: '${j['slotId'] ?? ''}',
        name: '${j['name'] ?? ''}',
        startAt: _date(j['startAt']) ?? clock.now(),
        endAt: _date(j['endAt']) ?? clock.now(),
        status: '${j['status'] ?? ''}',
        coveredBy: '${j['coveredBy'] ?? 'package'}',
        order: OrderRef.fromJson(j['order']),
        cancelledBy: _str(j['cancelledBy']),
        image: _str(j['image']),
      );
}

class MyBookings {
  const MyBookings({this.upcoming = const [], this.past = const []});
  final List<MyBooking> upcoming;
  final List<MyBooking> past;

  factory MyBookings.fromJson(Map<String, dynamic> j) => MyBookings(
        upcoming: _maps(j['upcoming']).map(MyBooking.fromJson).toList(),
        past: _maps(j['past']).map(MyBooking.fromJson).toList(),
      );
}

class MyOrder {
  const MyOrder({
    required this.id,
    required this.orderNo,
    required this.kind,
    required this.status,
    this.amount,
    required this.itemName,
    this.duration,
    this.slotStartAt,
    this.expiresAt,
    required this.createdAt,
    this.paymentMode = 'at_gym',
    this.proofUploadedAt,
    this.rejectionReason,
    this.cardLast4,
    this.cardFailure,
    this.needsGym = false,
  });

  final String id;
  final String orderNo;

  /// "at_gym", "instapay" or "online" (card, on the gym's payment page).
  final String paymentMode;

  /// Card payments: last 4 digits of the card that paid.
  final String? cardLast4;

  /// Card payments: why the last try did not go through (the member can try again).
  final String? cardFailure;

  /// Paid by card, but the gym has to finish adding the package.
  final bool needsGym;

  /// When the InstaPay screenshot was sent (null before the first upload).
  final DateTime? proofUploadedAt;

  /// Why the gym did not accept the last screenshot; the member can send another.
  final String? rejectionReason;

  /// "package" or "slot_drop_in"
  final String kind;

  /// pending_payment, awaiting_verification (InstaPay screenshot with the gym),
  /// paid (money confirmed, package on its way), fulfilled, expired, cancelled.
  final String status;

  /// Null when the gym hides prices.
  final num? amount;
  final String itemName;
  final String? duration;
  final DateTime? slotStartAt;
  final DateTime? expiresAt;
  final DateTime createdAt;

  bool get isOpen => status == 'pending_payment';
  bool get isPackage => kind == 'package';
  bool get isInstapay => paymentMode == 'instapay';
  bool get isOnline => paymentMode == 'online';

  /// Waiting for the member to pay on the card page.
  bool get needsCardPayment => isOnline && status == 'pending_payment';

  /// Money received (the order may still be finishing).
  bool get isPaid => status == 'paid' || status == 'fulfilled';

  /// Waiting for the member to transfer and send the screenshot.
  bool get needsProof => isInstapay && status == 'pending_payment';

  /// Still in progress: the member or the gym has something left to do.
  bool get isInProgress => status == 'pending_payment' || status == 'awaiting_verification' || status == 'paid';

  factory MyOrder.fromJson(Map<String, dynamic> j) {
    final item = j['item'] is Map<String, dynamic> ? j['item'] as Map<String, dynamic> : const <String, dynamic>{};
    final online = j['online'] is Map<String, dynamic> ? j['online'] as Map<String, dynamic> : const <String, dynamic>{};
    return MyOrder(
      id: '${j['id']}',
      orderNo: '${j['orderNo'] ?? ''}',
      kind: '${j['kind'] ?? 'package'}',
      status: '${j['status'] ?? ''}',
      amount: _num(j['amount']),
      itemName: '${item['name'] ?? ''}',
      duration: _str(item['duration']),
      slotStartAt: _date(item['slotStartAt']),
      expiresAt: _date(j['expiresAt']),
      createdAt: _date(j['createdAt']) ?? clock.now(),
      paymentMode: '${j['paymentMode'] ?? 'at_gym'}',
      proofUploadedAt: _date(j['proofUploadedAt']),
      rejectionReason: _str(j['rejectionReason']),
      cardLast4: _str(online['cardLast4']),
      cardFailure: _str(online['lastFailure']),
      needsGym: online['needsGym'] == true,
    );
  }
}

/// The gym's card payment page for one order, and where it sends the payer back.
class CardCheckout {
  const CardCheckout({required this.checkoutUrl, required this.returnUrl, required this.order});
  final String checkoutUrl;

  /// The page the provider redirects to once the payment ends; the app stops there.
  final String returnUrl;
  final MyOrder order;
}

class MyRequest {
  const MyRequest({
    required this.id,
    required this.type,
    required this.status,
    this.freezeStart,
    this.freezeDays,
    this.preferredTime,
    this.note,
    this.staffNote,
    required this.createdAt,
  });

  final String id;

  /// "freeze" or "pt_session"
  final String type;

  /// pending, approved, denied, cancelled
  final String status;
  final DateTime? freezeStart;
  final int? freezeDays;
  final String? preferredTime;
  final String? note;
  final String? staffNote;
  final DateTime createdAt;

  bool get isFreeze => type == 'freeze';
  bool get isPending => status == 'pending';

  factory MyRequest.fromJson(Map<String, dynamic> j) {
    final freeze = j['freeze'] is Map<String, dynamic> ? j['freeze'] as Map<String, dynamic> : null;
    final pt = j['pt'] is Map<String, dynamic> ? j['pt'] as Map<String, dynamic> : null;
    return MyRequest(
      id: '${j['id']}',
      type: '${j['type'] ?? ''}',
      status: '${j['status'] ?? ''}',
      freezeStart: _date(freeze?['startDate']),
      freezeDays: freeze == null ? null : _int(freeze['days']),
      preferredTime: _str(pt?['preferredTime']),
      note: _str(j['note']),
      staffNote: _str(j['staffNote']),
      createdAt: _date(j['createdAt']) ?? clock.now(),
    );
  }
}

/// How much freeze the member can still ask for.
class FreezeAllowance {
  const FreezeAllowance({this.hasPackage = false, this.canFreeze = false, this.daysLeft = 0, this.maxStartDays = 60});
  final bool hasPackage;
  final bool canFreeze;
  final int daysLeft;
  final int maxStartDays;

  factory FreezeAllowance.fromJson(dynamic j) => j is Map<String, dynamic>
      ? FreezeAllowance(
          hasPackage: j['hasPackage'] == true,
          canFreeze: j['canFreeze'] == true,
          daysLeft: _int(j['daysLeft']),
          maxStartDays: _int(j['maxStartDays']) == 0 ? 60 : _int(j['maxStartDays']),
        )
      : const FreezeAllowance();
}

class MyRequests {
  const MyRequests({this.requests = const [], this.freeze = const FreezeAllowance()});
  final List<MyRequest> requests;
  final FreezeAllowance freeze;

  bool hasPending(String type) => requests.any((r) => r.type == type && r.isPending);

  factory MyRequests.fromJson(Map<String, dynamic> j) => MyRequests(
        requests: _maps(j['requests']).map(MyRequest.fromJson).toList(),
        freeze: FreezeAllowance.fromJson(j['freeze']),
      );
}
