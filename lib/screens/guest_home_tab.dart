import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import 'home_shell.dart';

/// First tab for guests: they are in the gym's system but not subscribed yet,
/// so there is no check-in code or package to show. One brand block welcomes
/// them and, when the gym has a shop, sends them to it; reception, WhatsApp
/// and the class schedule follow as other ways to join.
class GuestHomeTab extends StatelessWidget {
  const GuestHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final gymName = session.gym?.name.isNotEmpty == true ? session.gym!.name : 'Forma';
    final whatsapp = session.appConfig.contactWhatsapp;
    final name = session.profile?.member.firstName;
    final shell = ShellNavigator.maybeOf(context);
    final hasShop = shell?.has('shop') ?? false;
    final hasSchedule = shell?.has('schedule') ?? false;

    return RefreshIndicator(
      onRefresh: () => session.refreshProfile().then((_) {}, onError: (_) {}),
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s32),
        children: [
          if (name != null && name.isNotEmpty) ...[
            Text(l10n.greeting(name), style: text.headlineMedium),
            const SizedBox(height: AppSpace.s16),
          ],
          _WelcomeBlock(
            key: TourKeys.of('guestWelcome'),
            gymName: gymName,
            onShop: hasShop ? () => shell!.select('shop') : null,
          ),
          ListGroup(
            key: TourKeys.of('guestWays'),
            header: hasShop ? l10n.guestOtherWays : l10n.guestHowToJoin,
            children: [
              ListRow(icon: Icons.storefront_outlined, title: l10n.guestVisitReception, subtitle: l10n.guestVisitReceptionHint),
              if (whatsapp != null)
                ListRow(
                  icon: Icons.chat_outlined,
                  title: l10n.messageGymWhatsapp,
                  subtitle: '\u2066$whatsapp\u2069',
                  onTap: () => _openWhatsapp(context, whatsapp),
                ),
              if (hasSchedule)
                ListRow(
                  icon: Icons.calendar_month_outlined,
                  title: l10n.guestSeeSchedule,
                  onTap: () => shell!.select('schedule'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _openWhatsapp(BuildContext context, String number) async {
    final uri = whatsappUri(number);
    final opened = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) showActionSnack(context, context.l10n.loadFailed, error: true);
  }
}

/// wa.me link for a gym number: "+20 100 …", "0020…" or a local Egyptian "010…".
Uri? whatsappUri(String number) {
  var digits = number.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('0')) digits = '20${digits.substring(1)}';
  if (digits.length < 8) return null;
  return Uri.parse('https://wa.me/$digits');
}

/// The brand block: guest badge, welcome, what to do next, and the way to the shop.
class _WelcomeBlock extends StatelessWidget {
  const _WelcomeBlock({super.key, required this.gymName, required this.onShop});
  final String gymName;
  final VoidCallback? onShop;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final soft = r.onPrimary.withValues(alpha: .8);
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpace.s20),
      decoration: BoxDecoration(color: r.primary, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.guestBadge.toUpperCase(), style: text.labelSmall?.copyWith(color: soft)),
          const SizedBox(height: AppSpace.s8),
          Text(
            l10n.guestWelcomeTitle(gymName),
            style: text.headlineSmall?.copyWith(color: r.onPrimary, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: AppSpace.s8),
          Text(
            onShop != null ? l10n.guestWelcomeBodyShop : l10n.guestWelcomeBody,
            style: text.bodyMedium?.copyWith(color: soft, height: 1.5),
          ),
          if (onShop != null) ...[
            const SizedBox(height: AppSpace.s20),
            FilledButton.icon(
              onPressed: onShop,
              style: FilledButton.styleFrom(
                backgroundColor: r.onPrimary,
                foregroundColor: r.primary,
                minimumSize: const Size.fromHeight(52),
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(l10n.guestBrowsePackages),
            ),
          ],
        ],
      ),
    );
  }
}
