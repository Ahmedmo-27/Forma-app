import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env.dart';
import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import 'workout_card.dart';

/// Opens the technique sheet of a plan exercise: photos, the machine, steps and cues, plus the coach's notes.
Future<void> showExerciseDetail(BuildContext context, CoachingApi api, PlanExercise exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => _ExerciseDetailBody(api: api, exercise: exercise, scroll: scroll),
    ),
  );
}

class _ExerciseDetailBody extends StatefulWidget {
  const _ExerciseDetailBody({required this.api, required this.exercise, required this.scroll});

  final CoachingApi api;
  final PlanExercise exercise;
  final ScrollController scroll;

  @override
  State<_ExerciseDetailBody> createState() => _ExerciseDetailBodyState();
}

class _ExerciseDetailBodyState extends State<_ExerciseDetailBody> {
  late Future<ExerciseDetail> _future = widget.api.exerciseDetail(widget.exercise);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final ex = widget.exercise;
    return FutureBuilder<ExerciseDetail>(
      future: _future,
      builder: (context, snap) {
        final d = snap.data;
        final children = <Widget>[
          Text(ex.name.of(lang), style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          if (ex.notes.isNotEmpty) ...[const SizedBox(height: AppSpace.s8), AppAlert(tone: Tone.neutral, message: ex.notes)],
          const SizedBox(height: AppSpace.s12),
          if (snap.connectionState != ConnectionState.done)
            const SkeletonList()
          else if (d == null)
            EmptyState(
              icon: Icons.cloud_off_outlined,
              message: actionErrorText(context, snap.error ?? l10n.loadFailed),
              actionLabel: l10n.tryAgain,
              onAction: () => setState(() => _future = widget.api.exerciseDetail(ex)),
            )
          else
            FadeIn(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _detail(context, d, lang)),
            ),
        ];
        return ListView(
          controller: widget.scroll,
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s32),
          children: children,
        );
      },
    );
  }

  List<Widget> _detail(BuildContext context, ExerciseDetail d, String lang) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final steps = d.instructions.of(lang);
    final cues = d.cues.of(lang);
    final machineName = [d.machineName?.of(lang), d.gymMachineLabel].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final video = Uri.tryParse(d.mediaUrl ?? '');
    final also = d.secondaryMuscles.where((m) => m != d.primaryMuscle).map(l10n.coachingMuscleName).toList();
    return [
      if (d.imageUrls.isNotEmpty)
        SizedBox(
          height: 220,
          child: PageView(
            children: [
              for (final url in d.imageUrls)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpace.s8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: AppImage(
                      Env.resolveAssetUrl(url)!,
                      excludeFromSemantics: true,
                      fallback: Container(
                        color: r.surfaceSunken,
                        child: Icon(Icons.fitness_center, color: r.muted),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      if (d.primaryMuscle != null) ...[
        SectionHeader(l10n.coachingMusclesWorked),
        Text(l10n.coachingMuscleName(d.primaryMuscle!), style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
        if (also.isNotEmpty) Text(l10n.coachingAlsoWorks(AppDates.list(context, also)), style: text.bodyMedium?.copyWith(color: r.muted)),
      ],
      if (machineName.isNotEmpty || d.machineImageUrl != null) ...[
        SectionHeader(l10n.coachingMachine),
        Row(
          children: [
            ExerciseThumb(url: d.machineImageUrl, size: 72),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Text(machineName, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
      if (video != null && video.scheme == 'https')
        Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpace.s12),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.play_circle_outline),
            label: Text(l10n.coachingWatchDemo),
            onPressed: () => launchUrl(video, mode: LaunchMode.externalApplication),
          ),
        ),
      SectionHeader(l10n.coachingHowTo),
      if (steps.isEmpty)
        Text(l10n.coachingNoSteps, style: text.bodyMedium?.copyWith(color: r.muted))
      else
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text('${i + 1}.', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
                ),
                Expanded(child: Text(steps[i], style: text.bodyMedium)),
              ],
            ),
          ),
      if (cues.isNotEmpty) ...[
        SectionHeader(l10n.coachingTips),
        for (final cue in cues)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 18, color: r.muted),
                const SizedBox(width: AppSpace.s8),
                Expanded(child: Text(cue, style: text.bodyMedium)),
              ],
            ),
          ),
      ],
    ];
  }
}
