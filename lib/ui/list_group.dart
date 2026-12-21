import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';

/// Overline heading above a group, with an optional quiet action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpace.s4, end: AppSpace.s4, top: AppSpace.s16, bottom: AppSpace.s8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            margin: const EdgeInsetsDirectional.only(end: AppSpace.s8),
            decoration: BoxDecoration(color: r.primaryInk, borderRadius: BorderRadius.circular(AppRadius.xs)),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall!.copyWith(color: r.muted, letterSpacing: 1.3),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: r.primaryInk),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Hairline container of rows separated by hairlines, with an optional header.
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, required this.children, this.header});

  final String? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) SectionHeader(header!),
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.surface,
            border: Border.all(color: r.border),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: r.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg - 1),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, color: r.border),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One row of a [ListGroup]: leading icon tile, title, optional subtitle,
/// trailing widget; a chevron (mirrored in RTL) when tappable and no trailing.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.titleLtr = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  /// Keeps an address or number ("+20 100…", "gym@instapay") left to right, still start-aligned.
  final bool titleLtr;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s8),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor == null ? r.primaryContainer : r.surfaceSunken,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 22, color: iconColor ?? r.onPrimaryContainer),
                ),
                const SizedBox(width: AppSpace.s12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textDirection: titleLtr ? TextDirection.ltr : null,
                      textAlign: titleLtr && Directionality.of(context) == TextDirection.rtl ? TextAlign.right : null,
                      style: text.bodyLarge!.copyWith(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600, color: titleColor),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodyMedium!.copyWith(fontSize: 13, height: 1.45, color: r.muted)),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpace.s8),
                // Capped so a long value can't squeeze the title out; shrinks only when too wide.
                // MediaQuery, not LayoutBuilder, so rows still work inside intrinsic-sized parents.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: DefaultTextStyle.merge(style: TextStyle(color: r.muted), child: trailing!),
                  ),
                ),
              ] else if (onTap != null) ...[
                const SizedBox(width: AppSpace.s8),
                Icon(Icons.chevron_right, color: r.muted, textDirection: Directionality.of(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
