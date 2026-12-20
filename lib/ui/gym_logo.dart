import 'package:flutter/material.dart';

import '../theme/forma_roles.dart';
import 'app_image.dart';

/// The gym's logo from /uploads, or its initials in a squared tile.
/// [onBar] uses the navigation-bar colours, for logos on the dark ink band.
class GymLogo extends StatelessWidget {
  const GymLogo({super.key, required this.name, this.url, this.size = 36, this.onBar = false});

  final String name;
  final String? url;
  final double size;
  final bool onBar;

  String get _initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'F';
    return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    // Avatar radii: 28 → 6, 40 → 8, 64 → 12.
    final radius = BorderRadius.circular(size * .2);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: onBar ? r.barSel : r.primaryContainer, borderRadius: radius),
      child: Text(
        _initials,
        style: TextStyle(
          color: onBar ? r.onBarSel : r.onPrimaryContainer,
          fontWeight: FontWeight.w800,
          fontSize: size * .38,
          height: 1,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: url == null
          ? fallback
          : ClipRRect(
              borderRadius: radius,
              child: AppImage(url!, width: size, height: size, fit: BoxFit.contain, fallback: fallback),
            ),
    );
  }
}
