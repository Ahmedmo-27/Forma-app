import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';

/// A progress ring: eaten versus target for one macro, the value in numerals inside.
class MacroRing extends StatelessWidget {
  const MacroRing({
    super.key,
    required this.label,
    required this.value,
    this.target,
    this.tolerancePct = 5,
    this.size = 72,
  });

  final String label;
  final double value;
  final double? target;
  final double tolerancePct;
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final t = target;
    final ratio = t == null || t <= 0 ? 0.0 : value / t;
    final over = ratio > 1 + tolerancePct / 100;
    final onTarget = !over && ratio >= 1 - tolerancePct / 100;
    final color = over ? r.warning : (onTarget ? r.success : r.primaryInk);
    final shown = value.round().toString();
    return Semantics(
      label: '$label $shown${t == null ? '' : ' / ${t.round()}'}',
      excludeSemantics: true,
      child: SizedBox(
        width: size + AppSpace.s16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _RingPainter(progress: ratio.clamp(0, 1).toDouble(), track: r.surfaceSunken, color: color),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(AppSpace.s8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(shown, style: ScoreText.num.copyWith(color: r.ink)),
                            if (t != null) Text('/${t.round()}', style: text.labelSmall?.copyWith(color: r.muted)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(color: r.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.color});

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * .1;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, base);
    if (progress <= 0) return;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * progress, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}

/// One point of a [TrendChart].
class TrendPoint {
  const TrendPoint(this.at, this.value);

  final DateTime at;
  final double value;
}

/// A small line chart over time (weight, body fat). Always drawn left to right (oldest → newest), also in Arabic,
/// like the numerals.
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.points, required this.semanticLabel, this.height = 140});

  /// Any order; sorted by date here.
  final List<TrendPoint> points;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final sorted = [...points]..sort((a, b) => a.at.compareTo(b.at));
    if (sorted.length < 2) return const SizedBox.shrink();
    final values = sorted.map((p) => p.value);
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    String f(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    return Semantics(
      label: '$semanticLabel: ${f(sorted.first.value)} → ${f(sorted.last.value)}',
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(f(hi), style: text.labelSmall?.copyWith(color: r.muted)),
                    Text(f(lo), style: text.labelSmall?.copyWith(color: r.muted)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: SizedBox(
                  height: height,
                  child: CustomPaint(
                    painter: _TrendPainter(points: sorted, lo: lo, hi: hi, line: r.primaryInk, grid: r.border),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.points, required this.lo, required this.hi, required this.line, required this.grid});

  final List<TrendPoint> points;
  final double lo;
  final double hi;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final t0 = points.first.at.millisecondsSinceEpoch.toDouble();
    final t1 = points.last.at.millisecondsSinceEpoch.toDouble();
    final span = (t1 - t0) == 0 ? 1 : t1 - t0;
    final range = (hi - lo) == 0 ? 1 : hi - lo;
    const pad = 6.0;
    Offset at(TrendPoint p) => Offset(
      pad + (size.width - pad * 2) * (p.at.millisecondsSinceEpoch - t0) / span,
      pad + (size.height - pad * 2) * (1 - (p.value - lo) / range),
    );
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      final o = at(p);
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = line;
    for (final p in points) {
      canvas.drawCircle(at(p), 3.5, dot);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.points != points || old.line != line || old.grid != grid;
}
