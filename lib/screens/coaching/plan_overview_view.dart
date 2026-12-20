import 'package:flutter/material.dart';

import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import 'coaching_screen.dart';
import 'exercise_detail_sheet.dart';
import 'meal_card.dart';
import 'workout_card.dart';

/// The whole plan, read only: every workout day of the week, and every nutrition day type with its meals and
/// targets.
class PlanOverviewView extends StatefulWidget {
  const PlanOverviewView({super.key, required this.api});

  final CoachingApi api;

  @override
  State<PlanOverviewView> createState() => _PlanOverviewViewState();
}

class _PlanOverviewViewState extends State<PlanOverviewView> {
  CoachingPlans? _plans;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final plans = await widget.api.plans();
      if (!mounted) return;
      setState(() {
        _plans = plans;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = _plans;
    final List<Widget> children;
    if (p == null && _error == null) {
      children = const [SkeletonList()];
    } else if (p == null) {
      children = [
        EmptyState(icon: Icons.cloud_off_outlined, message: actionErrorText(context, _error!), actionLabel: l10n.tryAgain, onAction: _load),
      ];
    } else if (p.workoutPlan == null && p.nutritionPlan == null) {
      children = [EmptyState(icon: Icons.fitness_center, title: l10n.coachingTab, message: planReasonText(l10n, p.workoutReason))];
    } else {
      children = [
        SectionHeader(l10n.coachingWorkoutPlan),
        if (p.workoutPlan == null)
          AppAlert(tone: Tone.neutral, message: planReasonText(l10n, p.workoutReason))
        else ...[
          _PlanTitle(plan: p.workoutPlan!),
          for (final day in p.workoutDays) _WorkoutDayTile(day: day, api: widget.api),
        ],
        SectionHeader(l10n.coachingMealPlan),
        if (p.nutritionPlan == null)
          AppAlert(tone: Tone.neutral, message: planReasonText(l10n, p.nutritionReason))
        else ...[
          _PlanTitle(plan: p.nutritionPlan!),
          for (final type in p.dayTypes) _DayTypeTile(dayType: type),
        ],
      ];
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: FadeIn(
        key: ValueKey(p != null),
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s32),
          children: children,
        ),
      ),
    );
  }
}

class _PlanTitle extends StatelessWidget {
  const _PlanTitle({required this.plan});

  final PlanHeader plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = FormaRoles.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plan.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (plan.notes.isNotEmpty) Text(plan.notes, style: text.bodySmall?.copyWith(color: r.muted)),
        ],
      ),
    );
  }
}

String _weekdays(BuildContext context, List<int> days) =>
    days.isEmpty ? context.l10n.coachingAnyDay : AppDates.list(context, [for (final d in days) weekdayName(context, d)]);

class _WorkoutDayTile extends StatelessWidget {
  const _WorkoutDayTile({required this.day, required this.api});

  final WorkoutDay day;
  final CoachingApi api;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
      child: SurfaceCard(
        padding: EdgeInsetsDirectional.zero,
        child: ExpansionTile(
          shape: const Border(),
          title: Text(day.name, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          subtitle: Text('${_weekdays(context, day.weekdays)} · ${l10n.coachingExerciseCount(day.exercises.length)}'),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, 0, AppSpace.s16, AppSpace.s12),
          children: [
            if (day.notes.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(day.notes, style: text.bodySmall),
              ),
            for (final ex in day.exercises)
              InkWell(
                onTap: ex.hasDetail ? () => showExerciseDetail(context, api, ex) : null,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpace.s8),
                  child: Row(
                    children: [
                      ExerciseThumb(url: ex.thumbnailUrl, size: 40),
                      const SizedBox(width: AppSpace.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex.name.of(lang), style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                            Text(_setsSummary(l10n, ex), style: text.bodySmall?.copyWith(color: r.muted)),
                          ],
                        ),
                      ),
                      if (ex.hasDetail) Icon(Icons.info_outline, size: 20, color: r.muted),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// "3 × 8–12 · 60 kg"
  static String _setsSummary(AppLocalizations l10n, PlanExercise ex) {
    final working = ex.sets.where((s) => !s.isWarmup).toList();
    final first = working.isNotEmpty ? working.first : (ex.sets.isNotEmpty ? ex.sets.first : null);
    final parts = <String>[
      '${working.isEmpty ? ex.sets.length : working.length} × ${first?.repsLabel ?? (first?.durationSec != null ? '${first!.durationSec}s' : '–')}',
      if (first?.targetWeightKg != null) '${fmtNum(first!.targetWeightKg, places: 2)} ${l10n.coachingKg}',
      if (ex.restSec != null && ex.restSec! > 0) l10n.coachingRestSeconds(ex.restSec!),
    ];
    return parts.join(' · ');
  }
}

class _DayTypeTile extends StatelessWidget {
  const _DayTypeTile({required this.dayType});

  final DayType dayType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final t = dayType.targets;
    final targets = [
      if (t.kcal != null) '${t.kcal!.round()} ${l10n.coachingKcal}',
      if (t.proteinG != null) '${l10n.coachingProtein} ${fmtNum(t.proteinG)} g',
      if (t.carbsG != null) '${l10n.coachingCarbs} ${fmtNum(t.carbsG)} g',
      if (t.fatG != null) '${l10n.coachingFat} ${fmtNum(t.fatG)} g',
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
      child: SurfaceCard(
        padding: EdgeInsetsDirectional.zero,
        child: ExpansionTile(
          shape: const Border(),
          title: Text(dayType.name, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          subtitle: Text(_weekdays(context, dayType.weekdays)),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s8, 0, AppSpace.s8, AppSpace.s12),
          children: [
            if (targets.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: AppSpace.s8, bottom: AppSpace.s8),
                  child: Text('${l10n.coachingDailyTargets}: ${targets.join(' · ')}', style: text.bodySmall),
                ),
              ),
            for (var i = 0; i < dayType.meals.length; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
                child: MealCard(index: i, meal: dayType.meals[i]),
              ),
          ],
        ),
      ),
    );
  }
}
