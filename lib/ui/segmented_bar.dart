import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// Session progress: one segment per session up to [maxSegments], a plain
/// linear bar above that. [onBrand] switches to on-primary for use inside the
/// seed-coloured brand block. It fills (or empties) smoothly when [filled] changes.
class SegmentedBar extends StatelessWidget {
  const SegmentedBar({
    super.key,
    required this.total,
    required this.filled,
    this.onBrand = false,
    this.maxSegments = 30,
    this.semanticLabel,
  });

  final int total;
  final int filled;
  final bool onBrand;
  final int maxSegments;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final on = onBrand ? r.onPrimary : r.primaryInk;
    final off = onBrand ? r.onPrimary.withValues(alpha: .22) : r.surfaceSunken;
    final count = total < 0 ? 0 : total;
    final done = filled.clamp(0, count);
    final Widget bar;
    if (count == 0) {
      bar = const SizedBox(height: 10);
    } else {
      bar = TweenAnimationBuilder<double>(
        tween: Tween(end: done.toDouble()),
        duration: AppMotion.of(context, AppMotion.base),
        curve: AppMotion.ease,
        builder: (_, shown, _) => _bar(count, shown, on, off),
      );
    }
    return Semantics(
      label: semanticLabel,
      value: '$done / $count',
      child: ExcludeSemantics(child: bar),
    );
  }

  Widget _bar(int count, double shown, Color on, Color off) {
    if (count > maxSegments) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: LinearProgressIndicator(value: shown / count, minHeight: 10, color: on, backgroundColor: off),
      );
    }
    return SizedBox(
      height: 10,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(off, on, (shown - i).clamp(0, 1)),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
