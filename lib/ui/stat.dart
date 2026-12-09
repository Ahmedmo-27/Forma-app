import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_type.dart';

enum StatSize { lg, sm }

/// The signature numeral: a big Barlow Condensed value with an overline label,
/// e.g. "12/20 · SESSIONS LEFT". Colour is inherited, so it works on the
/// background (ink) and inside the brand block (on-primary).
class Stat extends StatelessWidget {
  const Stat({super.key, required this.value, this.label, this.total, this.size = StatSize.lg});

  final String value;
  final String? total;
  final String? label;
  final StatSize size;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final fontSize = size == StatSize.lg ? 56.0 : 36.0;
    final numStyle = ScoreText.score.copyWith(fontSize: fontSize, height: .88, color: color);
    return Semantics(
      label: [total == null ? value : '$value / $total', ?label].join(' '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Numbers always read left to right, also in Arabic ("12/20").
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text.rich(
              TextSpan(
                text: value,
                style: numStyle,
                children: [
                  if (total != null)
                    TextSpan(
                      text: '/$total',
                      style: numStyle.copyWith(
                        fontSize: fontSize * .45,
                        fontWeight: FontWeight.w700,
                        color: color.withValues(alpha: .7),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: AppSpace.s4),
            Text(
              label!.toUpperCase(),
              style: TextStyle(
                fontFamily: AppType.body,
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: color.withValues(alpha: .8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
