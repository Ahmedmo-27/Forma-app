import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// A short burst of confetti over the whole app, in the gym's colours. It sits on the
/// root overlay, so it keeps falling after the screen that fired it closes. Nothing
/// when the phone asks to reduce motion; taps pass through.
void showConfetti(BuildContext context) {
  if (AppMotion.of(context, AppMotion.base) == Duration.zero) return;
  final r = FormaRoles.of(context);
  final colors = [r.primary, r.barSel, r.warning, r.success, r.info, r.error];
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Confetti(colors: colors, onDone: () => entry
      ..remove()
      ..dispose()),
  );
  overlay.insert(entry);
}

class _Confetti extends StatefulWidget {
  const _Confetti({required this.colors, required this.onDone});
  final List<Color> colors;
  final VoidCallback onDone;

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();
  final _rnd = math.Random();
  late final _bits = List.generate(70, (i) {
    final angle = -math.pi / 2 + (_rnd.nextDouble() - .5) * 1.6; // mostly upward
    final speed = .9 + _rnd.nextDouble() * .7;
    return (
      vx: math.cos(angle) * speed * .6,
      vy: math.sin(angle) * speed * 1.4,
      spin: (_rnd.nextDouble() - .5) * 14,
      color: widget.colors[i % widget.colors.length],
      w: 6 + _rnd.nextDouble() * 6,
    );
  });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(size: Size.infinite, painter: _Painter(_c, _bits)),
  );
}

typedef _Bit = ({double vx, double vy, double spin, Color color, double w});

class _Painter extends CustomPainter {
  _Painter(this.t, this.bits) : super(repaint: t);
  final Animation<double> t;
  final List<_Bit> bits;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final fade = v < .7 ? 1.0 : 1 - (v - .7) / .3;
    final origin = Offset(size.width / 2, size.height * .55);
    final paint = Paint();
    for (final b in bits) {
      // Burst out, then gravity pulls everything down.
      final x = origin.dx + b.vx * size.width * .6 * v;
      final y = origin.dy + b.vy * size.height * .6 * v + size.height * 1.1 * v * v;
      paint.color = b.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(b.spin * v);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: b.w, height: b.w * .5), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Painter old) => false;
}
