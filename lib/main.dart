import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'help/tour_controller.dart';
import 'help/tour_overlay.dart';
import 'l10n/l10n.dart';

import 'screens/change_password_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/session_controller.dart';
import 'state/session_scope.dart';
import 'theme/tenant_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = SessionController();
  runApp(FormaMemberApp(session: session));
  // Push starts alongside; it never holds up sign-in (register() waits for it).
  unawaited(session.push.init());
  await session.restore();
}

class FormaMemberApp extends StatelessWidget {
  const FormaMemberApp({super.key, required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      controller: session,
      child: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final palette = session.palette;
          // The sign-in screen is always Forma navy + cream (light). Signed in, the
          // gym's theme follows the member's choice in Account (default: the phone).
          final signedIn = session.status == SessionStatus.signedIn;
          final themeMode = signedIn ? session.themeMode : ThemeMode.light;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            // The navy splash has light icons; sign-in is cream. Signed in, each AppBar sets them.
            value: session.status == SessionStatus.restoring ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: MaterialApp(
              title: session.gym?.name.isNotEmpty == true ? session.gym!.name : 'Forma',
              debugShowCheckedModeBanner: false,
              // Guided tours (lib/help): the controller owns the key and observer so rebuilds keep them.
              navigatorKey: TourController.instance.navigatorKey,
              navigatorObservers: [TourController.instance.observer],
              builder: (context, child) => TourOverlay(child: child ?? const SizedBox.shrink()),
              // English and Arabic (right to left). Follows the phone unless the
              // member picked a language in Account.
              locale: session.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // Rebuilt whenever the palette changes; MaterialApp animates the switch
              // from Forma navy/cream to the gym's colors after sign-in. Both themes are
              // derived from the gym's seed + background (design-system/UI_PLAN.md).
              theme: TenantTheme.build(palette),
              darkTheme: TenantTheme.build(palette, brightness: Brightness.dark),
              themeMode: themeMode,
              // The Forma → gym colour change fades, unless the phone asks to reduce motion.
              themeAnimationDuration: View.of(context).platformDispatcher.accessibilityFeatures.disableAnimations
                  ? Duration.zero
                  : kThemeAnimationDuration,
              home: switch (session.status) {
                SessionStatus.restoring => const _Splash(),
                SessionStatus.signedOut => const LoginScreen(),
                SessionStatus.signedIn =>
                  session.mustChangePassword ? const ChangePasswordScreen(forced: true) : const HomeShell(),
              },
            ),
          );
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }
}
