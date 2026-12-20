import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/coaching_api.dart';
import '../../help/help_page.dart';
import '../../help/tour_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../models/training.dart';
import '../../state/session_scope.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../coaching/coaching_screen.dart';
import '../coaching/progress_view.dart';
import '../home_shell.dart';
import 'log_workout_screen.dart';
import 'pt_preview_screen.dart';
import 'training_text.dart';

/// A workout can be logged or changed this many days back (the server's limit).
const ownWorkoutPastDays = 30;

/// My training, as a tab of the shell or inside [TrainingScreen]: log a workout, tips, streak, records, history.
class TrainingHome extends StatefulWidget {
  const TrainingHome({super.key, this.api, this.tourPrefix = 'trainingTab'});

  /// For tests; built from the session otherwise.
  final CoachingApi? api;

  /// Tour key prefix: the shell tab and a pushed [TrainingScreen] can be mounted at once.
  final String tourPrefix;

  @override
  State<TrainingHome> createState() => _TrainingHomeState();
}

class _TrainingHomeState extends State<TrainingHome> {
  CoachingApi? _api;
  TrainingOverview? _data;
  bool _offline = false;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_api != null) return;
    _api = widget.api ?? coachingApiFor(SessionScope.read(context));
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _api!.training();
      if (!mounted) return;
      setState(() {
        _data = res.overview;
        _offline = res.offline;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) _load();
  }

  Future<void> _log([OwnWorkout? workout]) async {
    var draft = workout == null ? await _api!.store.readDraft() : null;
    if (!mounted) return;
    if (draft != null) {
      final l10n = context.l10n;
      final goOn = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.trainingDraftTitle),
          content: Text(l10n.trainingDraftBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.trainingDraftDiscard)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.trainingDraftContinue)),
          ],
        ),
      );
      if (goOn == null) return; // Closed without choosing: the draft stays.
      if (!goOn) {
        draft = null;
        await _api!.store.writeDraft(null);
      }
      if (!mounted) return;
    }
    await _open(LogWorkoutScreen(api: _api!, overview: _data!, workout: workout, draft: draft));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    final List<Widget> children;
    if (data == null) {
      children = [
        if (_error == null)
          const SkeletonList()
        else
          EmptyState(
            icon: Icons.cloud_off_outlined,
            message: actionErrorText(context, _error!),
            actionLabel: l10n.tryAgain,
            onAction: _load,
          ),
      ];
    } else {
      final p = widget.tourPrefix;
      final parts = SessionScope.of(context).appConfig.training;
      final oldest = DateKey.add(data.today, -ownWorkoutPastDays);
      children = [
        if (_offline || _error != null) ...[
          AppAlert(
            tone: Tone.warning,
            icon: _offline ? Icons.wifi_off_rounded : null,
            message: _offline ? l10n.coachingOfflineData : actionErrorText(context, _error!),
            actionLabel: l10n.tryAgain,
            onAction: _load,
          ),
          const SizedBox(height: AppSpace.s12),
        ],
        if (data.streakWeeks != null) ...[_ScoreCard(key: TourKeys.of('${p}_score'), data: data), const SizedBox(height: AppSpace.s12)],
        FilledButton.icon(
          key: TourKeys.of('${p}_log'),
          onPressed: _log,
          icon: const Icon(Icons.add),
          label: Text(l10n.trainingLogWorkout),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
        ),
        if (data.insights.isNotEmpty) ...[
          SectionHeader(l10n.trainingTips, key: TourKeys.of('${p}_tips')),
          for (final i in data.insights) ...[
            _InsightCard(
              insight: i,
              onPt: i.offerPt && parts.ptPreview ? () => _open(PtPreviewScreen(api: _api)) : null,
            ),
            const SizedBox(height: AppSpace.s8),
          ],
        ],
        if (parts.measurements || parts.ptPreview) ...[
          const SizedBox(height: AppSpace.gapSection),
          ListGroup(
            children: [
              if (parts.measurements)
                ListRow(
                  icon: Icons.monitor_weight_outlined,
                  title: l10n.myProgress,
                  subtitle: l10n.trainingMeasurementsHint,
                  onTap: () => _open(ProgressScreen(api: _api)),
                ),
              if (parts.ptPreview)
                ListRow(
                  key: TourKeys.of('${p}_pt'),
                  icon: Icons.sports_outlined,
                  title: l10n.personalTraining,
                  subtitle: l10n.trainingPtHint,
                  onTap: () => _open(PtPreviewScreen(api: _api)),
                ),
            ],
          ),
        ],
        if (data.records.isNotEmpty)
          ListGroup(
            key: TourKeys.of('${p}_records'),
            header: l10n.trainingRecords,
            children: [
              for (final rec in data.records)
                ListRow(
                  icon: Icons.emoji_events_outlined,
                  title: rec.name.of(l10n.localeName),
                  subtitle:
                      '${setText(l10n, rec.trackingType, rec.set)} · ${AppDates.date(context, DateKey.parse(rec.date))}',
                ),
            ],
          ),
        SectionHeader(l10n.trainingMyWorkouts, key: TourKeys.of('${p}_workouts')),
        if (data.workouts.isEmpty)
          EmptyState(icon: Icons.fitness_center, message: l10n.trainingNoWorkouts)
        else
          ListGroup(
            children: [
              for (final w in data.workouts)
                ListRow(
                  icon: w.pending ? Icons.cloud_upload_outlined : Icons.fitness_center,
                  title: w.title.isEmpty ? AppDates.day(context, DateKey.parse(w.date)) : w.title,
                  subtitle: [
                    if (w.pending) l10n.trainingWaiting,
                    if (w.feedback != null) l10n.coachNoteBadge,
                    if (w.title.isNotEmpty) AppDates.date(context, DateKey.parse(w.date)),
                    AppDates.list(context, w.exercises.map((e) => e.exercise.name.of(l10n.localeName))),
                  ].join(' · '),
                  // One that was never sent must stay open to fix or delete, however old.
                  onTap: !w.pending && w.date.compareTo(oldest) < 0 ? null : () => _log(w),
                ),
            ],
          ),
      ];
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: FadeIn(
        key: ValueKey(data != null),
        child: ListView(
          // Short page; build it all so tours can spotlight rows further down on small phones.
          scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s32),
          children: children,
        ),
      ),
    );
  }
}

/// [TrainingHome] as its own page, opened from Home when the bottom bar has no room for a tab.
class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key, this.api});

  final CoachingApi? api;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.trainingTab),
      actions: const [HelpButton(tab: 'training')],
    ),
    body: PageWidth(child: TrainingHome(api: api, tourPrefix: 'trainingScreen')),
  );
}

/// Week streak, visits and how many are left to the next milestone.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({super.key, required this.data});

  final TrainingOverview data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = data.nextMilestone;
    final visits = data.visits ?? 0;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.s32,
            runSpacing: AppSpace.s12,
            children: [
              Stat(value: '${data.streakWeeks}', label: l10n.trainingWeekStreak, size: StatSize.sm),
              Stat(value: '$visits', label: l10n.trainingVisits, size: StatSize.sm),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: AppSpace.s8),
            Text(
              l10n.trainingToMilestone(next - visits, next),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FormaRoles.of(context).muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight, this.onPt});

  final TrainingInsight insight;
  final VoidCallback? onPt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final (title, body) = insightText(l10n, insight);
    final icon = switch (insight.type) {
      InsightType.record => Icons.emoji_events_outlined,
      InsightType.stall => Icons.trending_flat,
      InsightType.weightFlat => Icons.monitor_weight_outlined,
      InsightType.noPlan => Icons.event_available_outlined,
      InsightType.streak => Icons.local_fire_department_outlined,
    };
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: r.primaryInk),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                Text(body, style: text.bodyMedium?.copyWith(color: r.muted)),
                if (onPt != null) ...[
                  const SizedBox(height: AppSpace.s8),
                  OutlinedButton(onPressed: onPt, child: Text(l10n.trainingSeePt)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Home's way in: goes to the My training tab when the shell has one, otherwise opens [TrainingScreen].
class TrainingEntryCard extends StatelessWidget {
  const TrainingEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListGroup(
      children: [
        ListRow(
          icon: Icons.insights_outlined,
          title: l10n.trainingTab,
          subtitle: l10n.trainingHomeHint,
          onTap: () {
            final shell = ShellNavigator.maybeOf(context);
            if (shell != null && shell.has('training')) {
              shell.select('training');
            } else {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TrainingScreen()));
            }
          },
        ),
      ],
    );
  }
}
