import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'fade_in.dart';

/// Swaps a button's label or icon (or the whole button) for a spinner while [busy], in the same
/// space, so nothing around it moves. Screen readers keep hearing the label.
class BusySwap extends StatelessWidget {
  const BusySwap({super.key, required this.busy, this.size = 18, this.color, required this.child});

  final bool busy;
  final double size;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: AlignmentDirectional.center,
    children: [
      ExcludeFocus(
        excluding: busy,
        child: IgnorePointer(
          ignoring: busy,
          child: AnimatedOpacity(
            opacity: busy ? 0 : 1,
            alwaysIncludeSemantics: true,
            duration: AppMotion.of(context, AppMotion.fast),
            child: child,
          ),
        ),
      ),
      if (busy)
        Positioned.fill(
          child: Center(
            child: FadeIn(
              from: Offset.zero,
              child: SizedBox.square(
                dimension: size,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Runs a button's [action] and reports `busy` until its Future ends; taps meanwhile are ignored.
class BusyAction extends StatefulWidget {
  const BusyAction({super.key, required this.action, required this.builder});

  final FutureOr<void> Function() action;
  final Widget Function(BuildContext context, bool busy, VoidCallback run) builder;

  @override
  State<BusyAction> createState() => _BusyActionState();
}

class _BusyActionState extends State<BusyAction> {
  /// With no connection a retry fails at once; the spinner stays long enough to see that it tried.
  static const _minShown = Duration(milliseconds: 600);

  bool _busy = false;
  bool _ended = false;
  Timer? _shown;

  Future<void> _run() async {
    if (_busy) return;
    final Object? result = widget.action() as dynamic;
    if (result is! Future) return;
    setState(() => _busy = true);
    _ended = false;
    _shown = Timer(_minShown, _settle);
    try {
      await result;
    } finally {
      _ended = true;
      _settle();
    }
  }

  void _settle() {
    if (mounted && _ended && !_shown!.isActive) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _shown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _busy, _run);
}
