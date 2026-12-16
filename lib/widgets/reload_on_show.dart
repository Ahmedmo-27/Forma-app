import 'package:flutter/widgets.dart';

/// Loads the screen when it is created, when its tab is picked again and
/// when the app comes back to the front. Tabs stay alive in the home shell, so
/// without this they keep showing what was true before, such as a booking the
/// gym has since checked in.
mixin ReloadOnShow<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _lifecycle;
  bool? _shown;

  Future<void> reload();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () {
      if (_shown == true) reload();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = Visibility.of(context);
    if (_shown == null || (shown && _shown == false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) reload();
      });
    }
    _shown = shown;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
