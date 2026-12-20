import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/catalog.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';
import 'package_order.dart';

/// One package opened from Shop: big price, what it includes, how to pay,
/// and one sticky action that names the amount.
class PackageDetailScreen extends StatefulWidget {
  const PackageDetailScreen({super.key, required this.pkg});

  final CatalogPackage pkg;

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  String? _mode;
  bool _busy = false;

  Future<void> _buy(String mode) async {
    final done = await orderPackage(
      context,
      widget.pkg,
      mode,
      onBusy: (b) {
        if (mounted) setState(() => _busy = b);
      },
    );
    if (done && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final config = SessionScope.of(context).appConfig;
    final pkg = widget.pkg;
    final modes = config.packagePaymentModes;
    final canBuy = config.canOrderPackages && (pkg.price ?? 0) > 0 && modes.isNotEmpty;
    final mode = modes.contains(_mode) ? _mode! : (modes.isEmpty ? null : modes.first);
    final features = packageFeatures(context, pkg);
    final subtitle = packageSubtitle(context, pkg);

    return Scaffold(
      appBar: AppBar(),
      body: PageWidth(child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s24),
        children: [
          Text(l10n.packageOverline.toUpperCase(), style: text.labelSmall),
          const SizedBox(height: AppSpace.s4),
          Text(pkg.name, key: TourKeys.of('detailTitle'), style: text.headlineMedium),
          if (pkg.price != null) ...[
            const SizedBox(height: AppSpace.s12),
            Align(
              key: TourKeys.of('detailPrice'),
              alignment: AlignmentDirectional.centerStart,
              child: PriceText(pkg.price, size: 64),
            ),
          ],
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s4),
            Text(subtitle, style: text.bodyMedium?.copyWith(color: r.muted)),
          ],
          if (pkg.description != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(pkg.description!, style: text.bodyMedium),
          ],
          if (features.isNotEmpty)
            ListGroup(
              header: l10n.whatsIncluded,
              children: [
                for (final f in features)
                  ListRow(
                    icon: f.icon,
                    title: f.text,
                    trailing: f.gift ? StatusChip(label: l10n.giftLabel, tone: Tone.info) : null,
                  ),
              ],
            ),
          if (pkg.branches.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s12),
            Text(
              l10n.branchesList(AppDates.list(context, pkg.branches)),
              style: text.bodySmall?.copyWith(color: r.muted),
            ),
          ],
          if (canBuy && modes.length > 1) ...[
            SectionHeader(l10n.howToPay, key: TourKeys.of('detailPay')),
            for (final m in modes) ...[
              KeyedSubtree(
                key: TourKeys.of('detailPay_$m'),
                child: PayOption.forMode(
                  context,
                  m,
                  holdHours: config.holdHours,
                  selected: m == mode,
                  onTap: _busy ? null : () => setState(() => _mode = m),
                ),
              ),
              const SizedBox(height: AppSpace.s8),
            ],
          ],
        ],
      )),
      bottomNavigationBar: canBuy && mode != null
          ? _Cta(key: TourKeys.of('detailBuy'), pkg: pkg, mode: mode, busy: _busy, showHint: modes.length == 1, onPressed: () => _buy(mode))
          : null,
    );
  }
}

/// Sticky bottom action: one contained button naming what happens (and the amount for cards).
class _Cta extends StatelessWidget {
  const _Cta({
    super.key,
    required this.pkg,
    required this.mode,
    required this.busy,
    required this.showHint,
    required this.onPressed,
  });

  final CatalogPackage pkg;
  final String mode;
  final bool busy;

  /// The hint repeats the chosen option's text, so it only shows when there is no choice on screen.
  final bool showHint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final config = SessionScope.of(context).appConfig;
    final amount = formatAmount(pkg.price!);
    final (IconData icon, String label, String hint) = switch (mode) {
      'online' => (Icons.lock_outline, l10n.payAmountByCard(amount), l10n.payByCardOptionHint),
      'instapay' => (Icons.swap_horiz, l10n.buyWithInstapay, l10n.payInstapayOptionHint),
      _ => (Icons.shopping_bag_outlined, l10n.orderPayAtGym, l10n.payAtGymOptionHint(config.holdHours)),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.surface,
        border: Border(top: BorderSide(color: r.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PressScale(
                builder: (_, states) => FilledButton.icon(
                  statesController: states,
                  onPressed: busy ? null : onPressed,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  icon: BusySwap(busy: busy, child: Icon(icon)),
                  label: Text(label),
                ),
              ),
              if (showHint) ...[
                const SizedBox(height: AppSpace.s8),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: r.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
