import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// The gym-colour hero: brand gradient, faint diagonal stripes from the end side, soft lift.
/// Text inside uses `onPrimary`, which reads on the whole gradient.
class BrandBlock extends StatelessWidget {
  const BrandBlock({super.key, required this.child, this.padding = const EdgeInsetsDirectional.all(AppSpace.s20), this.radius = AppRadius.lg});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final radius = BorderRadius.circular(this.radius);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: r.brandGradient, borderRadius: radius, boxShadow: r.cardShadow),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: _Stripes(r.brandStripe, Directionality.of(context)),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  _Stripes(this.color, this.dir);

  final Color color;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    const w = 14.0, gap = 14.0, count = 5;
    // Bands sweep in from the end (top) edge, like a jersey trim.
    final start = dir == TextDirection.ltr ? size.width * .55 : size.width * .45;
    final sign = dir == TextDirection.ltr ? 1.0 : -1.0;
    for (var i = 0; i < count; i++) {
      final x = start + sign * i * (w + gap);
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + sign * w, 0)
        ..lineTo(x + sign * (w - size.height * .6), size.height)
        ..lineTo(x - sign * size.height * .6, size.height)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.color != color || old.dir != dir;
}
