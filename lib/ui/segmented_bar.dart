import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// Session progress: one segment per session up to [maxSegments], a plain
/// linear bar above that. [onBrand] switches to on-primary for use inside the
/// seed-coloured brand block.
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
    } else if (count > maxSegments) {
      bar = ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: LinearProgressIndicator(value: done / count, minHeight: 10, color: on, backgroundColor: off),
      );
    } else {
      bar = SizedBox(
        height: 10,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i < done ? on : off,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      value: '$done / $count',
      child: ExcludeSemantics(child: bar),
    );
  }
}
