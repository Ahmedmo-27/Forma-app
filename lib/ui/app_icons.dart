import 'package:flutter/widgets.dart';

/// Material icons that point a direction but don't flip in Arabic on their own.
/// Same glyphs as Icons.login / Icons.logout, mirrored in right-to-left layouts.
abstract final class AppIcons {
  /// Arrow out of the door: sign out.
  static const signOut = IconData(0xe3b3, fontFamily: 'MaterialIcons', matchTextDirection: true);

  /// Arrow into the door: a gym check-in.
  static const checkIn = IconData(0xe3b2, fontFamily: 'MaterialIcons', matchTextDirection: true);
}
