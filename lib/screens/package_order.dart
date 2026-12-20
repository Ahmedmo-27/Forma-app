import 'dart:math';

import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../models/catalog.dart';
import '../models/member_actions.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import '../widgets/catalog_widgets.dart';
import 'card_pay_screen.dart';
import 'instapay_pay_screen.dart';

String _newKey() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Keys of orders whose answer never arrived, by "package|mode": the retry sends the same key, so the server
/// returns the order it may already have made instead of refusing a second one.
final _unansweredKeys = <String, String>{};

/// Orders [pkg] with the chosen payment [mode] ("online", "instapay" or "at_gym").
///
/// Card: the gym's payment page is the confirmation. InstaPay and at-the-gym
/// ask first, then show the InstaPay screen or the order number for reception.
/// Returns true once an order exists. Shared by Shop and Package detail.
/// [onBusy] is told when the network call starts and ends, so the button
/// spins only while the order is being placed (not behind dialogs).
Future<bool> orderPackage(BuildContext context, CatalogPackage pkg, String mode, {ValueChanged<bool>? onBusy}) async {
  final l10n = context.l10n;
  final session = SessionScope.read(context);
  final config = session.appConfig;
  final instapay = mode == 'instapay';
  final card = mode == 'online';
  final hours = instapay ? (config.instapay?.proofWithinHours ?? 24) : config.holdHours;
  if (!card) {
    final ok = await confirmAction(
      context,
      title: l10n.orderConfirmTitle(pkg.name),
      body: instapay
          ? (pkg.price != null ? l10n.instapayConfirmBody(formatAmount(pkg.price!), hours) : l10n.payInstapayOptionHint)
          : pkg.price != null
          ? l10n.orderConfirmBody(formatAmount(pkg.price!), hours)
          : l10n.orderConfirmBodyNoPrice(hours),
      confirmLabel: instapay ? l10n.continueLabel : l10n.placeOrder,
    );
    if (!ok || !context.mounted) return false;
  }
  onBusy?.call(true);
  try {
    final slot = '${pkg.id}|$mode';
    final key = _unansweredKeys[slot] ??= _newKey();
    final MyOrder order;
    try {
      order = await session.orderPackage(pkg.id, idempotencyKey: key, paymentMode: mode);
    } on ApiException catch (e) {
      if (e.statusCode != 0) _unansweredKeys.remove(slot); // the server answered: nothing to replay
      rethrow;
    }
    _unansweredKeys.remove(slot);
    if (!card) AppHaptics.success(); // By card, nothing is settled until it is paid.
    onBusy?.call(false);
    if (!context.mounted) return true;
    if (instapay) {
      await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => InstapayPayScreen(order: order)));
      return true;
    }
    if (card) {
      final changed = await Navigator.of(context)
          .push(MaterialPageRoute<bool>(builder: (_) => CardPayScreen(order: order)));
      // A paid package starts at once: refresh Home's package block.
      if (changed == true) {
        try {
          await session.refreshProfile();
        } catch (_) {}
      }
      return true;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.orderPlacedTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.orderPlacedBody),
            const SizedBox(height: AppSpace.s12),
            OrderCode(orderNo: order.orderNo, onCopied: () => showActionSnack(context, l10n.copiedLabel)),
            if (order.expiresAt != null) ...[
              const SizedBox(height: AppSpace.s8),
              Text(
                l10n.orderHeldUntil(AppDates.dateTime(ctx, order.expiresAt!)),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.done))],
      ),
    );
    return true;
  } catch (e) {
    onBusy?.call(false);
    if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    return false;
  }
}
