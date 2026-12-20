import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_type.dart';

enum StatSize { lg, sm }

/// The signature numeral: a big Barlow Condensed value with an overline label,
/// e.g. "12/20 · SESSIONS LEFT". Colour is inherited, so it works on the
/// background (ink) and inside the brand block (on-primary). A whole number counts to its new
/// value when it changes; screen readers get the final value only.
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
    final number = int.tryParse(value);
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
            child: number == null || '$number' != value
                ? _number(value, numStyle)
                : TweenAnimationBuilder<int>(
                    tween: IntTween(end: number),
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.ease,
                    builder: (_, shown, _) => _number('$shown', numStyle),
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

  Widget _number(String shown, TextStyle style) => Text.rich(
    TextSpan(
      text: shown,
      style: style,
      children: [
        if (total != null)
          TextSpan(
            text: '/$total',
            style: style.copyWith(
              fontSize: style.fontSize! * .45,
              fontWeight: FontWeight.w700,
              color: style.color!.withValues(alpha: .7),
            ),
          ),
      ],
    ),
  );
}
