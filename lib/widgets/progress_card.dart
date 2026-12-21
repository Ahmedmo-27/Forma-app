import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/visit_progress.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Home's "Your progress": the month ring and the week streak with its flame. The badges are on Check-ins.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.progress, this.unlimited = false, this.onTap});

  final VisitProgress progress;

  /// The member's package has unlimited check-ins: the ring shows no "of 12" goal.
  final bool unlimited;

  /// Opens Check-ins; null hides the arrow.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final p = progress;
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          MonthRing(value: unlimited ? 1 : p.monthRing, count: p.thisMonth, showGoal: !unlimited),
          const SizedBox(width: AppSpace.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Flame(lit: p.weekStreak > 0),
                    const SizedBox(width: AppSpace.s12),
                    Flexible(
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: r.ink),
                        child: Stat(value: '${p.weekStreak}', label: l10n.progressWeekStreak, size: StatSize.sm),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
                Text(
                  p.weekStreak > 0 ? l10n.progressKeepStreak : l10n.progressStartStreak,
                  style: text.bodySmall?.copyWith(color: r.muted),
                ),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right, color: r.muted),
        ],
      ),
    );
  }
}

/// The badges (streak + visit milestones) and how far the next visit badge is.
class BadgesCard extends StatelessWidget {
  const BadgesCard({super.key, required this.progress});

  final VisitProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = progress;
    final next = p.nextMilestone;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.progressBadges(
              p.earned + VisitProgress.streakMilestones.where((w) => p.weekStreak >= w).length,
              VisitProgress.milestones.length + VisitProgress.streakMilestones.length,
            ),
            child: SizedBox(
              // The medal and one line of text under it, at any text size.
              height: 56 + MediaQuery.textScalerOf(context).scale(18),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final w in VisitProgress.streakMilestones)
                    _Badge(count: w, unit: l10n.progressBadgeWeeks, earned: p.weekStreak >= w, flame: true),
                  for (final m in VisitProgress.milestones)
                    _Badge(count: m, unit: l10n.progressBadgeVisits, earned: p.total >= m),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          Text(
            next == null ? l10n.progressAllBadges : l10n.progressNextBadge(next - p.total, next),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpace.s8),
          TweenAnimationBuilder<double>(
            tween: Tween(end: p.toNext),
            duration: AppMotion.of(context, AppMotion.slow),
            curve: AppMotion.ease,
            builder: (_, v, _) => LinearProgressIndicator(value: v),
          ),
        ],
      ),
    );
  }
}

/// Apple-Fitness-style ring: visits this month against [VisitProgress.monthGoal].
class MonthRing extends StatelessWidget {
  const MonthRing({super.key, required this.value, required this.count, this.showGoal = true, this.size = 96});

  /// Off: just the count, no "/12".
  final bool showGoal;

  final double value;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    return Semantics(
      label: showGoal ? l10n.progressMonthRing(count, VisitProgress.monthGoal) : '$count ${l10n.progressThisMonth}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: AppMotion.of(context, AppMotion.slow * 2),
            curve: AppMotion.ease,
            builder: (context, v, child) => CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(
                value: v,
                track: r.surfaceSunken,
                gradient: r.brandGradient,
                dir: Directionality.of(context),
              ),
              child: child,
            ),
            child: SizedBox.square(
              dimension: size,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                // Fits big text sizes inside the ring.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text.rich(
                      TextSpan(
                        text: '$count',
                        style: ScoreText.stat.copyWith(color: r.ink),
                        children: [
                          if (showGoal)
                            TextSpan(
                              text: '/${VisitProgress.monthGoal}',
                              style: ScoreText.num.copyWith(color: r.muted),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s8),
          SizedBox(
            width: size,
            child: Text(
              l10n.progressThisMonth.toUpperCase(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: r.muted, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.track, required this.gradient, required this.dir});

  final double value;
  final Color track;
  final Gradient gradient;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    canvas.drawArc(
      arc,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (value <= 0) return;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..shader = gradient.createShader(rect, textDirection: dir)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.gradient != gradient || old.dir != dir;
}

/// The streak flame; it breathes a few times when shown while the streak is alive.
class _Flame extends StatefulWidget {
  const _Flame({required this.lit});
  final bool lit;

  @override
  State<_Flame> createState() => _FlameState();
}

class _FlameState extends State<_Flame> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Flame old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = AppMotion.of(context, AppMotion.base) == Duration.zero;
    if (widget.lit && !still) {
      if (!_c.isAnimating && _c.value == 0) _c.repeat(reverse: true, count: 6); // three breaths, then rest
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final circle = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: widget.lit ? r.warningContainer : r.surfaceSunken, shape: BoxShape.circle),
      child: Icon(Icons.local_fire_department_rounded, size: 28, color: widget.lit ? r.warning : r.subtle),
    );
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: circle,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count, required this.unit, required this.earned, this.flame = false});

  final int count;
  final String unit;
  final bool earned;
  final bool flame;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final ink = earned ? r.onPrimary : r.subtle;
    return Semantics(
      label: l10n.progressBadgeA11y(count, unit, earned ? l10n.progressEarned : l10n.progressLocked),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpace.s12),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: earned ? r.brandGradient : null,
                color: earned ? null : r.surfaceSunken,
                shape: BoxShape.circle,
                boxShadow: earned ? r.cardShadow : null,
              ),
              padding: const EdgeInsetsDirectional.all(AppSpace.s4),
              // "1000" and large text sizes shrink to fit the medal.
              child: FittedBox(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (flame) Icon(Icons.local_fire_department_rounded, size: 14, color: ink),
                      Text('$count', style: ScoreText.num.copyWith(color: ink)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(unit, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: earned ? r.ink : r.subtle)),
          ],
        ),
      ),
    );
  }
}
