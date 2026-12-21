import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_tokens.dart';

/// Shrinks a card or a button while it is held and springs back with a small bounce.
/// Hand [builder]'s controller to the InkWell or button inside: it knows when a touch
/// became a scroll or went to a button on the card.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.builder, this.pressedScale = .95});

  final Widget Function(BuildContext context, WidgetStatesController states) builder;

  /// How small it gets while held; big cards use a gentler .98.
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  late final _states = WidgetStatesController()..addListener(_changed);
  bool _pressed = false;

  void _changed() {
    if (_states.value.contains(WidgetState.pressed) == _pressed) return;
    // A button that turns off while held reports it during the build.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _update());
    } else {
      _update();
    }
  }

  void _update() {
    if (mounted) setState(() => _pressed = _states.value.contains(WidgetState.pressed));
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed ? widget.pressedScale : 1,
    // Quick in, springy out.
    duration: AppMotion.of(context, _pressed ? AppMotion.fast : AppMotion.slow),
    curve: _pressed ? AppMotion.ease : AppMotion.spring,
    child: widget.builder(context, _states),
  );
}
