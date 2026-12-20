import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Keeps the old content on screen while another day, branch or month loads: dimmed, with a thin
/// progress line, and locked, so nothing is changed on the one being left.
class StaleContent extends StatelessWidget {
  const StaleContent({super.key, required this.stale, required this.child});

  final bool stale;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Also takes the keyboard away from a field being typed in.
      ExcludeFocus(
        excluding: stale,
        child: IgnorePointer(
          ignoring: stale,
          child: AnimatedOpacity(
            opacity: stale ? .5 : 1,
            duration: AppMotion.of(context, AppMotion.fast),
            curve: AppMotion.ease,
            child: child,
          ),
        ),
      ),
      if (stale) const PositionedDirectional(top: 0, start: 0, end: 0, child: LinearProgressIndicator(minHeight: 2)),
    ],
  );
}
