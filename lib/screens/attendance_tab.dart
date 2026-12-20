import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/attendance.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Check-in history, paged 20 at a time.
class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key});

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  final _items = <CheckIn>[];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  /// The page last asked for, so Try again asks for the same one.
  int _asked = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
  }

  /// Back to the first page; the list on screen stays until it arrives.
  Future<void> _reload() => _load(1);

  Future<void> _loadMore() async {
    if (_hasMore) await _load(_page + 1);
  }

  Future<void> _load(int number) async {
    if (_loading) return;
    _asked = number;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await SessionScope.read(context).attendance(page: number);
      if (!mounted) return;
      setState(() {
        if (number == 1) _items.clear();
        _items.addAll(page.items);
        _page = page.page;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Newest first, grouped by calendar month. A month's count is only shown
    // once it is fully loaded (an older month follows, or there are no more pages).
    final months = <DateTime, List<CheckIn>>{};
    for (final c in _items) {
      final at = c.at;
      final key = at == null ? DateTime(0) : DateTime(at.year, at.month);
      (months[key] ??= []).add(c);
    }
    final keys = months.keys.toList();

    final children = <Widget>[];
    for (var i = 0; i < keys.length; i++) {
      final key = keys[i];
      final list = months[key]!;
      final complete = i < keys.length - 1 || !_hasMore;
      children.add(
        _MonthHeader(
          title: key.year == 0 ? l10n.checkInGym : AppDates.month(context, key),
          count: complete ? list.length : null,
        ),
      );
      children.add(ListGroup(key: i == 0 ? TourKeys.of('checkinsFirst') : null, children: [for (final c in list) _CheckInRow(checkIn: c)]));
    }
    if (_failed) {
      children.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpace.s12),
          child: AppAlert(tone: Tone.error, message: l10n.loadFailed, actionLabel: l10n.tryAgain, onAction: () => _load(_asked)),
        ),
      );
    } else if (_page == 0 || (_loading && _hasMore)) {
      children.add(
        _items.isEmpty
            ? const Padding(padding: EdgeInsetsDirectional.only(top: AppSpace.s16), child: SkeletonList())
            : const Padding(
                padding: EdgeInsetsDirectional.all(AppSpace.s24),
                child: Center(child: CircularProgressIndicator()),
              ),
      );
    } else if (_items.isEmpty) {
      children.add(EmptyState(key: TourKeys.of('checkinsEmpty'), icon: Icons.history, message: l10n.noCheckIns));
    }

    return RefreshIndicator(
      onRefresh: _reload,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels > n.metrics.maxScrollExtent - 200) _loadMore();
          return false;
        },
        child: FadeIn(
          key: ValueKey(_page > 0),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s24),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// "DECEMBER 2026" with the month's check-in count in numerals at the end.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.title, this.count});
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.s4,
        end: AppSpace.s4,
        top: AppSpace.s16,
        bottom: AppSpace.s8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall!.copyWith(color: r.muted, letterSpacing: 1.3),
              ),
            ),
          ),
          if (count != null)
            Text(
              '$count',
              style: ScoreText.time.copyWith(color: r.ink),
            ),
        ],
      ),
    );
  }
}

class _CheckInRow extends StatelessWidget {
  const _CheckInRow({required this.checkIn});
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = checkIn;
    final subtitle = [if (c.at != null) AppDates.dateTime(context, c.at!), if (c.branch != null) c.branch!].join(' · ');
    return ListRow(
      icon: switch (c.kind) {
        CheckInKind.session => Icons.groups_outlined,
        CheckInKind.pt => Icons.fitness_center,
        CheckInKind.gym => AppIcons.checkIn,
      },
      title: switch (c.kind) {
        CheckInKind.session => c.sessionName ?? l10n.checkInSession,
        CheckInKind.pt => l10n.personalTraining,
        CheckInKind.gym => l10n.checkInGym,
      },
      subtitle: subtitle.isEmpty ? null : subtitle,
    );
  }
}
