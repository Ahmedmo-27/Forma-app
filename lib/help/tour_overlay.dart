import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'tour_catalog.dart';
import 'tour_controller.dart';

/// Wraps the whole app (MaterialApp.builder): while a tour runs, dims the
/// screen around the target and shows the step card.
///
/// It sits above the Navigator's Overlay, so nothing in here may need one
/// (no Tooltip, no IconButton tooltip, no TextField).
class TourOverlay extends StatefulWidget {
  const TourOverlay({super.key, required this.child});
  final Widget child;

  @override
  State<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<TourOverlay> {
  final _c = TourController.instance;
  Timer? _track;
  Rect? _hole;

  @override
  void initState() {
    super.initState();
    _c.addListener(_changed);
  }

  @override
  void dispose() {
    _track?.cancel();
    _c.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    // Follow the target while it moves (scrolling, layout settling).
    if (_c.active) {
      _track ??= Timer.periodic(const Duration(milliseconds: 60), (_) {
        final h = _c.hole(scroll: false);
        if (h == null) _c.refind();
        if (h != _hole && mounted) setState(() => _hole = h);
      });
    } else {
      _track?.cancel();
      _track = null;
    }
    if (mounted) setState(() => _hole = _c.hole(scroll: false));
  }

  @override
  Widget build(BuildContext context) {
    final step = _c.current;
    return Stack(
      children: [
        // Screen readers can't reach the app under the scrim either (no taps on Sign out mid-tour).
        ExcludeSemantics(excluding: step != null, child: widget.child),
        if (step != null)
          Positioned.fill(
            child: _c.waiting || (_hole == null && !_c.noTarget)
                // Between steps: swallow taps, show a quiet spinner.
                ? const _Waiting()
                : _Spotlight(
                    step: step,
                    hole: _hole,
                    index: _c.index,
                    total: _c.steps.length,
                    isLast: _c.isLast,
                    onHoleTap: _c.onHoleTap,
                    onNext: _c.next,
                    onSkip: _c.stop,
                  ),
          ),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Align(
        alignment: const Alignment(0, -0.6),
        child: SizedBox.square(
          dimension: AppSpace.s24,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: r.primary),
        ),
      ),
    );
  }
}

class _Spotlight extends StatelessWidget {
  const _Spotlight({
    required this.step,
    required this.hole,
    required this.index,
    required this.total,
    required this.isLast,
    required this.onHoleTap,
    required this.onNext,
    required this.onSkip,
  });

  final TourStep step;
  final Rect? hole;
  final int index;
  final int total;
  final bool isLast;
  final VoidCallback onHoleTap;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final media = MediaQuery.of(context);
    final padded = hole?.inflate(AppSpace.s8);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final scrim = Colors.black.withValues(alpha: 0.7);

    Widget painter(Rect? h) => CustomPaint(
      painter: _HolePainter(hole: h, scrim: scrim, ring: r.primary),
      size: Size.infinite,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            // Every tap lands here, never on the app: a tour has no side effects
            // beyond the navigation actions screens bind.
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              if (padded != null && padded.contains(d.globalPosition)) onHoleTap();
            },
            child: reduce || padded == null
                ? painter(padded)
                : TweenAnimationBuilder<Rect?>(
                    tween: RectTween(end: padded),
                    duration: AppMotion.base,
                    curve: AppMotion.ease,
                    builder: (_, h, _) => painter(h),
                  ),
          ),
        ),
        _Card(
          step: step,
          hole: padded,
          index: index,
          total: total,
          isLast: isLast,
          media: media,
          onNext: onNext,
          onSkip: onSkip,
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.step,
    required this.hole,
    required this.index,
    required this.total,
    required this.isLast,
    required this.media,
    required this.onNext,
    required this.onSkip,
  });

  final TourStep step;
  final Rect? hole;
  final int index;
  final int total;
  final bool isLast;
  final MediaQueryData media;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final h = media.size.height;

    // Placed after measuring, so a long text never pushes the buttons off screen.
    return CustomSingleChildLayout(
      delegate: _CardPlacement(hole: hole, padding: media.padding),
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: r.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: r.border),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s16, AppSpace.s8, AppSpace.s8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (total > 1)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s4),
                    child: Text(
                      l10n.tourStepOf(index + 1, total),
                      style: text.labelMedium?.copyWith(color: r.primaryInk),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpace.s8),
                  child: Text(step.title(l10n), style: text.titleMedium),
                ),
                const SizedBox(height: AppSpace.s8),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: h * 0.3),
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.only(end: AppSpace.s8),
                    child: Text(
                      step.text(l10n, SessionScope.of(context).appConfig),
                      style: text.bodyMedium?.copyWith(color: r.muted),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
                // Row follows Directionality: in Arabic, Skip is on the right and Next on the left.
                Row(
                  children: [
                    TextButton(onPressed: onSkip, child: Text(isLast ? l10n.tourClose : l10n.tourSkip)),
                    const Spacer(),
                    FilledButton(onPressed: onNext, child: Text(isLast ? l10n.tourDone : l10n.tourNext)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter({required this.hole, required this.scrim, required this.ring});
  final Rect? hole;
  final Color scrim;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final rrect = hole == null ? null : RRect.fromRectAndRadius(hole!, const Radius.circular(AppRadius.lg));
    if (rrect != null) {
      path
        ..fillType = PathFillType.evenOdd
        ..addRRect(rrect);
    }
    canvas.drawPath(path, Paint()..color = scrim);
    if (rrect != null) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole || old.scrim != scrim || old.ring != ring;
}

/// Below the hole when the card fits there, else above, else on the roomier
/// side; always inside the safe area.
class _CardPlacement extends SingleChildLayoutDelegate {
  _CardPlacement({required this.hole, required this.padding});
  final Rect? hole;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final maxH = c.maxHeight - padding.vertical - 2 * AppSpace.s12;
    return BoxConstraints(
      minWidth: c.maxWidth - 2 * AppSpace.gutter,
      maxWidth: c.maxWidth - 2 * AppSpace.gutter,
      maxHeight: maxH < 0 ? 0 : maxH,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final minTop = padding.top + AppSpace.s12;
    final maxTop = size.height - padding.bottom - AppSpace.s12 - child.height;
    double top;
    if (hole == null) {
      top = size.height * 0.32;
    } else {
      final below = maxTop - (hole!.bottom + AppSpace.s12);
      final above = (hole!.top - AppSpace.s12 - child.height) - minTop;
      top = below >= 0 || below >= above ? hole!.bottom + AppSpace.s12 : hole!.top - AppSpace.s12 - child.height;
    }
    return Offset(AppSpace.gutter, top.clamp(minTop, maxTop < minTop ? minTop : maxTop));
  }

  @override
  bool shouldRelayout(_CardPlacement old) => old.hole != hole || old.padding != padding;
}
