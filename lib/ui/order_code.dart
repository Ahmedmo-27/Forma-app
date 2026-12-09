import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';

/// An order number to show at reception or to quote: big numerals in a
/// dashed box, always left to right, with a copy button.
class OrderCode extends StatelessWidget {
  const OrderCode({super.key, required this.orderNo, this.onCopied});

  final String orderNo;

  /// Called after the code is on the clipboard (e.g. to show "Copied").
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return CustomPaint(
      foregroundPainter: _DashedBorder(color: r.borderStrong, radius: AppRadius.md),
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: AppSpace.s16, end: AppSpace.s4, top: AppSpace.s4, bottom: AppSpace.s4),
        decoration: BoxDecoration(color: r.surfaceSunken, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Row(
          children: [
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  orderNo,
                  textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.end : TextAlign.start,
                  style: ScoreText.score.copyWith(fontSize: 28, height: 1, letterSpacing: 2.2, color: r.ink),
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.copyLabel,
              icon: const Icon(Icons.content_copy, size: 20),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: orderNo));
                onCopied?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5, dash = 5.0, gap = 4.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}
