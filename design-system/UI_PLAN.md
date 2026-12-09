# Forma member app: UI enhancement plan ("Scoreboard")

Status (2026-12-08): **Phases A, B, C1–C8 and D done** except Phase D's real-device check (needs a low-end Android phone). Still open from C2: count pills on the My activity tabs. Phase D checks run with `flutter test`: `literal_audit_test.dart` (no colour, font-size or EdgeInsets literals in screens/widgets; opt out a line with `// literal-ok: reason`), `a11y_test.dart` (200% text on a 360dp phone in en/ar, 48dp targets, labelled buttons, reduce motion), `goldens_test.dart` (48 images in test/goldens, Windows only; refresh with `flutter test test/goldens_test.dart --update-goldens`). Time comes from `package:clock` so tests can freeze it. Still open from C2: count pills on the My activity tabs.
Source of truth for the look: `design-system/styles.css`, `index.html` (catalogue), `concept.html` (Home + Package detail).

## Decisions (from the user)

| Topic | Decision |
|---|---|
| Direction | **Scoreboard**: big condensed numerals for progress, a flat seed-coloured hero block, neutral ink nav bar, tight 8px corners, hairline borders, no shadows on in-page surfaces |
| Feel | Energetic and sporty |
| Gym colour control | The gym picks **primary (seed) + background**. The app derives every other role and checks contrast |
| Dark mode | Yes. It follows the phone setting and is derived from the same seed |
| Languages | English + Arabic (RTL), as today |
| Platform reference | Cross-platform: Material 3 token model + MUI component breakdown, built in Flutter |

## What's wrong today (audit of `lib/`)

1. **Raw gym colours go straight into the theme.** `TenantTheme.build` maps 7 saved hexes 1:1 onto Material roles. Readable text depends on `estimateBrightnessForColor`, not on WCAG contrast. A pale or loud gym palette can produce unreadable nav bars, prices (`PriceText` uses `primary` as text) and progress bars.
2. **Fixed sand borders, white cards and white inputs** (`FormaPalette.sand`, `Colors.white`) clash with any non-cream background, and there's no dark mode.
3. **No type system.** The app uses default Roboto with ad-hoc `fontSize`/`FontWeight` in screens, and Arabic falls back to the system font. Numbers (sessions, days, prices, order numbers) have no emphasis.
4. **No spacing, radius or motion tokens.** There are about 100 inline `EdgeInsets`/`fontSize`/`BorderRadius` literals in `screens/` and 33 `Color(0x…)` literals across `screens/` and `widgets/` (login 16, status_chip 10).
5. **Hierarchy.** The check-in card uses a primary→secondary gradient, and the package, PT and alerts are equal-weight cards. Loading shows centred spinners, and empty or error states are plain centred text (`CatalogMessage`, `e.toString()`).
6. **RTL hygiene.** The code mixes `EdgeInsets` with directional layout, and arrows and chevrons don't mirror consistently.
7. **Payment choice** is a dialog. The order state (placed → paid → active) isn't visualised. The order number is a plain `SelectableText`.

## Target architecture (Flutter)

```
lib/theme/
  color_math.dart      // OKLCH <-> sRGB, WCAG contrast, fit(): a 1:1 port of design-system/derive.mjs
  forma_roles.dart     // ThemeExtension<FormaRoles>: every role in styles.css (primary, primaryInk, bar, barSel, *Container…)
  derive_roles.dart    // FormaRoles derive(Color seed, Color background, Brightness)
  app_tokens.dart      // AppSpace (4…64 + gapRelated/gapSection/gapMajor/gutter), AppRadius, AppMotion, AppStroke
  app_type.dart        // Cairo TextTheme (MUI variant → Material slot) + ScoreText styles (Barlow Condensed)
  tenant_theme.dart    // build(seed, bg, brightness) → ThemeData with every component theme wired to roles
  forma_palette.dart   // keeps parsing the saved palette; exposes seed (= primary) + background only
lib/ui/                // shared widgets (Stat, SegmentedBar, AppAlert, EmptyState, Skeleton, OrderCode,
                       // OrderStepper, PayOptionSheet, ListGroup, SectionHeader, StatusChip)
assets/fonts/          // Cairo 400/500/600/700/800 + Barlow Condensed 700/800 (SIL OFL), bundled, not fetched at runtime
```

Rules every PR follows:
- Screens never use `Color(0x…)`, raw `fontSize` or literal `EdgeInsets`. They use `FormaRoles.of(context)`, `AppSpace`, `Theme.textTheme` and `ScoreText`.
- Use `EdgeInsetsDirectional`/`AlignmentDirectional` only. Directional icons set `matchTextDirection: true`.
- At most one brand (seed) block and one contained-primary button per screen.
- Numerals (counts, prices, times, codes) use `ScoreText`. They're Latin digits in both languages, wrapped in an LTR isolate.

## Phases

### Phase A: Foundations (theme layer only, no screen rewrites) · size M
1. Port `derive.mjs` → `color_math.dart` + `derive_roles.dart`. Unit test: the three sample gyms (Forma, Ember, Volt × light/dark) reproduce the hexes in `styles.css`, and all 150 contrast pairs pass. Add a property test over random seed/background pairs that asserts ≥ 4.5:1 text and ≥ 3:1 UI.
2. `FormaRoles` ThemeExtension (with `lerp`, so the sign-in → gym palette transition still animates).
3. `TenantTheme.build(seed, background, brightness)`. It wires FilledButton, OutlinedButton, TextButton, IconButton, InputDecoration, Card (elevation 0 + hairline), Chip, NavigationBar (`bar` / `barSel`), TabBar (3px `primaryInk` indicator), AppBar (bg + hairline), Dialog, BottomSheet, SnackBar (floating ink), Switch, Checkbox, Radio, SegmentedButton, ProgressIndicator, Divider, ListTile and Tooltip from the token values in `index.html`.
4. `MaterialApp`: `theme` + `darkTheme` + `themeMode: ThemeMode.system`. Add an Account setting (System / Light / Dark), stored with `shared_preferences`.
5. Bundle the fonts and set `fontFamily: 'Cairo'` globally. Add `ScoreText` styles.
6. `FormaPalette.fromTenant` keeps its current fallbacks (empty / Leap starter / identical to Forma → Forma look) but returns just `seed` and `background`. Navbar/secondary/accent/text/icon are no longer read by the app. The web dashboard keeps all 7 for the staff UI; see *Open questions*.

Exit check: every screen picks up the new colours, type and shapes with no layout changes. `flutter analyze` is clean. The golden smoke test renders Home in 3 gyms × 2 modes × 2 languages.

### Phase B: Shared widgets (`lib/ui/`) · size M
Build from the catalogue's Copy-as-prompt specs: `Stat`, `SegmentedBar`, `AppAlert` (replaces `_Alert`), `StatusChip` (container roles), `EmptyState` (replaces `CatalogMessage`), `Skeleton`, `OrderCode`, `OrderStepper`, `PayOptionSheet` (replaces the `payment_choice.dart` dialog), `ListGroup` + `SectionHeader`, `GymLogo` (squared, `on-bar` fallback). Each widget gets a widget test in both text directions.

### Phase C: Screens, in order of member traffic · size L
1. **Home** (`home_tab.dart`): merge the package card and the check-in card into one flat **brand block**: package name + status, `Stat` sessions left / days left, `SegmentedBar` (linear above 30 sessions), end date, then QR + name + #id. Tapping the QR opens a full-screen white QR view. Alerts become `AppAlert`. The PT card becomes a small `Stat` row. Add a "Next class" `slot` when booking is on. Use a skeleton while loading, and an alert with retry instead of the raw error string.
2. **Shell** (`home_shell.dart`): the app bar sits on the background with a hairline and a start-aligned gym logo + name. The bottom bar is the ink `bar` with the `barSel` pill. My activity tabs get counts and become scrollable above 3.
3. **Shop** (`shop_tab.dart`, `catalog_widgets.dart`): the `PackageOfferCard` gets the offer layout (price in numerals, includes as chips). Add a new **Package detail** route (see concept screen 2): big price, includes list, inline pay options, sticky "Pay 2,400 EGP" CTA. Drop-ins become a list group.
4. **Schedule** (`schedule_tab.dart`): a day strip (toggle with numerals) and `slot` rows with Book / Booked / Full. Use an empty state when there are no classes.
5. **My activity** (`my_actions_tabs.dart`, `packages_tab.dart`, `attendance_tab.dart`): packages get `SegmentedBar` + status chips. Check-ins are grouped by month with a count `Stat`. Orders show `OrderCode` + `OrderStepper` (placed → pay → gym checks → active, error step on rejection). Requests show status chips.
6. **Payments** (`instapay_pay_screen.dart`, `card_pay_screen.dart`): InstaPay gets the order code, the stepper, copyable IPA/mobile rows and an upload tile. Card pay gets an ink app bar over the web view and a result screen with one large status (success / failed / pending) and one action.
7. **Sign-in, Change password, Account** (`login_screen.dart`, `change_password_screen.dart`, `account_tab.dart`): sign-in stays Forma-branded (navy seed + cream) but uses the new fields, buttons and type, and drops the decorative glows. Account becomes list groups: profile, theme, language, password, sign out.
8. **Guest home** (`guest_home_tab.dart`): an empty-state composition plus a clear path to the Shop.

### Phase D: Hardening · size S–M
- A literal audit script (grep in CI) that fails on `Color(0x`, `fontSize:` or `EdgeInsets.` inside `lib/screens` and `lib/widgets`.
- An RTL pass: every screen in Arabic, plus directional icons.
- Accessibility: text scale 200% without clipping, semantics labels on the QR, nav and stats, 48dp targets, reduce-motion respected.
- Golden tests: Home, Shop, Package detail and Schedule × 3 gyms × light/dark × en/ar.
- Visual QA on a real low-end Android device (font rendering for Cairo, QR scan reliability on the brand block).

## Suggested order and checkpoints
A → B → C1–C2 (ship as one update: the biggest visible win) → C3–C4 → C5–C6 → C7–C8 → D, with golden tests added per phase. Each phase lands separately. `forma_member` isn't under git yet, so set that up (or snapshot) before Phase A, because Phase A touches every screen through the theme.

## Icon mapping (Flutter)
Use Material outlined icons where they exist. Directional ones set `matchTextDirection`.
home → `Icons.home_outlined` · shop → `storefront_outlined` · calendar → `calendar_month_outlined` · activity → `card_membership_outlined` · user → `person_outline` · back → `arrow_back` · qr → `qr_code_2` · dumbbell → `fitness_center` · snow → `ac_unit` · pause → `pause_circle_outline` · block → `block` · users → `group_outlined` · gift → `card_giftcard` · card → `credit_card` · transfer → `swap_horiz` · cash → `payments_outlined` · copy → `content_copy` · upload → `upload_outlined` · lock → `lock_outline` · globe → `language` · moon → `dark_mode_outlined` · bell → `notifications_none` · check-circle → `check_circle_outline` · warn → `warning_amber` · info → `info_outline`.

## Open questions (don't block Phase A)
1. **Dashboard branding form**: should the gym dashboard show a "Member app" preview, with only the two colours that matter for the app marked? Today it saves 7 and the app will read 2.
2. **Full-screen QR brightness**: should we add a package (e.g. `screen_brightness`) to raise brightness while the QR is open? This is a new dependency and an Android permission check.
3. **App size**: the bundled fonts add about 1 MB. The alternative is `google_fonts` with runtime fetch, which means offline first-run falls back to the system font.
