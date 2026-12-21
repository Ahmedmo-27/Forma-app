import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'press_scale.dart';

/// The default card: surface fill, hairline border, 12 corners, soft gym-tinted lift.
/// Tappable when [onTap] is set; then it shrinks slightly while held.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsetsDirectional.all(AppSpace.s16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => onTap == null
      ? _card(context, null)
      : PressScale(pressedScale: .98, builder: (context, states) => _card(context, states));

  Widget _card(BuildContext context, WidgetStatesController? states) {
    final r = FormaRoles.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: r.cardShadow),
      child: Material(
        color: r.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: r.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          statesController: states,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
