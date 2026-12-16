import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/member_profile.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'tone.dart';

/// Small status label on a tonal container ("Active", "Being checked").
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, this.tone = Tone.neutral, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tone.container(FormaRoles.of(context));
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8, vertical: AppSpace.s2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: AppSpace.s4)],
          // Wraps instead of overflowing in a narrow column or at large text sizes.
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// [StatusChip] for a package's state.
class SubscriptionStatusChip extends StatelessWidget {
  const SubscriptionStatusChip({super.key, required this.status});

  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, Tone tone) = switch (status) {
      SubscriptionStatus.active => (l10n.statusActive, Tone.success),
      SubscriptionStatus.upcoming => (l10n.statusUpcoming, Tone.info),
      SubscriptionStatus.expired => (l10n.statusExpired, Tone.neutral),
      SubscriptionStatus.completed => (l10n.statusCompleted, Tone.neutral),
      SubscriptionStatus.usedUp => (l10n.statusUsedUp, Tone.warning),
      SubscriptionStatus.closed => (l10n.statusClosed, Tone.neutral),
      SubscriptionStatus.cancelled => (l10n.statusCancelled, Tone.error),
      SubscriptionStatus.refunded => (l10n.statusRefunded, Tone.error),
      SubscriptionStatus.transferred => (l10n.statusTransferred, Tone.neutral),
      SubscriptionStatus.unknown => ('—', Tone.neutral),
    };
    return StatusChip(label: label, tone: tone);
  }
}
