import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'busy_swap.dart';
import 'tone.dart';

/// Inline status banner: tonal by default, [filled] for blocking errors.
/// Optional single action (e.g. "Try again") at the end.
class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.tone,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.filled = false,
  });

  final Tone tone;
  final String message;
  final IconData? icon;
  final String? actionLabel;

  /// Return the reload's Future and the button shows a spinner until it ends.
  final FutureOr<void> Function()? onAction;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final (bg, fg) = filled ? tone.filled(r) : tone.container(r);
    final text = Theme.of(context).textTheme.bodyMedium!.copyWith(color: fg, fontWeight: FontWeight.w600, height: 1.5);
    return Semantics(
      liveRegion: tone == Tone.error,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s2),
              child: Icon(icon ?? tone.icon, color: fg, size: 20),
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(child: Text(message, style: text)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(width: AppSpace.s8),
              BusyAction(
                action: onAction!,
                builder: (context, busy, run) => TextButton(
                  onPressed: run,
                  style: TextButton.styleFrom(
                    foregroundColor: fg,
                    minimumSize: const Size(48, 32),
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: BusySwap(
                    busy: busy,
                    color: fg,
                    child: Text(actionLabel!, style: text.copyWith(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
