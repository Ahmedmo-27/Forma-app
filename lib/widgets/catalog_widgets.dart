import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../l10n/l10n.dart';
import '../models/catalog.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/surface_card.dart';

/// "1,250" with Latin digits in both languages, as on the web portal.
String formatAmount(num value) => NumberFormat.decimalPattern('en').format(value);

/// A price in numerals ("900 EGP"), or nothing when the gym hides prices.
/// Always left to right, so Arabic shows "900 EGP" too.
class PriceText extends StatelessWidget {
  const PriceText(this.value, {super.key, this.size = 18});
  final num? value;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (value == null) return const SizedBox.shrink();
    final r = FormaRoles.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: formatAmount(value!),
              style: ScoreText.num.copyWith(fontSize: size, color: r.ink), // literal-ok: size is the widget's parameter
            ),
            TextSpan(
              text: ' ${context.l10n.currencyEgp}',
              style: Theme.of(context).textTheme.labelMedium!.copyWith(color: r.muted, fontSize: size < 24 ? 12 : 16), // literal-ok: currency scales with the amount
            ),
          ],
        ),
        semanticsLabel: context.l10n.priceEgp(formatAmount(value!)),
      ),
    );
  }
}

/// One thing a package includes, with its icon; [gift] marks promotions.
typedef PackageFeature = ({IconData icon, String text, bool gift});

/// What a package includes, one short line each.
List<PackageFeature> packageFeatures(BuildContext context, CatalogPackage p) {
  final l10n = context.l10n;
  PackageFeature f(IconData icon, String text, {bool gift = false}) => (icon: icon, text: text, gift: gift);
  return [
    if (p.sessionBased && (p.sessionLimit ?? 0) > 0)
      f(Icons.fitness_center, l10n.gymVisits(p.sessionLimit!))
    else if (p.includesOpenGym)
      f(Icons.fitness_center, l10n.unlimitedGym),
    if (p.opensAllSessions) f(Icons.calendar_month_outlined, l10n.allClasses),
    if (p.sessions.isNotEmpty || p.sessionCategories.isNotEmpty)
      f(
        Icons.calendar_month_outlined,
        l10n.classesList(AppDates.list(context, [...p.sessions, ...p.sessionCategories])),
      ),
    if (p.sessionCredits > 0) f(Icons.confirmation_number_outlined, l10n.classCredits(p.sessionCredits)),
    for (final s in p.sessionSplit) f(Icons.confirmation_number_outlined, '${s.name}: ${l10n.classCredits(s.credits)}'),
    if (p.ptSessions > 0) f(Icons.sports_gymnastics, l10n.freePtSessions(p.ptSessions)),
    if (p.freezeLimitDays > 0) f(Icons.ac_unit, l10n.freezeUpTo(p.freezeLimitDays)),
    if (p.invitationLimit > 0) f(Icons.group_outlined, l10n.guestInvitations(p.invitationLimit)),
    if (p.sharedBy != null) f(Icons.group_add_outlined, l10n.sharedBy(p.sharedBy!)),
    for (final g in p.promotions)
      f(Icons.card_giftcard, switch (g.type) {
        'freeze_days' => l10n.giftFreezeDays(g.quantity),
        'invitations' => l10n.giftInvitations(g.quantity),
        'pt_sessions' => l10n.giftPtSessions(g.quantity),
        'session_credits' => l10n.giftClassCredits(g.quantity),
        _ => l10n.giftItem(g.quantity > 1 ? '${g.quantity} × ${g.name}' : g.name),
      }, gift: true),
  ];
}

/// "3 months · Strength": the package's length and category.
String packageSubtitle(BuildContext context, CatalogPackage p) => [
  p.months == null ? p.duration : context.l10n.durationMonths(p.months!),
  if (p.category != null) p.category!,
].where((s) => s.isNotEmpty).join(' · ');

/// Buying and booking in the app come later: point people to reception, and
/// show the gym's WhatsApp number when it set one.
class VisitReceptionCard extends StatelessWidget {
  const VisitReceptionCard({super.key, this.message});

  /// Replaces "visit reception" (e.g. "order here, pay at reception").
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roles = FormaRoles.of(context);
    final whatsapp = SessionScope.of(context).appConfig.contactWhatsapp;
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.storefront_outlined, color: roles.ink),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message ?? l10n.visitReception, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (whatsapp != null) ...[
                  const SizedBox(height: AppSpace.s4),
                  SelectableText.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${l10n.messageGymWhatsapp}: '),
                        // Left-to-right isolate: keeps "+20 100 ..." in order inside Arabic text.
                        TextSpan(
                          text: '\u2066$whatsapp\u2069',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    style: TextStyle(color: roles.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
