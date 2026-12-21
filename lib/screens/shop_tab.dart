import 'dart:async';

import 'package:flutter/material.dart';

import '../help/help_page.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/app_config.dart';
import '../models/catalog.dart';
import '../state/package_pager.dart';
import '../state/session_controller.dart';
import '../state/session_scope.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'package_detail_screen.dart';
import 'package_order.dart';

/// Packages per page in Shop.
const shopPageSize = 10;

PackagePager _pagerFor(SessionController session, {String? category}) => PackagePager(
  ({String? category, String? search, required int page}) =>
      session.catalogPackagePage(category: category, search: search, page: page, limit: shopPageSize),
  category: category,
);

/// (hint under the reception card, buy button label) for the gym's payment modes.
(String, String) _payTexts(AppLocalizations l10n, AppConfig config) {
  final modes = config.packagePaymentModes;
  return modes.length > 1
      ? (modes.contains('online') ? l10n.payManyHint : l10n.payBothHint, l10n.buyPackage)
      : config.canPayOnline
      ? (l10n.payCardHint, l10n.buyWithCard)
      : config.canPayInstapay
      ? (l10n.payInstapayHint, l10n.buyWithInstapay)
      : (l10n.payAtGymHint, l10n.orderPayAtGym);
}

/// Buying and opening packages, shared by Shop and a category's list.
mixin _PackageShopping<T extends StatefulWidget> on State<T> {
  String? ordering;

  Future<void> order(CatalogPackage pkg) async {
    final config = SessionScope.read(context).appConfig;
    final mode = await showPayOptionSheet(context, modes: config.packagePaymentModes, holdHours: config.holdHours);
    if (mode == null || !mounted) return;
    await orderPackage(
      context,
      pkg,
      mode,
      onBusy: (b) {
        if (mounted) setState(() => ordering = b ? pkg.id : null);
      },
    );
  }

  void open(CatalogPackage pkg) =>
      Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => PackageDetailScreen(pkg: pkg)));

  /// The first packages have faded in; rows built later by scrolling just appear.
  bool _arrived = false;
  void _setArrived() => _arrived = true;

  Widget packageCard(CatalogPackage pkg, {required bool canOrder, required String orderLabel, Key? key}) => Padding(
    key: key,
    padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
    child: FadeIn(
      play: !_arrived,
      onEnd: _setArrived,
      child: PackageOfferCard(
        pkg: pkg,
        busy: ordering == pkg.id,
        orderLabel: orderLabel,
        onOpen: () => open(pkg),
        onOrder: canOrder && pkg.price != null && pkg.price! > 0 ? () => order(pkg) : null,
      ),
    ),
  );
}

/// What the gym sells. With two or more package categories, Shop opens on
/// category tiles (each with its package count and lowest price) and a tile
/// for every package; a tile opens that category's list, loaded a page at a
/// time. Otherwise the packages are listed here, a page at a time. Drop-in
/// prices follow. With a payment mode on, each package can be bought: by card
/// on the gym's payment page, by InstaPay with a screenshot sent from the app,
/// or paid at reception.
class ShopTab extends StatefulWidget {
  const ShopTab({super.key});

  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> with _PackageShopping {
  PackagePager? _pager;
  CatalogDropIns? _dropIns;

  @override
  void initState() {
    super.initState();
    TourController.instance
      ..bind('shopCategories', _tourOpenAll)
      ..bind('shopPackage0', _tourOpenFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pager = _pagerFor(SessionScope.read(context))..addListener(_changed);
      _load();
    });
  }

  @override
  void dispose() {
    TourController.instance
      ..unbind('shopCategories', _tourOpenAll)
      ..unbind('shopPackage0', _tourOpenFirst);
    _pager?.dispose();
    super.dispose();
  }

  // Tour actions: only open screens.
  void _tourOpenAll() => _openCategory(null, context.l10n.shopAllPackages);
  void _tourOpenFirst() {
    final items = _pager?.items ?? const [];
    if (items.isNotEmpty) open(items.first);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final session = SessionScope.read(context);
    // Drop-ins are extra: if they fail, the packages' own state already says the gym is unreachable.
    final dropIns = session.appConfig.hasDropIns
        ? session.catalogDropIns().then<CatalogDropIns?>((d) => d, onError: (_) => null)
        : null;
    await _pager?.refresh();
    final d = await dropIns;
    if (d != null && mounted) setState(() => _dropIns = d);
  }

  void _openCategory(CatalogCategory? category, String title) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ShopCategoryScreen(category: category, title: title),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pager = _pager;
    final dropIns = _dropIns;
    final config = SessionScope.of(context).appConfig;
    final canOrder = config.canOrderPackages;
    final (hint, orderLabel) = _payTexts(l10n, config);
    final categories = pager?.categories ?? const <CatalogCategory>[];
    final browseByCategory = categories.length > 1;

    final children = <Widget>[
      VisitReceptionCard(key: TourKeys.of('shopReception'), message: canOrder ? hint : null),
      const SizedBox(height: AppSpace.gapSection),
      if (pager == null || pager.initialLoading)
        const SkeletonList.cards(height: 160)
      else if (pager.failed)
        EmptyState(icon: Icons.cloud_off_outlined, message: l10n.catalogLoadFailed)
      else if (pager.items.isEmpty)
        EmptyState(key: TourKeys.of('shopEmpty'), icon: Icons.storefront_outlined, message: l10n.noPackagesYet)
      else if (browseByCategory) ...[
        SectionHeader(l10n.shopCategoriesTitle),
        FadeIn(
          play: !_arrived,
          onEnd: _setArrived,
          child: CategoryTiles(
            key: TourKeys.of('shopCategories'),
            categories: categories,
            total: pager.total,
            onOpen: (c) => _openCategory(c, c == null ? l10n.shopAllPackages : categoryLabel(context, c)),
          ),
        ),
        const SizedBox(height: AppSpace.gapSection),
      ] else ...[
        for (final (i, pkg) in pager.items.indexed)
          packageCard(pkg, canOrder: canOrder, orderLabel: orderLabel, key: i == 0 ? TourKeys.of('shopPackage0') : null),
        PagerFooter(pager: pager),
      ],
      if (dropIns != null && dropIns.enabled && !dropIns.isEmpty && (browseByCategory || !(pager?.hasMore ?? false)))
        DropInsGroup(key: TourKeys.of('shopDropIns'), dropIns: dropIns),
    ];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s24),
        itemCount: children.length,
        // Built lazily, so the footer (which loads the next page) only builds near the end.
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

/// A category's name, or "Other packages" for the uncategorised group.
String categoryLabel(BuildContext context, CatalogCategory c) => c.name ?? context.l10n.shopOtherCategory;

/// Category tiles, two per row: "All packages" first, then each category with
/// how many packages it holds and its lowest price. Tiles rotate through the
/// theme's container colours so neighbours are told apart at a glance.
class CategoryTiles extends StatelessWidget {
  const CategoryTiles({super.key, required this.categories, required this.total, required this.onOpen});

  final List<CatalogCategory> categories;
  final int total;

  /// Opens a category; null opens every package.
  final ValueChanged<CatalogCategory?> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final palette = <(Color, Color)>[
      (r.primaryContainer, r.onPrimaryContainer),
      (r.infoContainer, r.onInfoContainer),
      (r.successContainer, r.onSuccessContainer),
      (r.warningContainer, r.onWarningContainer),
    ];
    final minAll = categories
        .map((c) => c.minPrice)
        .whereType<num>()
        .fold<num?>(null, (a, b) => a == null || b < a ? b : a);
    final tiles = <Widget>[
      _CategoryTile(
        icon: Icons.apps_rounded,
        name: l10n.shopAllPackages,
        count: total,
        minPrice: minAll,
        colors: (r.primary, r.onPrimary),
        onTap: () => onOpen(null),
      ),
      for (final (i, c) in categories.indexed)
        _CategoryTile(
          icon: c.id == CatalogCategory.none ? Icons.more_horiz_rounded : Icons.local_offer_outlined,
          name: categoryLabel(context, c),
          count: c.count,
          minPrice: c.minPrice,
          colors: c.id == CatalogCategory.none ? (r.surfaceSunken, r.ink) : palette[i % palette.length],
          onTap: () => onOpen(c),
        ),
    ];
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[i]),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink()),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.name,
    required this.count,
    required this.minPrice,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final int count;
  final num? minPrice;
  final (Color, Color) colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final (bg, fg) = colors;
    final price = minPrice == null ? null : '${l10n.shopFrom} ${formatAmount(minPrice!)} ${l10n.currencyEgp}';
    return PressScale(
      pressedScale: .98,
      builder: (context, states) => Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          statesController: states,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpace.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 22, color: fg),
                      const Spacer(),
                      Icon(Icons.chevron_right, size: 20, color: fg),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s12),
                  Text(
                    name,
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: fg),
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(l10n.shopPackagesCount(count), style: text.labelMedium?.copyWith(color: fg)),
                  if (price != null)
                    Text(
                      price,
                      style: text.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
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

/// End of a paged list: loads the next page when it scrolls into view, shows
/// a spinner while it loads, and a retry if that failed.
class PagerFooter extends StatelessWidget {
  const PagerFooter({super.key, required this.pager});
  final PackagePager pager;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    if (pager.moreFailed) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
        child: Column(
          children: [
            Text(l10n.shopLoadMoreFailed, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: r.muted)),
            TextButton(onPressed: pager.loadMore, child: Text(l10n.tryAgain)),
          ],
        ),
      );
    }
    if (!pager.hasMore && !pager.loadingMore) return const SizedBox.shrink();
    return _LoadWhenShown(
      key: ValueKey(pager.items.length),
      onShown: pager.loadMore,
      child: const Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpace.s16),
        child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))),
      ),
    );
  }
}

class _LoadWhenShown extends StatefulWidget {
  const _LoadWhenShown({super.key, required this.onShown, required this.child});
  final VoidCallback onShown;
  final Widget child;

  @override
  State<_LoadWhenShown> createState() => _LoadWhenShownState();
}

class _LoadWhenShownState extends State<_LoadWhenShown> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// One category's packages (or all of them), cheapest first, a page at a
/// time, with a name search.
class ShopCategoryScreen extends StatefulWidget {
  const ShopCategoryScreen({super.key, required this.category, required this.title});

  /// Null lists every package.
  final CatalogCategory? category;
  final String title;

  @override
  State<ShopCategoryScreen> createState() => _ShopCategoryScreenState();
}

class _ShopCategoryScreenState extends State<ShopCategoryScreen> with _PackageShopping {
  late final PackagePager _pager;
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _pager = _pagerFor(SessionScope.read(context), category: widget.category?.id)..addListener(_changed);
    _pager.refresh();
    TourController.instance.bind('categoryPackage0', _tourOpenFirst);
  }

  void _tourOpenFirst() {
    if (_pager.items.isNotEmpty) open(_pager.items.first);
  }

  @override
  void dispose() {
    TourController.instance.unbind('categoryPackage0', _tourOpenFirst);
    _debounce?.cancel();
    _search.dispose();
    _pager.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (value.trim() != _pager.search) _pager.refresh(search: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final config = SessionScope.of(context).appConfig;
    final canOrder = config.canOrderPackages;
    final (_, orderLabel) = _payTexts(l10n, config);
    final searching = _pager.search.isNotEmpty;

    final children = <Widget>[
      TextField(
        controller: _search,
        onChanged: _onSearch,
        onSubmitted: (v) {
          _debounce?.cancel();
          _pager.refresh(search: v);
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.shopSearchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _search.clear();
                    _debounce?.cancel();
                    _pager.refresh(search: '');
                  },
                ),
        ),
      ),
      SizedBox(
        height: AppSpace.s12,
        child: _pager.refreshing ? const Center(child: LinearProgressIndicator(minHeight: 2)) : null,
      ),
      if (_pager.initialLoading)
        const SkeletonList.cards(height: 160)
      else if (_pager.failed)
        EmptyState(
          icon: Icons.cloud_off_outlined,
          message: l10n.catalogLoadFailed,
          actionLabel: l10n.tryAgain,
          onAction: _pager.refresh,
        )
      else if (_pager.items.isEmpty)
        EmptyState(
          key: TourKeys.of('categoryEmpty'),
          icon: searching ? Icons.search_off : Icons.storefront_outlined,
          message: searching ? l10n.shopNoMatches : l10n.noPackagesYet,
        )
      else ...[
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpace.s4, bottom: AppSpace.s8),
          child: Text(
            _pager.hasMore
                ? l10n.shopShowingCount(_pager.items.length, _pager.total)
                : l10n.shopPackagesCount(_pager.total),
            style: text.bodySmall?.copyWith(color: r.muted),
          ),
        ),
        for (final (i, pkg) in _pager.items.indexed)
          packageCard(pkg, canOrder: canOrder, orderLabel: orderLabel, key: i == 0 ? TourKeys.of('categoryPackage0') : null),
        PagerFooter(pager: _pager),
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: const [HelpButton(tab: 'shop')]),
      body: RefreshIndicator(
        onRefresh: _pager.refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s24),
          itemCount: children.length,
          itemBuilder: (_, i) => children[i],
        ),
      ),
    );
  }
}

/// A package in Shop: name and length, price in numerals, what it includes as
/// chips, and a footer with Details and one Buy button. Tapping opens the detail.
class PackageOfferCard extends StatelessWidget {
  const PackageOfferCard({super.key, required this.pkg, this.onOrder, this.onOpen, this.orderLabel, this.busy = false});
  final CatalogPackage pkg;

  /// The buy button, shown when set.
  final VoidCallback? onOrder;

  /// Opens the package detail.
  final VoidCallback? onOpen;

  /// Button text; "Order, pay at the gym" by default.
  final String? orderLabel;
  final bool busy;

  static const _maxChips = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final features = packageFeatures(context, pkg);
    final shown = features.take(_maxChips).toList();
    final subtitle = packageSubtitle(context, pkg);
    // Large text: price under the name, and the Buy button on its own row.
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(pkg.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        if (subtitle.isNotEmpty) Text(subtitle, style: text.bodySmall?.copyWith(color: r.muted)),
      ],
    );
    final details = Row(
      mainAxisSize: big ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Flexible(
          child: Text(l10n.packageDetails, style: text.labelLarge?.copyWith(color: r.primaryInk)),
        ),
        Icon(Icons.chevron_right, size: 20, color: r.primaryInk),
      ],
    );
    final buy = onOrder == null
        ? null
        : FilledButton.icon(
            onPressed: busy ? null : onOrder,
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: BusySwap(busy: busy, size: 16, child: const Icon(Icons.shopping_bag_outlined, size: 18)),
            label: Text(orderLabel ?? l10n.orderPayAtGym),
          );

    return PressScale(
      pressedScale: .98,
      builder: (context, states) => Material(
        color: r.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: r.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          statesController: states,
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                child: big
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          name,
                          const SizedBox(height: AppSpace.s8),
                          PriceText(pkg.price, size: 30),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: name),
                          const SizedBox(width: AppSpace.s12),
                          PriceText(pkg.price, size: 30),
                        ],
                      ),
              ),
              if (shown.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, 0, AppSpace.s16, AppSpace.s12),
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      for (final f in shown) _FeatureChip(icon: f.icon, label: f.text),
                      if (features.length > _maxChips) _FeatureChip(label: l10n.moreCount(features.length - _maxChips)),
                    ],
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: r.border)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s8, AppSpace.s12, AppSpace.s8),
                  child: big
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Align(alignment: AlignmentDirectional.centerStart, child: details),
                            ),
                            ?buy,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: details),
                            ?buy,
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label, this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8, vertical: AppSpace.s4),
      decoration: BoxDecoration(color: r.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: r.onPrimaryContainer), const SizedBox(width: AppSpace.s4)],
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: r.onPrimaryContainer)),
          ),
        ],
      ),
    );
  }
}

/// Drop-in prices as a list group: one row per gym day pass or class.
class DropInsGroup extends StatelessWidget {
  const DropInsGroup({super.key, required this.dropIns});
  final CatalogDropIns dropIns;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final rows = [
      for (final o in dropIns.openGym)
        (
          Icons.fitness_center,
          dropIns.openGym.length > 1 ? l10n.gymDayPassBranch(o.name) : l10n.gymDayPass,
          null,
          o.price,
        ),
      for (final s in dropIns.sessions) (Icons.calendar_month_outlined, s.name, s.description, s.price),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.dropInsTitle),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s8),
          child: Text(l10n.dropInsHint, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: r.muted)),
        ),
        ListGroup(
          children: [
            for (final (icon, name, sub, price) in rows)
              ListRow(icon: icon, title: name, subtitle: sub, trailing: PriceText(price)),
          ],
        ),
      ],
    );
  }
}
