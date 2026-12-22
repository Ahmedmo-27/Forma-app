import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// One month as a grid, with the days the member came in filled in. Weeks start on Saturday, like the streak.
class VisitCalendar extends StatelessWidget {
  const VisitCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.days,
    this.onPrevious,
    this.onNext,
    this.onShare,
    this.pending,
  });

  /// Any time in the month shown.
  final DateTime month;
  final DateTime today;

  /// Days of [month] with a visit.
  final Set<int> days;

  /// Null turns the arrow off: nothing earlier or later to show.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Null hides the button.
  final VoidCallback? onShare;

  /// Shown under the days while the month's visits are not all here: loading, or why it failed.
  final Widget? pending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    final first = DateTime(month.year, month.month);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final blanks = (first.weekday + 1) % 7; // Saturday = 0.
    final title = AppDates.month(context, first);
    // Day of the month in each cell; outside 1..count is blank.
    final cells = [for (var i = 0; i < ((blanks + count) / 7).ceil() * 7; i++) i - blanks + 1];
    return SurfaceCard(
      padding: const EdgeInsetsDirectional.all(AppSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(tooltip: material.previousMonthTooltip, onPressed: onPrevious, icon: const Icon(Icons.chevron_left)),
              Expanded(
                child: Text(title, textAlign: TextAlign.center, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ),
              IconButton(tooltip: material.nextMonthTooltip, onPressed: onNext, icon: const Icon(Icons.chevron_right)),
            ],
          ),
          Semantics(
            container: true,
            label: pending == null ? l10n.calendarDaysTrained(days.length, title) : title,
            excludeSemantics: true,
            child: Column(
              children: [
                Row(
                  children: [
                    // 3 January 1970 was a Saturday.
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Text(
                          AppDates.weekdayNarrow(context, DateTime(1970, 1, 3 + i)),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: text.labelSmall?.copyWith(color: r.muted, letterSpacing: 0),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                for (var week = 0; week < cells.length; week += 7)
                  Row(
                    children: [
                      for (final day in cells.sublist(week, week + 7))
                        Expanded(
                          child: day < 1 || day > count
                              ? const SizedBox.shrink()
                              : _Day(
                                  day: day,
                                  visited: days.contains(day),
                                  isToday: DateUtils.isSameDay(DateTime(month.year, month.month, day), today),
                                ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          if (pending case final pending?) ...[const SizedBox(height: AppSpace.s8), pending],
          if (onShare != null) ...[
            const SizedBox(height: AppSpace.s8),
            TextButton.icon(onPressed: onShare, icon: const Icon(Icons.share_outlined), label: Text(l10n.shareMonth)),
          ],
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.visited, required this.isToday});

  final int day;
  final bool visited;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Center(
      child: Container(
        width: 34,
        height: 34,
        margin: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s2),
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: visited ? r.brandGradient : null,
          border: isToday ? Border.all(color: visited ? r.ink : r.primaryInk, width: 2) : null,
        ),
        // Large text shrinks to fit the day.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$day', style: ScoreText.num.copyWith(color: visited ? r.onPrimary : r.muted)),
        ),
      ),
    );
  }
}
