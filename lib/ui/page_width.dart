import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Page content at most [max] wide, centred: tablets get a readable column, phones are untouched
/// (the child keeps tight constraints, exactly as without this wrapper).
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.max = 640});

  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => c.maxWidth <= max || !c.hasBoundedHeight
        ? child
        : Center(
            child: SizedBox(width: math.min(max, c.maxWidth), height: c.maxHeight, child: child),
          ),
  );
}
