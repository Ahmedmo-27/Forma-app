import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../state/session_scope.dart';

/// The app's own words for a refused booking, order or request, by the
/// server's error code; the server message otherwise.
String actionErrorText(BuildContext context, Object error) {
  final l10n = context.l10n;
  if (error is! ApiException) return l10n.loadFailed;
  // No answer or a timeout: the client's own message is English only.
  if (error.statusCode == 0) return l10n.errNoConnection;
  final config = SessionScope.read(context).appConfig;
  return switch (error.code) {
    'SLOT_FULL' => l10n.errSlotFull,
    'ALREADY_BOOKED' => l10n.errAlreadyBooked,
    'BOOKING_LIMIT' => l10n.errBookingLimit(config.maxActiveBookings),
    'NOT_COVERED' => l10n.errNotCovered,
    'TOO_LATE_TO_CANCEL' => l10n.errTooLateToCancel,
    'SLOT_STARTED' || 'SLOT_NOT_FOUND' => l10n.errSlotStarted,
    'OUTSIDE_BOOKING_WINDOW' => l10n.errOutsideWindow(config.bookingWindowDays),
    'ORDER_ALREADY_OPEN' => l10n.errOrderOpen,
    'PACKAGE_NOT_FOUND' || 'PACKAGE_NOT_FOR_SALE' => l10n.errPackageGone,
    'FREEZE_LIMIT' || 'FREEZE_NOT_AVAILABLE' => l10n.errFreezeLimit,
    'REQUEST_ALREADY_PENDING' => l10n.requestWaiting,
    'DETAILS_REQUIRED' => l10n.ptDetailsRequired,
    'MEMBER_BLOCKED' => l10n.errAccountOnHold,
    'PROOF_LIMIT_REACHED' => l10n.errProofLimit,
    'ORDER_NOT_AWAITING_PROOF' || 'PROOF_NOT_NEEDED' => l10n.errProofClosed,
    'ORDER_NOT_OPEN' || 'NOT_A_CARD_ORDER' => l10n.orderNotPayable,
    'PAID_BOOKING' => l10n.errPaidBooking,
    'ALREADY_CHECKED_IN' => l10n.errAlreadyCheckedIn,
    'PAYMENT_PROVIDER_ERROR' => l10n.errPaymentPage,
    'APP_MODULE_DISABLED' || 'PAYMENT_MODE_UNAVAILABLE' || 'MEMBERS_ONLY' => l10n.errNotAvailable,
    _ => error.message,
  };
}

void showActionSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      behavior: SnackBarBehavior.floating,
    ));
}

/// Yes / no dialog. Returns true when the person confirms.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancelLabel ?? l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return ok == true;
}
