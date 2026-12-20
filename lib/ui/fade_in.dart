import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

/// Fades its child in once, moving a little into place, when it is first built. Give it a new key to play
/// again: the old copy leaves at once, so content holding tour keys (GlobalKeys) is safe here,
/// which it is not in an AnimatedSwitcher.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, this.from = const Offset(0, AppSpace.s8), this.play = true, this.onEnd, required this.child});

  /// How far from its place the child starts: just below by default, [Offset.zero] for whole screens.
  final Offset from;

  /// False shows the child at once. For rows a lazy list builds again when scrolled back to.
  final bool play;
  final VoidCallback? onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: play ? 0 : 1, end: 1),
    duration: AppMotion.of(context, AppMotion.base),
    curve: AppMotion.ease,
    onEnd: onEnd,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: from * (1 - t), child: child),
    ),
    child: child,
  );
}

/// Fades its child in each time [value] changes. Unlike a [FadeIn] with a new key, the child keeps
/// its state, so it can hold the shell's tabs.
class FadeOnChange extends StatefulWidget {
  const FadeOnChange({super.key, required this.value, required this.child});

  final Object value;
  final Widget child;

  @override
  State<FadeOnChange> createState() => _FadeOnChangeState();
}

class _FadeOnChangeState extends State<FadeOnChange> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppMotion.fast, value: 1);
  late final _opacity = _controller.drive(CurveTween(curve: AppMotion.ease));

  @override
  void didUpdateWidget(FadeOnChange old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !MediaQuery.disableAnimationsOf(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _opacity, child: widget.child);
}

/// Opens smoothly when content arrives after the rest of the page, instead of pushing it down at
/// once. An empty [children] takes no space.
class LateContent extends StatelessWidget {
  const LateContent({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final content = children.isEmpty
        ? const SizedBox(width: double.infinity)
        : FadeIn(
            from: Offset.zero,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return AnimatedSize(
      duration: AppMotion.base,
      curve: AppMotion.ease,
      alignment: AlignmentDirectional.topStart,
      child: content,
    );
  }
}
