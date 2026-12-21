import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import 'coaching_screen.dart' show fmtNum;

/// A progress ring: eaten versus target for one macro, the value in numerals inside.
class MacroRing extends StatelessWidget {
  const MacroRing({super.key, required this.label, required this.value, this.target, this.tolerancePct = 5, this.size = 72});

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
                painter: RingPainter(progress: ratio.clamp(0, 1).toDouble(), track: r.surfaceSunken, color: color),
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

/// A ring filled clockwise from the top to [progress] (0 to 1).
class RingPainter extends CustomPainter {
  RingPainter({required this.progress, required this.track, required this.color});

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
  bool shouldRepaint(RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}

/// One point of a [TrendChart].
class TrendPoint {
  const TrendPoint(this.at, this.value);

  final DateTime at;
  final double value;
}

/// A small line chart over time (weight). Always drawn left to right (oldest → newest), also in Arabic,
/// like the numerals. The value and day of one point show above it: the latest, or the one nearest to a tap.
class TrendChart extends StatefulWidget {
  const TrendChart({super.key, required this.points, required this.semanticLabel, required this.unit, this.height = 140});

  /// Any order; sorted by date here.
  final List<TrendPoint> points;
  final String semanticLabel;
  final String unit;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  /// The tapped point's time; null, or a point that is gone, means the latest.
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final height = widget.height;
    final sorted = [...widget.points]..sort((a, b) => a.at.compareTo(b.at));
    if (sorted.length < 2) return const SizedBox.shrink();
    final values = sorted.map((p) => p.value);
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final shown = sorted.lastWhere((p) => p.at == _picked, orElse: () => sorted.last);
    return Semantics(
      // Screen readers get the change here; every value is in the list under the chart.
      label: '${widget.semanticLabel}: ${fmtNum(sorted.first.value)} → ${fmtNum(sorted.last.value)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.s8,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text('${fmtNum(shown.value)} ${widget.unit}', style: ScoreText.stat.copyWith(color: r.ink)),
              Text(AppDates.date(context, shown.at), style: text.bodyMedium?.copyWith(color: r.muted)),
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(fmtNum(hi), style: text.labelSmall?.copyWith(color: r.muted)),
                      Text(fmtNum(lo), style: text.labelSmall?.copyWith(color: r.muted)),
                    ],
                  ),
                  const SizedBox(width: AppSpace.s8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) {
                          double gap(TrendPoint p) => (_TrendPainter.xOf(p, sorted, box.maxWidth) - d.localPosition.dx).abs();
                          AppHaptics.tick();
                          setState(() => _picked = sorted.reduce((a, b) => gap(b) < gap(a) ? b : a).at);
                        },
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _TrendPainter(
                            points: sorted,
                            shown: shown,
                            lo: lo,
                            hi: hi,
                            line: r.primaryInk,
                            grid: r.border,
                            surface: r.surface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.shown,
    required this.lo,
    required this.hi,
    required this.line,
    required this.grid,
    required this.surface,
  });

  final List<TrendPoint> points;

  /// The point drawn large.
  final TrendPoint shown;
  final double lo;
  final double hi;
  final Color line;
  final Color grid;
  final Color surface;

  /// Room for the large point at the edges.
  static const _pad = 8.0;

  /// Where [p] sits across a chart [width] wide; [points] are oldest first.
  static double xOf(TrendPoint p, List<TrendPoint> points, double width) {
    final t0 = points.first.at.millisecondsSinceEpoch;
    final span = points.last.at.millisecondsSinceEpoch - t0;
    return _pad + (width - _pad * 2) * (p.at.millisecondsSinceEpoch - t0) / (span == 0 ? 1 : span);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final range = (hi - lo) == 0 ? 1 : hi - lo;
    Offset at(TrendPoint p) =>
        Offset(xOf(p, points, size.width), _pad + (size.height - _pad * 2) * (1 - (p.value - lo) / range));
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      final o = at(p);
      path.lineTo(o.dx, o.dy);
    }
    final area = Path.from(path)
      ..lineTo(at(points.last).dx, size.height)
      ..lineTo(at(points.first).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: .3), line.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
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
    final big = at(shown);
    canvas
      ..drawCircle(big, 8, dot)
      ..drawCircle(big, 4, Paint()..color = surface);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.points != points || old.shown != shown || old.line != line || old.grid != grid || old.surface != surface;
}
