import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/coach_note_card.dart';
import '../../widgets/share_month.dart';

/// My coach → Monthly report: a month of PT (sessions, visits, workouts, records, plan followed, weight, check-ins)
/// with the coach's notes. Only months with PT can be picked.
class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key, required this.api});

  final CoachingApi api;

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  MonthlyReport? _report;
  Object? _error;
  String? _month;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_report == null && _error == null) _load();
  }

  Future<void> _load() async {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final month = _month;
    try {
      final report = await widget.api.monthlyReport(month: month, arabic: arabic);
      if (mounted && month == _month) {
        setState(() {
          _report = report;
          _month = report.month;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted && month == _month) {
        setState(() {
          _report = null;
          _error = e;
        });
      }
    }
  }

  DateTime _monthDate(String key) => DateTime.tryParse('$key-15') ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final report = _report;
    final noPt = _error is ApiException && (_error as ApiException).statusCode == 403;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: PageWidth(child: RefreshIndicator(
        onRefresh: _load,
        child: FadeIn(
          key: ValueKey(report != null),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s32),
            children: [
              if (report == null && _error == null)
                const SkeletonList()
              else if (noPt)
                EmptyState(icon: Icons.insights_outlined, message: l10n.reportNeedsPt)
              else if (report == null)
                EmptyState(icon: Icons.cloud_off_outlined, message: actionErrorText(context, _error!), actionLabel: l10n.tryAgain, onAction: _load)
              else ...[
                if (report.months.length > 1)
                  DropdownButton<String>(
                    value: _month,
                    isExpanded: true,
                    items: [
                      for (final m in report.months) DropdownMenuItem(value: m, child: Text(AppDates.month(context, _monthDate(m)))),
                    ],
                    onChanged: (m) {
                      if (m == null || m == _month) return;
                      setState(() => _month = m);
                      _load();
                    },
                  )
                else
                  Text(AppDates.month(context, _monthDate(report.month)), style: text.titleMedium),
                const SizedBox(height: AppSpace.s12),
                StaleContent(
                  stale: _month != report.month,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _numbers(context, report),
                  ),
                ),
              ],
            ],
          ),
        ),
      )),
    );
  }

  List<Widget> _numbers(BuildContext context, MonthlyReport report) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    String pct(num? v) => v == null ? '—' : '${v.round()}%';
    return [
      ListGroup(
        children: [
          ListRow(icon: Icons.fitness_center, title: l10n.reportPtSessions, trailing: Text('${report.ptSessions}')),
          ListRow(icon: Icons.login, title: l10n.reportVisits, trailing: Text('${report.visits}')),
          ListRow(icon: Icons.checklist, title: l10n.reportWorkouts, trailing: Text('${report.workouts}')),
          ListRow(icon: Icons.emoji_events_outlined, title: l10n.reportRecords, trailing: Text('${report.records.length}')),
          ListRow(icon: Icons.track_changes, title: l10n.reportPlanFollowed, trailing: Text(pct(report.planPct))),
          if (report.mealsPct != null)
            ListRow(icon: Icons.restaurant_outlined, title: l10n.reportMealsFollowed, trailing: Text(pct(report.mealsPct))),
          if (report.weightStart != null && report.weightEnd != null)
            ListRow(
              icon: Icons.monitor_weight_outlined,
              title: l10n.reportWeight,
              trailing: Text(l10n.reportWeightChange(report.weightStart!.toString(), report.weightEnd!.toString()), textDirection: TextDirection.ltr),
            ),
          ListRow(icon: Icons.fact_check_outlined, title: l10n.checkInTitle, trailing: Text('${report.checkIns}')),
        ],
      ),
      if (report.records.isNotEmpty) ...[
        const SizedBox(height: AppSpace.s12),
        Text(l10n.reportNewRecords(report.records.join(' · ')), style: text.bodyMedium?.copyWith(color: r.muted)),
      ],
      if (report.visits > 0) ...[
        const SizedBox(height: AppSpace.s12),
        // The numbers to be proud of: never the weight or the coach's notes.
        OutlinedButton.icon(
          onPressed: () => showShareMonth(
            context,
            month: _monthDate(report.month),
            stats: [
              (report.visits, l10n.reportVisits),
              if (report.workouts > 0) (report.workouts, l10n.reportWorkouts),
              if (report.records.isNotEmpty) (report.records.length, l10n.reportRecords),
            ],
          ),
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.shareMonth),
        ),
      ],
      if (report.notes.isNotEmpty) ...[
        SectionHeader(l10n.coachNotesTitle),
        for (final n in report.notes)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
            child: CoachNoteCard(note: n.note, heading: n.date.isEmpty ? '' : AppDates.day(context, DateKey.parse(n.date))),
          ),
      ],
    ];
  }
}

/// My coach → the renew prompt: progress since PT started next to a button that asks the gym to renew (PT packages
/// are sold at the desk, so the head coach and sales follow up).
class PtRenewalCard extends StatelessWidget {
  const PtRenewalCard({super.key, required this.renewal, required this.onRenew});

  final PtRenewal renewal;

  /// Null while sending.
  final VoidCallback? onRenew;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final w = renewal.weightChangeKg;
    final progress = [
      l10n.renewWorkouts(renewal.workouts),
      l10n.renewPtSessions(renewal.ptSessions),
      if (renewal.records > 0) l10n.renewRecords(renewal.records),
      if (w != null && w != 0) l10n.renewWeight('${w > 0 ? '+' : ''}$w'),
    ];
    final end = DateTime.tryParse(renewal.endsOn);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            renewal.reason == 'ending_soon' && end != null
                ? l10n.renewEnding(AppDates.date(context, end), renewal.sessionsLeft)
                : l10n.renewFewSessions(renewal.sessionsLeft),
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSpace.s4),
          Text(l10n.renewProgress(AppDates.list(context, progress)), style: text.bodyMedium?.copyWith(color: r.muted)),
          const SizedBox(height: AppSpace.s8),
          if (renewal.requested)
            AppAlert(tone: Tone.success, icon: Icons.check_circle_outline, message: l10n.renewRequested)
          else
            FilledButton(onPressed: onRenew, child: Text(l10n.renewButton)),
        ],
      ),
    );
  }
}
