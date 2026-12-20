import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'config/env.dart';

import 'help/tour_controller.dart';
import 'help/tour_overlay.dart';
import 'l10n/l10n.dart';

import 'screens/change_password_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/session_controller.dart';
import 'state/session_scope.dart';
import 'theme/app_tokens.dart';
import 'theme/forma_palette.dart';
import 'theme/tenant_theme.dart';
import 'ui/fade_in.dart';

Future<void> main() async {
  // Reports uncaught Flutter, Dart and native crashes; with no DSN (dev builds) Sentry stays off.
  await SentryFlutter.init((options) {
    options.dsn = Env.sentryDsn;
    options.environment = Env.appEnv;
    options.tracesSampleRate = 0.2;
    // Members' names, phones and IPs stay out of reports.
    options.sendDefaultPii = false;
  }, appRunner: _run);
}

Future<void> _run() async {
  final session = SessionController();
  // Keep the phone's launch screen until the logo is decoded, or the logo blinks off and on.
  final binding = WidgetsFlutterBinding.ensureInitialized()..deferFirstFrame();
  // Phones stay in portrait; tablets (short side 600 dp or more) rotate. iPhone is also set in Info.plist.
  final display = binding.platformDispatcher.views.first.display;
  if (display.size.shortestSide / display.devicePixelRatio < 600) {
    unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
  }
  _Splash.logo
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener((_, _) => binding.allowFirstFrame(), onError: (_, _) => binding.allowFirstFrame()),
      );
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
              navigatorObservers: [TourController.instance.observer, SentryNavigatorObserver()],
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
              home: _Start(
                restoring: session.status == SessionStatus.restoring,
                screen: switch (session.status) {
                  SessionStatus.restoring => const SizedBox.shrink(),
                  SessionStatus.signedOut => const LoginScreen(),
                  SessionStatus.signedIn =>
                    session.mustChangePassword ? const ChangePasswordScreen(forced: true) : const HomeShell(),
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The first screen: the splash fades away over it, and sign-in, change password and Home fade in
/// as they take over. The screen left behind goes at once, as signing out has cleared its data.
class _Start extends StatelessWidget {
  const _Start({required this.restoring, required this.screen});

  final bool restoring;
  final Widget screen;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Stack(
      fit: StackFit.expand,
      children: [
        FadeIn(key: ValueKey(screen.runtimeType), from: Offset.zero, child: screen),
        IgnorePointer(
          ignoring: !restoring,
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.slow),
            // The key matters: AnimatedSwitcher drops the old child at once when neither has one.
            child: restoring ? const _Splash(key: ValueKey('splash')) : const SizedBox.shrink(),
          ),
        ),
      ],
    ),
  );
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  static const logo = AssetImage('assets/branding/app_icon_foreground.png');

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: FormaPalette.launch,
    child: Center(
      child: Image(
        image: logo,
        // The size Android 12+ draws the app icon on its launch screen, so the mark stays put.
        height: 196,
        semanticLabel: 'Forma',
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}
