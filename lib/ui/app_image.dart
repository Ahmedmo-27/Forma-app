import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// A picture from the network that fills its space: decoded near the size it is shown at
/// (full-size photos in small thumbnails make lists stutter), faded in, [fallback] on failure.
class AppImage extends StatelessWidget {
  const AppImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.excludeFromSemantics = false,
    required this.fallback,
  });

  final String url;

  /// Null means as wide as the screen at most.
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool excludeFromSemantics;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final shown = (width ?? MediaQuery.sizeOf(context).width) * MediaQuery.devicePixelRatioOf(context);
    final fade = AppMotion.of(context, AppMotion.base);
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      // Width only, so the shape is kept; twice the shown size, so a wide photo cropped to a square stays sharp.
      cacheWidth: (shown * 2).round(),
      excludeFromSemantics: excludeFromSemantics,
      frameBuilder: (_, child, frame, wasSynchronouslyLoaded) => wasSynchronouslyLoaded
          ? child
          : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: fade, curve: AppMotion.ease, child: child),
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
