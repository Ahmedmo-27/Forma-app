import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

enum SkeletonShape { line, block, circle }

/// Content-shaped placeholder while loading, with a soft sheen.
/// The sheen stops when the phone asks for reduced motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.shape = SkeletonShape.line, this.width, this.height});

  const Skeleton.line({super.key, this.width}) : shape = SkeletonShape.line, height = null;
  const Skeleton.block({super.key, this.width, this.height}) : shape = SkeletonShape.block;
  const Skeleton.circle({super.key, double size = 40}) : shape = SkeletonShape.circle, width = size, height = size;

  final SkeletonShape shape;
  final double? width;
  final double? height;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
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
    final (double? h, BorderRadius radius) = switch (widget.shape) {
      SkeletonShape.line => (widget.height ?? 12, BorderRadius.circular(AppRadius.sm)),
      SkeletonShape.block => (widget.height ?? 96, BorderRadius.circular(AppRadius.lg)),
      SkeletonShape.circle => (widget.height, BorderRadius.circular(AppRadius.full)),
    };
    final sheen = r.surface.withValues(alpha: .6);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 3 - 1; // sweeps from -1 to 2
          return Container(
            width: widget.width,
            height: h,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: r.surfaceSunken,
              gradient: _c.isAnimating
                  ? LinearGradient(
                      begin: Alignment(t - 1, 0),
                      end: Alignment(t, 0),
                      colors: [r.surfaceSunken, sheen, r.surfaceSunken],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// A stack of card-shaped skeletons for list screens. The list around it gives the side padding,
/// so the cards sit where the real ones will.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key}) : count = 3, height = 72, gap = AppSpace.gapSection, titled = true;

  /// Cards only, without a heading over each.
  const SkeletonList.cards({super.key, this.count = 3, required this.height, this.gap = AppSpace.s12}) : titled = false;

  final int count;
  final double height;
  final double gap;
  final bool titled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) SizedBox(height: gap),
        if (titled) ...[const Skeleton.line(width: 140), const SizedBox(height: AppSpace.s8)],
        Skeleton.block(height: height),
      ],
    ],
  );
}
