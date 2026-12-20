import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/occupancy.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Home-screen card: how busy the member's branch is now, as a percent of capacity,
/// and today's peak hours. A branch switcher shows when the gym has several.
class GymBusynessCard extends StatelessWidget {
  const GymBusynessCard({super.key, required this.occupancy, required this.branchId, required this.onBranchChanged});

  final GymOccupancy occupancy;
  final String? branchId;
  final ValueChanged<String> onBranchChanged;

  static Tone toneOf(BusyLevel level) => switch (level) {
        BusyLevel.quiet => Tone.success,
        BusyLevel.moderate => Tone.info,
        BusyLevel.busy => Tone.warning,
        BusyLevel.packed => Tone.error,
      };

  @override
  Widget build(BuildContext context) {
    final b = occupancy.branch(branchId);
    if (b == null) return const SizedBox.shrink();
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final level = b.level;
    // Older servers send no percent: approximate from the level.
    final percent = b.percent ?? ((level?.index ?? 0) + 1) * 25;
    final peakLine = _peakLine(context, b);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: level == null
                    ? Text(l10n.peakHoursTitle, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))
                    : Text(
                        _levelLabel(context, level),
                        style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: toneOf(level).filled(r).$1),
                      ),
              ),
              if (occupancy.branches.length > 1) _BranchPicker(occupancy: occupancy, selected: b, onChanged: onBranchChanged),
            ],
          ),
          if (level != null) ...[
            const SizedBox(height: AppSpace.s12),
            Row(
              children: [
                _CapacityRing(level: level, percent: percent),
                const SizedBox(width: AppSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.capacityNow(percent), style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        b.count != null ? l10n.busyNowWithCount(b.count!) : l10n.busyNowHint,
                        style: text.bodySmall?.copyWith(color: r.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (peakLine != null) ...[
            const SizedBox(height: AppSpace.s12),
            Row(
              children: [
                Icon(Icons.schedule_outlined, size: 16, color: b.isPeakNow ? Tone.warning.filled(r).$1 : r.muted),
                const SizedBox(width: AppSpace.s8),
                Expanded(child: Text(peakLine, style: text.bodyMedium)),
                if (b.isPeakNow) StatusChip(label: l10n.peakNowChip, tone: Tone.warning),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _levelLabel(BuildContext context, BusyLevel level) {
    final l10n = context.l10n;
    return switch (level) {
      BusyLevel.quiet => l10n.busyQuiet,
      BusyLevel.moderate => l10n.busyModerate,
      BusyLevel.busy => l10n.busyBusy,
      BusyLevel.packed => l10n.busyPacked,
    };
  }

  /// "Peak hours until 9:00 PM", "Peak today 5:00 PM – 9:00 PM", or the day's windows once they're over.
  static String? _peakLine(BuildContext context, BranchOccupancy b) {
    final l10n = context.l10n;
    String t(String hhmm) => _formatTime(context, hhmm);
    if (b.isPeakNow && b.currentPeak != null) return l10n.peakUntil(t(b.currentPeak!.end));
    if (b.nextPeak != null) return l10n.peakToday(t(b.nextPeak!.start), t(b.nextPeak!.end));
    if (b.today.isNotEmpty) return l10n.peakOverToday;
    return b.level == null ? null : l10n.noPeakToday;
  }

  static String _formatTime(BuildContext context, String hhmm) {
    final parts = hhmm.split(':');
    final time = TimeOfDay(hour: int.tryParse(parts.first) ?? 0, minute: int.tryParse(parts.last) ?? 0);
    return MaterialLocalizations.of(context).formatTimeOfDay(time, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));
  }
}

/// A circle filled to the capacity percent, in the level's tone, with the percent inside.
class _CapacityRing extends StatelessWidget {
  const _CapacityRing({required this.level, required this.percent});
  final BusyLevel level;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Semantics(
      label: '${GymBusynessCard._levelLabel(context, level)}, ${context.l10n.capacityNow(percent)}',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: percent.clamp(0, 100) / 100,
                strokeWidth: 8,
                strokeAlign: BorderSide.strokeAlignInside,
                color: GymBusynessCard.toneOf(level).filled(r).$1,
                backgroundColor: r.surfaceSunken,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$percent%',
                    textDirection: TextDirection.ltr,
                    style: ScoreText.num.copyWith(color: r.ink),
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

class _BranchPicker extends StatelessWidget {
  const _BranchPicker({required this.occupancy, required this.selected, required this.onChanged});
  final GymOccupancy occupancy;
  final BranchOccupancy selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return PopupMenuButton<String>(
      tooltip: context.l10n.chooseBranch,
      initialValue: selected.locationId,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final b in occupancy.branches) PopupMenuItem(value: b.locationId, child: Text(b.name)),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpace.targetMin, maxWidth: 160),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                selected.name,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge?.copyWith(color: r.primaryInk),
              ),
            ),
            Icon(Icons.expand_more, size: 18, color: r.primaryInk),
          ],
        ),
      ),
    );
  }
}
