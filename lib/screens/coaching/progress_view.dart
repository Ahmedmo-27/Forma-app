import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/coaching_api.dart';
import '../../help/tour_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../state/session_scope.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import 'add_measurement_screen.dart';
import 'coaching_charts.dart';
import 'coaching_screen.dart';

/// "My progress" as its own page, opened from the profile page.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, this.api});

  /// For tests; built from the session otherwise.
  final CoachingApi? api;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  CoachingApi? _api;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api ??= widget.api ?? coachingApiFor(SessionScope.read(context));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.myProgress)),
    body: PageWidth(child: ProgressView(api: _api!)),
  );
}

/// Streak and the last 30 days of ticks (gyms with coaching plans), then the member's body measurements (InBody) with a weight trend.
class ProgressView extends StatefulWidget {
  const ProgressView({super.key, required this.api});

  final CoachingApi api;

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  CoachingHistory? _history;
  MeasurementList? _measurements;
  Object? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (history, measurements) = await (
        widget.api.plansOn ? widget.api.history() : Future<CoachingHistory?>.value(),
        widget.api.measurements(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _history = history;
        _measurements = measurements;
        _error = null;
        _loaded = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        // Two calls at once: the error a member can act on is the first one's.
        _error = e is ParallelWaitError ? (e.errors.$1 ?? e.errors.$2)?.error : e;
        _loaded = true;
      });
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AddMeasurementScreen(api: widget.api)));
    if (saved == true) _load();
  }

  Future<void> _delete(Measurement m) async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.coachingDeleteTitle,
      body: l10n.coachingDeleteBody,
      confirmLabel: l10n.coachingDelete,
    );
    if (!ok || !mounted) return;
    try {
      await widget.api.deleteMeasurement(m.id);
      if (!mounted) return;
      showActionSnack(context, l10n.coachingDeleted);
      _load();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final h = _history;
    final m = _measurements;
    final List<Widget> children;
    if (!_loaded) {
      children = const [SkeletonList()];
    } else if (m == null) {
      children = [
        EmptyState(
          icon: Icons.cloud_off_outlined,
          message: _error == null ? l10n.loadFailed : actionErrorText(context, _error!),
          actionLabel: l10n.tryAgain,
          onAction: _load,
        ),
      ];
    } else {
      final weights = [
        for (final x in m.items)
          if (x.weightKg != null) TrendPoint(x.measuredAt, x.weightKg!),
      ];
      children = [
        if (h != null) _HistoryCard(key: TourKeys.of('progressHistory'), history: h),
        SectionHeader(l10n.coachingMeasurements),
        if (m.items.isNotEmpty) ...[
          OutlinedButton.icon(
            key: TourKeys.of('progressAdd'),
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: Text(l10n.coachingAddMeasurement),
          ),
          const SizedBox(height: AppSpace.s12),
        ],
        if (m.items.isEmpty)
          EmptyState(
            key: TourKeys.of('progressEmpty'),
            icon: Icons.monitor_weight_outlined,
            message: l10n.coachingNoMeasurements,
            actionLabel: l10n.coachingAddMeasurement,
            onAction: _add,
          )
        else ...[
          if (weights.length >= 2) ...[
            SurfaceCard(
              key: TourKeys.of('progressTrend'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.coachingWeightTrend, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  if (m.sinceFirstWeightKg != null || m.sinceFirstBodyFatPct != null)
                    Text(
                      '${l10n.coachingSinceStart}: ${[if (m.sinceFirstWeightKg != null) '${_signed(m.sinceFirstWeightKg!)} ${l10n.coachingKg}', if (m.sinceFirstBodyFatPct != null) '${l10n.coachingBodyFat} ${_signed(m.sinceFirstBodyFatPct!)}%'].join(' · ')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FormaRoles.of(context).muted),
                    ),
                  const SizedBox(height: AppSpace.s12),
                  TrendChart(points: weights, semanticLabel: l10n.coachingWeightTrend, unit: l10n.coachingKg),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s12),
          ],
          ListGroup(
            key: TourKeys.of('progressList'),
            children: [for (final x in m.items) _MeasurementRow(m: x, onDelete: x.canDelete ? () => _delete(x) : null)],
          ),
        ],
      ];
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: FadeIn(
        key: ValueKey(m != null),
        child: ListView(
          // Build it all so tours can spotlight sections further down.
          scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s32),
          children: children,
        ),
      ),
    );
  }
}

String _signed(double v) => '${v > 0 ? '+' : ''}${fmtNum(v)}';

/// Streak, active days, and a 30-day grid: a filled square for a day with ticks, stronger the more was done.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({super.key, required this.history});

  final CoachingHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final days = <String>[];
    for (var key = history.from; key.compareTo(history.to) <= 0; key = DateKey.add(key, 1)) {
      days.add(key);
      if (days.length > 120) break;
    }
    final active = history.days.where((d) => d.active).length;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.s32,
            runSpacing: AppSpace.s12,
            children: [
              Stat(value: '${history.streak}', label: l10n.coachingStreak, size: StatSize.sm),
              Stat(value: '$active', total: '${days.length}', label: l10n.coachingActiveDays, size: StatSize.sm),
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          Text(l10n.coachingLast30Days, style: text.labelMedium?.copyWith(color: r.muted)),
          const SizedBox(height: AppSpace.s8),
          Wrap(
            spacing: AppSpace.s4,
            runSpacing: AppSpace.s4,
            children: [for (final key in days) _DayCell(date: key, day: history.on(key), isToday: key == history.today)],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.date, this.day, this.isToday = false});

  final String date;
  final HistoryDay? day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final d = day;
    final active = d?.active ?? false;
    final strength = d == null ? 0.0 : (d.score == 0 && active ? .35 : d.score.clamp(.35, 1.0));
    final parsed = DateKey.parse(date);
    final label = [
      AppDates.date(context, parsed),
      if (d != null && d.setsTotal > 0) '${context.l10n.coachingSetsDone} ${d.setsDone}/${d.setsTotal}',
      if (d != null && d.mealsTotal > 0) '${context.l10n.coachingMealsDone} ${d.mealsDone}/${d.mealsTotal}',
    ].join(', ');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? r.primary.withValues(alpha: strength) : r.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: isToday ? Border.all(color: r.ink, width: 1.5) : null,
        ),
        child: Text(
          '${parsed.day}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: active && strength > .6 ? r.onPrimary : r.muted),
        ),
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  const _MeasurementRow({required this.m, this.onDelete});

  final Measurement m;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final parts = <String>[
      if (m.weightKg != null)
        '${fmtNum(m.weightKg)} ${l10n.coachingKg}${m.deltaWeightKg != null && m.deltaWeightKg != 0 ? ' (${_signed(m.deltaWeightKg!)})' : ''}',
      if (m.bodyFatPct != null) '${l10n.coachingBodyFat} ${fmtNum(m.bodyFatPct)}%',
      if (m.skeletalMuscleMassKg != null) '${l10n.coachingMuscle} ${fmtNum(m.skeletalMuscleMassKg)} ${l10n.coachingKg}',
    ];
    final subtitle = [
      AppDates.date(context, m.measuredAt),
      if (!m.recordedByMember) l10n.coachingAddedByGym,
      if (m.coachComment.isNotEmpty) l10n.coachingCoachComment(m.coachComment),
    ].join(' · ');
    return ListRow(
      title: parts.isEmpty ? '–' : parts.join(' · '),
      subtitle: subtitle,
      icon: Icons.monitor_weight_outlined,
      trailing: onDelete == null
          ? null
          : IconButton(
              tooltip: l10n.coachingDelete,
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: r.muted),
            ),
    );
  }
}
