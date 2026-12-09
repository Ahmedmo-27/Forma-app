import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';

/// Horizontal order progress (placed → pay → gym checks → active).
/// Steps before [current] are done, [current] is active, later ones pending.
/// [errorAt] marks a step as failed (e.g. payment rejected).
/// Pass `current: steps.length` when everything is done.
class OrderStepper extends StatelessWidget {
  const OrderStepper({super.key, required this.steps, required this.current, this.errorAt});

  final List<String> steps;
  final int current;
  final int? errorAt;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final label = Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 12);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Semantics(
              label: steps[i],
              value: _state(i).name,
              excludeSemantics: true,
              child: Column(
                children: [
                  SizedBox(
                    height: 28,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Connector halves: into this step from the previous, out to the next.
                        Row(
                          children: [
                            Expanded(child: _line(i > 0 ? (i <= current ? r.primaryInk : r.border) : null)),
                            const SizedBox(width: 28),
                            Expanded(child: _line(i < steps.length - 1 ? (i < current ? r.primaryInk : r.border) : null)),
                          ],
                        ),
                        _dot(r, i),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s2),
                    child: Text(
                      steps[i],
                      textAlign: TextAlign.center,
                      style: label.copyWith(
                        color: _state(i) == _Step.active ? r.ink : (_state(i) == _Step.error ? r.error : r.muted),
                        fontWeight: _state(i) == _Step.active ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  _Step _state(int i) {
    if (errorAt == i) return _Step.error;
    if (i < current) return _Step.done;
    if (i == current) return _Step.active;
    return _Step.pending;
  }

  Widget _line(Color? c) => Container(height: 2, color: c ?? Colors.transparent);

  Widget _dot(FormaRoles r, int i) {
    final state = _state(i);
    final (Color bg, Color fg, Border? border) = switch (state) {
      _Step.done => (r.primaryInk, r.surface, null),
      _Step.active => (r.surface, r.primaryInk, Border.all(color: r.primaryInk, width: 2)),
      _Step.error => (r.error, r.onError, null),
      _Step.pending => (r.surfaceSunken, r.muted, null),
    };
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, border: border, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: switch (state) {
        _Step.done => Icon(Icons.check, size: 16, color: fg),
        _Step.error => Icon(Icons.close, size: 16, color: fg),
        _ => Text('${i + 1}', style: ScoreText.num.copyWith(fontSize: 15, fontWeight: FontWeight.w800, color: fg)),
      },
    );
  }
}

enum _Step { done, active, pending, error }
