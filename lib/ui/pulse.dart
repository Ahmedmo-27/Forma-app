import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Rings that ripple out from behind [child] a few times when it first shows, then stop,
/// to say "tap me" without ever moving the child (a QR must stay still to scan).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child, required this.color, this.radius = AppRadius.md, this.times = 3});

  final Widget child;
  final Color color;
  final double radius;
  final int times;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.of(context, AppMotion.base) == Duration.zero) {
      _c.stop();
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.repeat(count: widget.times);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = Curves.easeOut.transform(_c.value);
            // Hidden between and after the ripples.
            if (!_c.isAnimating) return const SizedBox.shrink();
            return Transform.scale(
              scale: 1 + t * .22,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  border: Border.all(color: widget.color.withValues(alpha: (1 - t) * .7), width: 3),
                ),
              ),
            );
          },
        ),
      ),
      widget.child,
    ],
  );
}
