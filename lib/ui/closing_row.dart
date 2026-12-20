import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// A row that closes smoothly before it is taken out of its list. Call the `close` handed to
/// [builder], then remove the row. Key it by what it shows, so the next row does not start closed.
class ClosingRow extends StatefulWidget {
  const ClosingRow({super.key, required this.builder});

  final Widget Function(BuildContext context, Future<void> Function() close) builder;

  @override
  State<ClosingRow> createState() => _ClosingRowState();
}

class _ClosingRowState extends State<ClosingRow> with SingleTickerProviderStateMixin {
  late final _open = AnimationController(vsync: this, duration: AppMotion.base, value: 1);
  late final _size = _open.drive(CurveTween(curve: Curves.easeInOut));
  bool _closing = false;

  Future<void> _close() async {
    if (!mounted) return;
    setState(() => _closing = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = 0;
    } else {
      try {
        await _open.reverse().orCancel;
      } on TickerCanceled {
        // Scrolled away while closing: it is still to be removed.
      }
    }
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: _closing,
    child: SizeTransition(
      sizeFactor: _size,
      child: FadeTransition(opacity: _open, child: widget.builder(context, _close)),
    ),
  );
}
