import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'busy_swap.dart';

/// Nothing to show (or it failed to load): icon tile, optional title, one line,
/// optional single action. Sits inside a scrollable so pull-to-refresh works.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;

  /// Return the reload's Future and the button shows a spinner until it ends.
  final FutureOr<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s24, vertical: AppSpace.s32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: _Illustration(icon: icon)),
              const SizedBox(height: AppSpace.s16),
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: text.titleMedium!.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpace.s4),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium!.copyWith(color: r.muted, height: 1.6),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpace.s16),
                BusyAction(
                  action: onAction!,
                  builder: (context, busy, run) =>
                      OutlinedButton(onPressed: run, child: BusySwap(busy: busy, child: Text(actionLabel!))),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small drawn scene in the gym's colours: a soft blob, floating dots and a tilted
/// brand tile holding the [icon]. Drawn, not an image, so it follows any gym palette.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    Widget dot(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return SizedBox(
      width: 150,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(color: r.primaryContainer, shape: BoxShape.circle),
          ),
          PositionedDirectional(top: 6, start: 4, child: dot(14, r.barSel.withValues(alpha: .55))),
          PositionedDirectional(bottom: 12, end: 6, child: dot(10, r.warning.withValues(alpha: .6))),
          PositionedDirectional(top: 18, end: 14, child: dot(6, r.primaryInk.withValues(alpha: .5))),
          PositionedDirectional(bottom: 4, start: 26, child: dot(6, r.info.withValues(alpha: .5))),
          Transform.rotate(
            angle: -.12,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: r.brandGradient,
                borderRadius: BorderRadius.circular(AppRadius.lg + 4),
                boxShadow: r.cardShadow,
              ),
              child: Icon(icon, size: 32, color: r.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
