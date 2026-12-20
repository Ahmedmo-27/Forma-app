import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// How the member wants to pay: returns the chosen mode ("online", "instapay",
/// "at_gym"), the only one when there is just one, or null if they closed the sheet.
/// The next step (a confirm dialog or the payment screen) shows the amount.
Future<String?> showPayOptionSheet(BuildContext context, {required List<String> modes, int holdHours = 48}) async {
  if (modes.isEmpty) return null;
  if (modes.length == 1) return modes.first;
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _PayOptionSheet(modes: modes, holdHours: holdHours),
  );
}

class _PayOptionSheet extends StatelessWidget {
  const _PayOptionSheet({required this.modes, required this.holdHours});

  final List<String> modes;
  final int holdHours;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.choosePaymentTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpace.s12),
            for (final mode in modes) ...[
              PayOption.forMode(context, mode, holdHours: holdHours, onTap: () => Navigator.pop(context, mode)),
              const SizedBox(height: AppSpace.s8),
            ],
          ],
        ),
      ),
    );
  }
}

/// A selectable payment row: icon tile, title, hint and a radio mark.
/// Used in the sheet and inline on the package detail screen.
class PayOption extends StatelessWidget {
  const PayOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.selected = false,
    this.onTap,
  });

  /// The row for a payment mode ("online", "instapay", anything else = at the gym).
  factory PayOption.forMode(BuildContext context, String mode,
      {required int holdHours, bool selected = false, VoidCallback? onTap}) {
    final l10n = context.l10n;
    final (IconData icon, String title, String subtitle) = switch (mode) {
      'online' => (Icons.credit_card_outlined, l10n.payByCardOption, l10n.payByCardOptionHint),
      'instapay' => (Icons.swap_horiz, l10n.payByInstapay, l10n.payInstapayOptionHint),
      _ => (Icons.payments_outlined, l10n.payAtGymOption, l10n.payAtGymOptionHint(holdHours)),
    };
    return PayOption(icon: icon, title: title, subtitle: subtitle, selected: selected, onTap: onTap);
  }

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: r.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? r.primaryInk : r.border, width: selected ? 2.5 : 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: r.surfaceSunken, borderRadius: radius),
                    child: Icon(icon, size: 22, color: r.ink),
                  ),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.bodyLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.35)),
                        Text(subtitle, style: text.bodyMedium!.copyWith(fontSize: 13, color: r.muted, height: 1.45)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s12),
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.fast),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? r.primaryInk : r.borderStrong, width: selected ? 7 : 2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
