import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/member_profile.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Every package the member has had, newest first (as /me returns them).
class PackagesTab extends StatelessWidget {
  const PackagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final subs = session.profile?.subscriptions;

    return RefreshIndicator(
      onRefresh: () => session.refreshProfile().then((_) {}, onError: (_) {}),
      child: subs == null
          ? ListView(
              padding: const EdgeInsetsDirectional.all(AppSpace.gutter),
              children: const [SkeletonList.cards(height: 160)],
            )
          : subs.isEmpty
          ? ListView(
              children: [
                EmptyState(key: TourKeys.of('packagesEmpty'), icon: Icons.card_membership_outlined, message: context.l10n.noPackages),
              ],
            )
          : FadeIn(
              child: ListView.separated(
              padding: const EdgeInsetsDirectional.all(AppSpace.gutter),
              itemCount: subs.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s12),
              itemBuilder: (context, i) => _PackageCard(key: i == 0 ? TourKeys.of('packagesFirst') : null, sub: subs[i]),
              ),
            ),
    );
  }
}

/// The package in use is a pass in the gym's colours, one that is over lies flat and grey, and any other is a plain card.
class _PackageCard extends StatelessWidget {
  const _PackageCard({super.key, required this.sub});
  final Subscription sub;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final limit = sub.sessionLimit ?? 0;
    final hasSessions = sub.isSessionBased && limit > 0;
    final pass = sub.status == SubscriptionStatus.active;
    final over = switch (sub.status) {
      SubscriptionStatus.active || SubscriptionStatus.upcoming || SubscriptionStatus.usedUp || SubscriptionStatus.unknown => false,
      _ => true,
    };
    final daysLeft = pass ? sub.daysLeft : null;
    final ink = pass ? r.onPrimary : (over ? r.muted : r.ink);
    final soft = pass ? r.onPrimary : r.muted;
    final details = <(String, String)>[
      if (sub.startDate != null) (l10n.start, AppDates.date(context, sub.startDate!)),
      if (sub.endDate != null) (l10n.end, AppDates.date(context, sub.endDate!)),
      if (sub.isSessionBased && !hasSessions)
        (l10n.sessions, l10n.sessionsUsedLeft(sub.sessionsUsed ?? 0, sub.sessionsLeft ?? 0)),
      if (sub.sessionCredits > 0)
        (l10n.sessionCredits, l10n.countOfTotal(sub.sessionCredits - sub.sessionCreditsUsed, sub.sessionCredits)),
      for (final s in sub.sessionSplit) (s.name, l10n.countOfTotal(s.left ?? s.credits, s.credits)),
      if (sub.freezeLimitDays > 0) (l10n.freezeAllowance, l10n.daysCount(sub.freezeLimitDays)),
      if (sub.invitationLimit > 0) (l10n.invitations, '${sub.invitationLimit}'),
    ];

    final content = DefaultTextStyle.merge(
      style: TextStyle(color: ink),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(sub.packageName, style: text.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: AppSpace.s8),
              SubscriptionStatusChip(status: sub.status),
            ],
          ),
          if (hasSessions || daysLeft != null) ...[
            const SizedBox(height: AppSpace.s12),
            Wrap(
              spacing: AppSpace.s24,
              runSpacing: AppSpace.s12,
              children: [
                if (hasSessions)
                  Stat(value: '${sub.sessionsLeft ?? 0}', total: '$limit', label: l10n.statSessionsLeft, size: StatSize.sm),
                if (daysLeft != null) Stat(value: '$daysLeft', label: l10n.statDaysLeft, size: StatSize.sm),
              ],
            ),
          ],
          if (hasSessions) ...[
            const SizedBox(height: AppSpace.s8),
            SegmentedBar(total: limit, filled: sub.sessionsLeft ?? 0, onBrand: pass, semanticLabel: l10n.statSessionsLeft),
          ],
          if (details.isNotEmpty) ...[
            if (pass)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s12),
                child: Divider(height: 1, thickness: 1, color: r.onPrimary.withValues(alpha: .22)),
              )
            else
              const SizedBox(height: AppSpace.s12),
            for (final (label, value) in details)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: text.bodyMedium?.copyWith(color: soft)),
                    ),
                    Text(value, style: text.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
    if (pass) return BrandBlock(child: content);
    if (!over) return SurfaceCard(child: content);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: r.border), borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Padding(padding: const EdgeInsetsDirectional.all(AppSpace.s16), child: content),
    );
  }
}
