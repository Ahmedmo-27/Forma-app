import 'package:flutter/material.dart';

import '../theme/forma_roles.dart';

/// Status hue shared by chips, alerts and steppers. Each maps to a
/// container / on-container pair in [FormaRoles], so it reads in light and dark.
enum Tone {
  success,
  warning,
  error,
  info,
  neutral;

  /// (background, foreground) of the tonal variant.
  (Color, Color) container(FormaRoles r) => switch (this) {
        Tone.success => (r.successContainer, r.onSuccessContainer),
        Tone.warning => (r.warningContainer, r.onWarningContainer),
        Tone.error => (r.errorContainer, r.onErrorContainer),
        Tone.info => (r.infoContainer, r.onInfoContainer),
        Tone.neutral => (r.surfaceSunken, r.muted),
      };

  /// (background, foreground) of the filled variant.
  (Color, Color) filled(FormaRoles r) => switch (this) {
        Tone.success => (r.success, r.onSuccess),
        Tone.warning => (r.warning, r.onWarning),
        Tone.error => (r.error, r.onError),
        Tone.info => (r.info, r.onInfo),
        Tone.neutral => (r.ink, r.onInk),
      };

  IconData get icon => switch (this) {
        Tone.success => Icons.check_circle_outline,
        Tone.warning => Icons.warning_amber,
        Tone.error => Icons.error_outline,
        Tone.info => Icons.info_outline,
        Tone.neutral => Icons.info_outline,
      };
}
