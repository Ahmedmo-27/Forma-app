import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/member_actions.dart';
import '../ui/ui.dart';

/// Order progress by payment mode: placed → pay (→ gym checks for InstaPay) → active.
/// A declined card or rejected screenshot marks the pay step as failed.
/// Closed orders (cancelled, expired, refunded) get no stepper.
OrderStepper? orderStepperFor(BuildContext context, MyOrder order) {
  final l10n = context.l10n;
  final steps = [
    l10n.stepPlaced,
    order.isInstapay ? l10n.orderStatusSendProof : l10n.stepPay,
    if (order.isInstapay) l10n.stepGymChecks,
    l10n.statusActive,
  ];
  final last = steps.length - 1;
  final int current = switch (order.status) {
    'pending_payment' => 1,
    'awaiting_verification' => 2,
    'paid' => last,
    'fulfilled' => steps.length,
    _ => -1,
  };
  if (current < 0) return null;
  final failed =
      order.status == 'pending_payment' &&
      ((order.isOnline && order.cardFailure != null) || (order.isInstapay && order.rejectionReason != null));
  return OrderStepper(steps: steps, current: current, errorAt: failed ? 1 : null);
}
