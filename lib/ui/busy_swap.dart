import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'fade_in.dart';

/// Swaps a button's label or icon (or the whole button) for a spinner while [busy], in the same
/// space, so nothing around it moves. Screen readers keep hearing the label.
class BusySwap extends StatelessWidget {
  const BusySwap({super.key, required this.busy, this.size = 18, this.color, required this.child});

  final bool busy;
  final double size;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: AlignmentDirectional.center,
    children: [
      ExcludeFocus(
        excluding: busy,
        child: IgnorePointer(
          ignoring: busy,
          child: AnimatedOpacity(
            opacity: busy ? 0 : 1,
            alwaysIncludeSemantics: true,
            duration: AppMotion.of(context, AppMotion.fast),
            child: child,
          ),
        ),
      ),
      if (busy)
        Positioned.fill(
          child: Center(
            child: FadeIn(
              from: Offset.zero,
              child: SizedBox.square(
                dimension: size,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              ),
            ),
          ),
        ),
    ],
  );
}
