import 'package:flutter/widgets.dart';

import 'session_controller.dart';

/// Makes the [SessionController] reachable from any screen without a package.
class SessionScope extends InheritedNotifier<SessionController> {
  const SessionScope({super.key, required SessionController controller, required super.child})
      : super(notifier: controller);

  /// Rebuilds the caller when the session changes.
  static SessionController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  /// Reads the session without subscribing (for callbacks).
  static SessionController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
