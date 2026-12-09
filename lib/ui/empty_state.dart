import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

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
  final VoidCallback? onAction;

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
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: r.surfaceSunken, borderRadius: BorderRadius.circular(AppRadius.lg)),
                child: Icon(icon, size: 28, color: r.muted),
              ),
              const SizedBox(height: AppSpace.s12),
              if (title != null) ...[
                Text(title!, textAlign: TextAlign.center, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpace.s4),
              ],
              Text(message, textAlign: TextAlign.center, style: text.bodyMedium!.copyWith(color: r.muted, height: 1.6)),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpace.s16),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
