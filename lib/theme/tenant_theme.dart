import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_tokens.dart';
import 'app_type.dart';
import 'forma_palette.dart';
import 'forma_roles.dart';

/// Builds the app's ThemeData from a gym palette ("Scoreboard" design system,
/// design-system/index.html is the visual spec).
///
/// Only two gym colours are read: the seed (palette.primary) and the background.
/// Every other role comes from [FormaRoles.derive], which keeps text readable for
/// any gym palette. Before sign-in the app uses [FormaPalette.forma]; after
/// sign-in it rebuilds with the gym's palette and MaterialApp animates the switch.
class TenantTheme {
  /// One theme per set of colours. The app asks for its theme on every session change, and a
  /// rebuilt copy never equals the last one, so MaterialApp would animate the whole app each time.
  static final _built = <(Color, Color, Brightness), ThemeData>{};

  static ThemeData build(FormaPalette p, {Brightness brightness = Brightness.light}) => _built.putIfAbsent(
    (p.seed, p.background, brightness),
    () => fromRoles(FormaRoles.derive(seed: p.seed, background: p.background, brightness: brightness)),
  );

  static ThemeData fromRoles(FormaRoles r) {
    final scheme = ColorScheme(
      brightness: r.brightness,
      primary: r.primary,
      onPrimary: r.onPrimary,
      primaryContainer: r.primaryContainer,
      onPrimaryContainer: r.onPrimaryContainer,
      // Material uses secondary for selection fills (chips, segmented): ink in Scoreboard.
      secondary: r.ink,
      onSecondary: r.onInk,
      secondaryContainer: r.surfaceSunken,
      onSecondaryContainer: r.ink,
      tertiary: r.primaryInk,
      onTertiary: r.surface,
      tertiaryContainer: r.infoContainer,
      onTertiaryContainer: r.onInfoContainer,
      error: r.error,
      onError: r.onError,
      errorContainer: r.errorContainer,
      onErrorContainer: r.onErrorContainer,
      surface: r.bg,
      onSurface: r.ink,
      onSurfaceVariant: r.muted,
      surfaceDim: r.surfaceSunken,
      surfaceBright: r.surface,
      surfaceContainerLowest: r.surface,
      surfaceContainerLow: r.surface,
      surfaceContainer: r.surface,
      surfaceContainerHigh: r.surfaceSunken,
      surfaceContainerHighest: r.surfaceSunken,
      outline: r.borderStrong,
      outlineVariant: r.border,
      inverseSurface: r.ink,
      onInverseSurface: r.onInk,
      inversePrimary: r.barSel,
      shadow: Colors.black,
      scrim: Colors.black,
      surfaceTint: Colors.transparent,
    );

    final text = AppType.textTheme(r.ink, r.muted);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: AppType.body, textTheme: text);
    RoundedRectangleBorder rr(double radius, [BorderSide side = BorderSide.none]) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: side);
    final hairline = BorderSide(color: r.border);
    final disabledFill = r.ink.withValues(alpha: .12);
    final disabledInk = r.ink.withValues(alpha: AppStates.disabled);
    const buttonPadding = EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s20);
    final buttonText = text.labelLarge!;
    OutlineInputBorder field(Color c, [double w = 1.5]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: c, width: w));

    return base.copyWith(
      scaffoldBackgroundColor: r.bg,
      canvasColor: r.bg,
      dividerColor: r.border,
      iconTheme: IconThemeData(color: r.ink, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: r.bg,
        foregroundColor: r.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: hairline),
        iconTheme: IconThemeData(color: r.ink),
        systemOverlayStyle: r.brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: text.titleMedium!.copyWith(fontWeight: FontWeight.w800),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: r.bar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: r.barSel,
        indicatorShape: rr(AppRadius.md),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? r.onBarSel : r.onBar.withValues(alpha: .66),
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontFamily: AppType.body,
              fontSize: 11,
              fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
              color: s.contains(WidgetState.selected) ? r.onBar : r.onBar.withValues(alpha: .66),
            )),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: r.ink,
        unselectedLabelColor: r.muted,
        labelStyle: text.labelLarge!.copyWith(fontSize: 14),
        unselectedLabelStyle: text.labelLarge!.copyWith(fontSize: 14),
        indicatorColor: r.primaryInk,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: UnderlineTabIndicator(borderSide: BorderSide(color: r.primaryInk, width: 3)),
        dividerColor: r.border,
        overlayColor: WidgetStatePropertyAll(r.ink.withValues(alpha: AppStates.hover)),
      ),
      cardTheme: CardThemeData(
        color: r.surface,
        surfaceTintColor: Colors.transparent,
        // Same soft gym-tinted lift as SurfaceCard; dark mode stays flat.
        elevation: r.brightness == Brightness.light ? 2 : 0,
        shadowColor: Color.lerp(r.ink, r.primary, .35)!.withValues(alpha: .25),
        margin: EdgeInsets.zero,
        shape: rr(AppRadius.lg, hairline),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: r.primary,
          foregroundColor: r.onPrimary,
          disabledBackgroundColor: disabledFill,
          disabledForegroundColor: disabledInk,
          minimumSize: const Size(64, AppSpace.targetMin),
          padding: buttonPadding,
          shape: rr(AppRadius.md),
          textStyle: buttonText,
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: r.ink,
          foregroundColor: r.onInk,
          disabledBackgroundColor: disabledFill,
          disabledForegroundColor: disabledInk,
          minimumSize: const Size(64, AppSpace.targetMin),
          padding: buttonPadding,
          shape: rr(AppRadius.md),
          textStyle: buttonText,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: r.primaryInk,
          disabledForegroundColor: disabledInk,
          minimumSize: const Size(64, AppSpace.targetMin),
          padding: buttonPadding,
          side: BorderSide(color: r.borderStrong, width: 1.5),
          shape: rr(AppRadius.md),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: r.primaryInk,
          disabledForegroundColor: disabledInk,
          minimumSize: const Size(48, AppSpace.targetMin),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s12),
          shape: rr(AppRadius.md),
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: r.ink,
          minimumSize: const Size.square(AppSpace.targetMin),
          shape: rr(AppRadius.md),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: r.ink,
        foregroundColor: r.onInk,
        shape: rr(AppRadius.lg),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: r.surface,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s12, vertical: AppSpace.s16),
        border: field(r.borderStrong),
        enabledBorder: field(r.borderStrong),
        disabledBorder: field(r.border),
        focusedBorder: field(r.primaryInk, 2.5),
        errorBorder: field(r.error),
        focusedErrorBorder: field(r.error, 2.5),
        prefixIconColor: r.muted,
        suffixIconColor: r.muted,
        labelStyle: TextStyle(color: r.muted, fontWeight: FontWeight.w600),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
            (s) => TextStyle(color: s.contains(WidgetState.error) ? r.error : r.primaryInk, fontWeight: FontWeight.w600)),
        hintStyle: TextStyle(color: r.subtle),
        helperStyle: TextStyle(color: r.muted, fontSize: 12),
        errorStyle: TextStyle(color: r.error, fontSize: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: r.primaryContainer,
        selectedColor: r.ink,
        disabledColor: r.surfaceSunken,
        labelStyle:
            TextStyle(fontFamily: AppType.body, fontSize: 13, fontWeight: FontWeight.w700, color: r.onPrimaryContainer),
        secondaryLabelStyle: TextStyle(fontFamily: AppType.body, fontSize: 13, fontWeight: FontWeight.w700, color: r.onInk),
        side: BorderSide.none,
        shape: rr(AppRadius.sm),
        checkmarkColor: r.onInk,
        iconTheme: IconThemeData(color: r.onPrimaryContainer, size: 16),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.ink : r.surfaceSunken),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled)
              ? disabledInk
              : s.contains(WidgetState.selected)
                  ? r.onInk
                  : r.muted),
          side: WidgetStatePropertyAll(BorderSide(color: r.surfaceSunken, width: 4)),
          shape: WidgetStatePropertyAll(rr(AppRadius.md)),
          textStyle: WidgetStatePropertyAll(buttonText.copyWith(fontSize: 14)),
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.surface : r.borderStrong),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.primaryInk : r.surfaceSunken),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.primaryInk : r.borderStrong),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.primaryInk : Colors.transparent),
        checkColor: WidgetStatePropertyAll(r.surface),
        side: BorderSide(color: r.borderStrong, width: 2),
        shape: rr(AppRadius.xs),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? r.primaryInk : r.borderStrong),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: r.primaryInk,
        inactiveTrackColor: r.surfaceSunken,
        thumbColor: r.primaryInk,
        overlayColor: r.primaryInk.withValues(alpha: AppStates.focus),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: r.primaryInk,
        linearTrackColor: r.surfaceSunken,
        circularTrackColor: r.surfaceSunken,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      dividerTheme: DividerThemeData(color: r.border, space: 1, thickness: 1),
      listTileTheme: ListTileThemeData(
        iconColor: r.ink,
        textColor: r.ink,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        subtitleTextStyle: text.bodyMedium!.copyWith(color: r.muted, fontSize: 13),
        leadingAndTrailingTextStyle: text.bodyMedium!.copyWith(color: r.muted),
        minVerticalPadding: AppSpace.s8,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: r.ink,
        collapsedIconColor: r.ink,
        textColor: r.ink,
        collapsedTextColor: r.ink,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: r.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shape: rr(AppRadius.lg),
        titleTextStyle: text.titleLarge!.copyWith(fontWeight: FontWeight.w800),
        contentTextStyle: text.bodyLarge!.copyWith(color: r.muted, fontSize: 15),
        barrierColor: Colors.black.withValues(alpha: .48),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: r.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: r.surface,
        showDragHandle: true,
        dragHandleColor: r.borderStrong,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
        modalBarrierColor: Colors.black.withValues(alpha: .48),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: r.ink,
        contentTextStyle: TextStyle(fontFamily: AppType.body, color: r.onInk, fontSize: 14, fontWeight: FontWeight.w600),
        actionTextColor: r.onInk,
        behavior: SnackBarBehavior.floating,
        shape: rr(AppRadius.md),
        elevation: 6,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: r.ink, borderRadius: BorderRadius.circular(AppRadius.sm)),
        textStyle: TextStyle(fontFamily: AppType.body, color: r.onInk, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: r.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: rr(AppRadius.md, hairline),
        textStyle: text.bodyLarge!.copyWith(fontSize: 15),
      ),
      badgeTheme: BadgeThemeData(backgroundColor: r.error, textColor: r.onError),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: r.primaryInk,
        selectionColor: r.primaryInk.withValues(alpha: .24),
        selectionHandleColor: r.primaryInk,
      ),
      extensions: [r],
    );
  }
}
