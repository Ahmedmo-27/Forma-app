import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import 'coaching_charts.dart';
import 'coaching_screen.dart';

/// kcal, protein, carbs and fat eaten versus the day's targets.
class MacroRings extends StatelessWidget {
  const MacroRings({super.key, required this.eaten, required this.targets, this.tolerancePct = 5});

  final Nutrients eaten;
  final NutritionTargets targets;
  final double tolerancePct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.spaceAround,
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s12,
      children: [
        MacroRing(label: l10n.coachingKcal, value: eaten.kcal, target: targets.kcal, tolerancePct: tolerancePct),
        MacroRing(label: l10n.coachingProtein, value: eaten.proteinG, target: targets.proteinG, tolerancePct: tolerancePct),
        MacroRing(label: l10n.coachingCarbs, value: eaten.carbsG, target: targets.carbsG, tolerancePct: tolerancePct),
        MacroRing(label: l10n.coachingFat, value: eaten.fatG, target: targets.fatG, tolerancePct: tolerancePct),
      ],
    );
  }
}

/// "150 g · 240 kcal · P 30 · C 10 · F 8"
String itemLine(AppLocalizations l10n, MealItem item) {
  final qty = item.unitLabel == 'g' ? '${fmtNum(item.quantity)} g' : '${fmtNum(item.quantity)} ${item.unitLabel}';
  final n = item.nutrients;
  return '$qty · ${n.kcal.round()} ${l10n.coachingKcal} · P ${fmtNum(n.proteinG)} · C ${fmtNum(n.carbsG)} · F ${fmtNum(n.fatG)}';
}

/// One meal: tick the whole meal or single items. Alternatives show under their item.
class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.index, required this.meal, this.ticks, this.onChanged});

  final int index;
  final Meal meal;

  /// Null in the plan overview (read only).
  final MealTicks? ticks;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final t = ticks;
    final mealDone = t?.mealDone(index) ?? false;
    return SurfaceCard(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s8, AppSpace.s12, AppSpace.s16, AppSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (t != null)
                Checkbox(
                  value: mealDone,
                  semanticLabel: '${meal.name}: ${l10n.coachingAteMeal}',
                  onChanged: (v) {
                    t.meal(index).done = v ?? false;
                    onChanged?.call();
                  },
                )
              else
                const SizedBox(width: AppSpace.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal.name, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        [if (meal.time != null) meal.time!, '${meal.totals.kcal.round()} ${l10n.coachingKcal}'].join(' · '),
                        style: ScoreText.num.copyWith(color: r.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (meal.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpace.s8, top: AppSpace.s4),
              child: Text(meal.notes, style: text.bodySmall),
            ),
          for (var i = 0; i < meal.items.length; i++)
            _ItemRow(
              item: meal.items[i],
              lang: lang,
              done: t?.itemDone(index, i),
              locked: mealDone,
              onChanged: t == null
                  ? null
                  : (v) {
                      final tick = t.meal(index);
                      if (v) {
                        tick.itemsDone.add(i);
                      } else {
                        tick.itemsDone.remove(i);
                      }
                      onChanged?.call();
                    },
            ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.lang, this.done, this.locked = false, this.onChanged});

  final MealItem item;
  final String lang;
  final bool? done;

  /// The whole meal is ticked, so single items can't be unticked.
  final bool locked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (done != null)
            Checkbox(
              value: done,
              semanticLabel: item.name.of(lang),
              onChanged: locked || onChanged == null ? null : (v) => onChanged!(v ?? false),
            )
          else
            const SizedBox(width: AppSpace.s24),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name.of(lang), style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(itemLine(l10n, item), style: text.bodySmall?.copyWith(color: r.muted)),
                  for (final alt in item.alternatives)
                    Text(
                      l10n.coachingOr('${alt.name.of(lang)} (${itemLine(l10n, alt)})'),
                      style: text.bodySmall?.copyWith(color: r.muted, fontStyle: FontStyle.italic),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
