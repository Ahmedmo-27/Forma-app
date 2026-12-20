import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import '../help/help_page.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/news.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import 'home_shell.dart' show canOpenSection;

/// Every notification the gym sent, newest first, grouped by day. Opening it marks nothing read;
/// tapping a row does, and opens its place the way a tapped push does.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _scroll = ScrollController();
  List<NewsItem>? _items;
  String? _next;
  bool _unreadOnly = false;
  bool _failed = false;
  bool _loadingMore = false;

  /// Bumped on every fresh load, so a late answer for an old filter is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final gen = ++_generation;
    try {
      final page = await SessionScope.read(context).news(unreadOnly: _unreadOnly);
      if (!mounted || gen != _generation) return;
      setState(() {
        _items = page.items;
        _next = page.nextCursor;
        _failed = false;
      });
    } catch (_) {
      if (mounted && gen == _generation) setState(() => _failed = true);
    }
  }

  void _maybeLoadMore() {
    if (_next == null || _loadingMore || _scroll.position.extentAfter > 400) return;
    _loadMore();
  }

  Future<void> _loadMore() async {
    final gen = _generation;
    setState(() => _loadingMore = true);
    try {
      final page = await SessionScope.read(context).news(before: _next, unreadOnly: _unreadOnly);
      if (!mounted || gen != _generation) return;
      setState(() {
        _items = [...?_items, ...page.items];
        _next = page.nextCursor;
      });
    } catch (_) {
      // The next scroll tries again.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _setFilter(bool unreadOnly) {
    if (unreadOnly == _unreadOnly) return;
    setState(() {
      _unreadOnly = unreadOnly;
      _items = null;
      _next = null;
      _failed = false;
    });
    _load();
  }

  /// Marks every row on screen read at once; puts them back if the server refuses.
  Future<void> _markAll() async {
    final items = _items;
    if (items == null || items.isEmpty) return;
    final session = SessionScope.read(context);
    final before = session.newsUnread.value;
    setState(() => _items = [for (final i in items) i.asRead()]);
    session.newsUnread.value = 0;
    try {
      await session.readAllNews(items.first.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _items = items);
      session.newsUnread.value = before;
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  void _open(NewsItem item) {
    final session = SessionScope.read(context);
    if (!item.read) {
      setState(() => _items = [for (final i in _items!) i.id == item.id ? i.asRead() : i]);
      session.newsUnread.value = (session.newsUnread.value - 1).clamp(0, 1 << 30);
      session.readNews(item.id).catchError((_) {});
    }
    if (item.section.isNotEmpty && canOpenSection(session.appConfig, item.section)) {
      // The shell closes this screen and lands where the push would.
      session.push.open(item.section);
      return;
    }
    _showText(item);
  }

  void _showText(NewsItem item) {
    final lang = Localizations.localeOf(context).languageCode;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final text = Theme.of(ctx).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title(lang), style: text.titleLarge),
                const SizedBox(height: AppSpace.s4),
                Text(
                  AppDates.dateTime(ctx, item.createdAt),
                  style: text.bodySmall?.copyWith(color: FormaRoles.of(ctx).muted),
                ),
                const SizedBox(height: AppSpace.s16),
                Text(item.body(lang), style: text.bodyLarge),
              ],
            ),
          ),
        );
      },
    );
  }

  String _dayLabel(DateTime d) {
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return context.l10n.newsToday;
    if (day == today.subtract(const Duration(days: 1))) return context.l10n.newsYesterday;
    return AppDates.day(context, d);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _items;
    final anyUnread = items?.any((i) => !i.read) ?? false;

    final rows = <Widget>[];
    String? lastDay;
    for (final item in items ?? const <NewsItem>[]) {
      final day = _dayLabel(item.createdAt);
      if (day != lastDay) {
        rows.add(SectionHeader(day));
        lastDay = day;
      }
      rows.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
          child: _NewsRow(key: rows.length == 1 ? TourKeys.of('newsRow0') : null, item: item, onTap: () => _open(item)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newsTitle),
        actions: [
          if (anyUnread)
            IconButton(
              key: TourKeys.of('newsMarkAll'),
              icon: const Icon(Icons.done_all),
              tooltip: l10n.newsMarkAllRead,
              onPressed: _markAll,
            ),
          const HelpButton(tab: 'news'),
        ],
      ),
      body: PageWidth(child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s32),
          children: [
            Wrap(
              key: TourKeys.of('newsFilter'),
              spacing: AppSpace.s8,
              children: [
                ChoiceChip(label: Text(l10n.newsAll), selected: !_unreadOnly, onSelected: (_) => _setFilter(false)),
                ChoiceChip(label: Text(l10n.newsUnread), selected: _unreadOnly, onSelected: (_) => _setFilter(true)),
              ],
            ),
            if (items == null && _failed)
              EmptyState(
                icon: Icons.cloud_off_outlined,
                message: l10n.newsLoadFailed,
                actionLabel: l10n.tryAgain,
                onAction: () {
                  setState(() => _failed = false);
                  _load();
                },
              )
            else if (items == null)
              const Padding(
                padding: EdgeInsetsDirectional.only(top: AppSpace.s16),
                child: SkeletonList.cards(count: 5, height: 72, gap: AppSpace.s8),
              )
            else if (items.isEmpty)
              EmptyState(
                key: TourKeys.of('newsEmpty'),
                icon: _unreadOnly ? Icons.mark_email_read_outlined : Icons.notifications_none,
                message: _unreadOnly ? l10n.newsAllCaughtUp : l10n.newsEmpty,
              )
            else
              FadeIn(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
              ),
            if (_loadingMore)
              const Padding(
                padding: EdgeInsetsDirectional.all(AppSpace.s16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      )),
    );
  }
}

/// One news item: kind icon, title, text and time. Unread is bold, dotted and tinted, never colour alone.
class _NewsRow extends StatelessWidget {
  const _NewsRow({super.key, required this.item, required this.onTap});
  final NewsItem item;
  final VoidCallback onTap;

  static IconData _icon(String section) => switch (section) {
    'orders' => Icons.receipt_long_outlined,
    'bookings' || 'schedule' => Icons.event_outlined,
    'packages' => Icons.card_membership_outlined,
    'requests' => Icons.assignment_outlined,
    'coaching' || 'coach' => Icons.fitness_center,
    'training' => Icons.insights_outlined,
    _ => Icons.campaign_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final unread = !item.read;
    final title = item.title(lang);
    final body = item.body(lang);
    final time = AppDates.time(context, item.createdAt);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [if (unread) l10n.newsUnreadLabel, title, body, time].join('. '),
      child: Material(
        color: unread ? Color.alphaBlend(r.primary.withValues(alpha: .07), r.surface) : r.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: unread ? r.borderStrong : r.border),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpace.targetMin),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpace.s12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: r.surfaceSunken,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(_icon(item.section), size: 22, color: r.ink),
                  ),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleSmall?.copyWith(fontWeight: unread ? FontWeight.w800 : FontWeight.w600),
                        ),
                        if (body.isNotEmpty)
                          Text(
                            body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium?.copyWith(color: r.muted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(time, style: text.bodySmall?.copyWith(color: r.muted)),
                      if (unread) ...[
                        const SizedBox(height: AppSpace.s8),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: r.primaryInk, shape: BoxShape.circle),
                        ),
                      ],
                    ],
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
