import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/env.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import 'coaching_screen.dart';

/// One exercise of today's workout: picture, name, coach notes, and a row per set with a tick and the actual
/// reps and weight.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.ticks,
    required this.onChanged,
    this.onSetDone,
    this.onOpenDetail,
    this.readOnly = false,
  });

  final int index;
  final PlanExercise exercise;
  final WorkoutTicks ticks;

  /// A tick or an actual value changed.
  final VoidCallback onChanged;

  /// A set was just ticked done (starts the rest timer).
  final ValueChanged<PlanExercise>? onSetDone;

  /// Opens the technique sheet (photos, machine, steps) when the header is tapped.
  final ValueChanged<PlanExercise>? onOpenDetail;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final meta = [
      if (exercise.equipmentLabel != null) exercise.equipmentLabel!,
      if (exercise.restSec != null && exercise.restSec! > 0) l10n.coachingRestSeconds(exercise.restSec!),
      if (exercise.tempo != null) l10n.coachingTempo(exercise.tempo!),
    ];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onOpenDetail != null && exercise.hasDetail ? () => onOpenDetail!(exercise) : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExerciseThumb(url: exercise.thumbnailUrl),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [if (exercise.supersetGroup != null) exercise.supersetGroup!, exercise.name.of(lang)].join(' · '),
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (meta.isNotEmpty) Text(meta.join(' · '), style: text.bodySmall?.copyWith(color: r.muted)),
                    ],
                  ),
                ),
                if (onOpenDetail != null && exercise.hasDetail) Icon(Icons.info_outline, size: 20, color: r.muted),
              ],
            ),
          ),
          if (exercise.notes.isNotEmpty) ...[const SizedBox(height: AppSpace.s8), Text(exercise.notes, style: text.bodySmall)],
          const SizedBox(height: AppSpace.s8),
          for (var s = 0; s < exercise.sets.length; s++)
            SetRow(
              key: ValueKey('set-$index-$s'),
              number: s + 1,
              set: exercise.sets[s],
              entry: ticks.entry(index, s),
              readOnly: readOnly,
              onChanged: (justDone) {
                onChanged();
                if (justDone) onSetDone?.call(exercise);
              },
            ),
        ],
      ),
    );
  }
}

/// The exercise picture (public library photos only), or a dumbbell tile.
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({super.key, this.url, this.size = 56});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final resolved = Env.resolveAssetUrl(url);
    final fallback = Container(
      width: size,
      height: size,
      color: r.surfaceSunken,
      child: Icon(Icons.fitness_center, color: r.muted),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: resolved == null
          ? fallback
          : Image.network(
              resolved,
              width: size,
              height: size,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

/// One set: tick, "Set 2 · 8–12 × 60 kg", and the actual reps and kg.
class SetRow extends StatefulWidget {
  const SetRow({super.key, required this.number, required this.set, required this.entry, required this.onChanged, this.readOnly = false});

  final int number;
  final PlanSet set;
  final SetEntry entry;

  /// Called after the entry changed; true when the set was just ticked done.
  final ValueChanged<bool> onChanged;
  final bool readOnly;

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late final _reps = TextEditingController(text: widget.entry.actualReps?.toString() ?? '');
  late final _kg = TextEditingController(text: widget.entry.actualWeightKg == null ? '' : fmtNum(widget.entry.actualWeightKg, places: 2));

  @override
  void dispose() {
    _reps.dispose();
    _kg.dispose();
    super.dispose();
  }

  String _target(AppLocalizations l10n) {
    final s = widget.set;
    final parts = <String>[if (s.repsLabel != null) s.repsLabel!, if (s.repsLabel == null && s.durationSec != null) '${s.durationSec}s'];
    final reps = parts.join();
    final kg = s.targetWeightKg == null ? null : '${fmtNum(s.targetWeightKg, places: 2)} ${l10n.coachingKg}';
    return [if (reps.isNotEmpty) reps, ?kg].join(' × ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final e = widget.entry;
    final target = _target(l10n);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
      child: Row(
        children: [
          Checkbox(
            value: e.done,
            semanticLabel: l10n.coachingMarkSet(widget.number),
            onChanged: widget.readOnly
                ? null
                : (v) {
                    setState(() => e.done = v ?? false);
                    widget.onChanged(e.done);
                  },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.set.isWarmup
                      ? '${l10n.coachingSetLabel(widget.number)} · ${l10n.coachingWarmup}'
                      : l10n.coachingSetLabel(widget.number),
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: e.done ? r.muted : r.ink),
                ),
                if (target.isNotEmpty)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(target, style: ScoreText.num.copyWith(color: r.muted)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          _NumField(
            controller: _reps,
            label: l10n.coachingReps,
            decimal: false,
            enabled: !widget.readOnly,
            onChanged: (v) {
              e.actualReps = int.tryParse(v.trim());
              widget.onChanged(false);
            },
          ),
          const SizedBox(width: AppSpace.s8),
          _NumField(
            controller: _kg,
            label: l10n.coachingKg,
            decimal: true,
            enabled: !widget.readOnly,
            onChanged: (v) {
              e.actualWeightKg = double.tryParse(v.trim().replaceAll(',', '.'));
              widget.onChanged(false);
            },
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({required this.controller, required this.label, required this.decimal, required this.onChanged, this.enabled = true});

  final TextEditingController controller;
  final String label;
  final bool decimal;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    child: TextField(
      controller: controller,
      enabled: enabled,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]')),
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: onChanged,
    ),
  );
}
