# Forma member app: UI enhancement plan ("Scoreboard")

Status: **Phase F (daily use + News): F1–F5 built 2026-12-20, uncommitted. F2 (server) is not deployed yet, and F3 must not ship before it. F6 (real phones) is still open.** 2026-12-08: **Phases A, B, C1–C8 and D done** except Phase D's real-device check (needs a low-end Android phone). Phase D checks run with `flutter test`: `literal_audit_test.dart` (no colour, font-size or EdgeInsets literals in screens/widgets; opt out a line with `// literal-ok: reason`), `a11y_test.dart` (200% text on a 360dp phone in en/ar, 48dp targets, labelled buttons, reduce motion), `goldens_test.dart` (48 images in test/goldens, Windows only; refresh with `flutter test test/goldens_test.dart --update-goldens`). Time comes from `package:clock` so tests can freeze it. C2's count pills were replaced by F4.4 (a count on Orders only).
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

### Phase E: Motion and smoothness · size M–L (built 2026-12-20 except E3.4, real-phone check pending)

The look stays Scoreboard. This phase removes stutter first, then adds motion. No new packages: Flutter's own widgets cover all of it.

**Rules**
- Motion must show a state change, guide the eye or keep the member's place. Otherwise leave it out.
- Durations and curves come from `AppMotion` through `AppMotion.of(context, …)`, so reduce motion turns them off. Enter = `base` (220 ms), exit and press = `fast` (120 ms), full-screen change = `slow` (360 ms).
- Animate opacity and transform. Animate size only on small blocks, never on long lists.
- Directions follow the reading direction (Arabic slides the other way).
- Never delay a tap: the action starts at once and the animation runs beside it.
- **Tour keys are GlobalKeys** (`lib/help/tour_controller.dart`). A cross-fade that holds the old and new copy of a keyed widget crashes. Content that contains `TourKeys` fades in only; it is never cross-faded with another copy of itself, and tour keys stay outside any `Hero`.
- **The shell keeps its `IndexedStack`**: the tours look for it by type, and `ReloadOnShow` needs `Visibility`.
- All tabs live in one route, so a `Hero` in a hidden tab still takes part. Wrap each tab in `HeroMode(enabled: it is the one shown)`.
- No animation that repeats forever on a loaded screen: `pumpAndSettle` would hang the tests.

**E1. Remove stutter (size S): built 2026-12-20.** `TenantTheme.build` cache, rest timer notifier, `AppImage`, navy launch + `_Start`/`FadeIn` in `main.dart`; tests in `smoothness_test.dart` and `coaching_test.dart`. Launch checked on an Android 17 emulator (the splash shows the launch screen's own F mark, same size, so they run together). Give `AnimatedSwitcher` children keys: without them it drops the old child at once. The splash cross-fades; sign-in → Home only fades in, because the signed-out screen has lost its data.
1. Theme cache (`theme/tenant_theme.dart`). `main.dart` builds both themes on every session change. `FormaRoles` has no `==`, so an identical rebuild counts as a new theme (checked: `build(p) == build(p)` is false) and the whole app runs a 200 ms colour animation after each profile or config refresh. Keep the last theme, keyed on the seed and background colour values + brightness (the palette has no `==` either, so never key on the palette object). Test: two palettes built separately from the same colours return the same theme object.
2. Rest timer (`coaching/today_view.dart`). `_restLeft` calls `setState` on the whole Today page every second, and that page builds every exercise and meal. Move the countdown into `_RestBar` state or a `ValueNotifier`. Use `ScoreText` for the time so the digits stop shifting.
3. Images. The five `Image.network` uses decode at full size, even 56 px thumbnails. Add one `lib/ui/app_image.dart` that decodes near the shown size × pixel ratio, fades in and falls back as today. Set one side only, with headroom: both sides distort the picture, and an exact fit blurs `BoxFit.cover`. Use it in `gym_logo`, `workout_card`, `exercise_detail_sheet`, `pt_preview_screen` and `account_tab`.
4. Launch. Today: white native screen → navy splash with a spinner → Home, as hard cuts. Make the native launch background navy (`#192A46`, Android including the Android 12 splash, and iOS), show the Forma logo in `_Splash`, and fade between splash, sign-in and Home.

**E2. Loading and refreshing without jumps (size M)** — built 2026-12-20, checked on an emulator with slow answers; real-phone check pending. `FadeIn` (rises 8 px; `play: false` for rows a lazy list builds again), `LateContent` (cards that arrive late), `StaleContent` (old content dimmed and locked under a progress line), `SkeletonList.cards`. The Coaching month report and Shop search keep their old content too.
1. `FadeIn` in `lib/ui/` (exists since E1, opacity only): content fades in and rises 8 px when it replaces a skeleton. It replays on a key change: the old copy leaves in the same frame and only the new one animates (not `AnimatedSwitcher`, see the tour-key rule). Use it in `_Loader`, Home, Shop, Schedule, Check-ins, Coaching and Training. It plays on first load only, not on refresh.
2. Skeletons shaped like the screen they stand for (Schedule rows, Shop tiles, Today). `SkeletonList` is generic, so the layout jumps when data lands.
3. Keep the old content while a new day or branch loads. Today, `_goTo` clears the Coaching page back to a skeleton on every day change; the Schedule branch chips give no sign of loading. Dim the old content and show a thin progress line. The old day's ticks must not be editable while dimmed.
4. Home: "Next class" and "How busy" arrive late and push the page down. Open them with `AnimatedSize`.

**E3. Moving between screens (size M)** — built 2026-12-20 except E3.4 (waits for E3.3 on a real phone); checked on an Android 17 emulator. Tabs use `FadeOnChange` (keeps state). The QR `Hero` needs a straight `RectTween`: the default arc stretches the tile. Back gesture checked on card pay (summary only), InstaPay and log workout.
1. Page transitions: keep Flutter's defaults; the `MaterialPageRoute` calls stay as they are. iPhone keeps its native slide and swipe back. Android keeps predictive back; set `enableOnBackInvokedCallback` in the manifest so Android 13–15 get it too, then check the three `PopScope` screens (card pay, InstaPay, log workout).
2. Bottom tabs: the new tab fades in quickly (`fast`), wrapped around the `IndexedStack`. The app-bar title fades with it.
3. Home QR → full-screen QR: the QR grows from the card (`Hero`). This is the one signature transition. Keep the code fully opaque and on white, so it scans at any moment.
4. Shop package card → Package detail: the price travels (`Hero`). Do it only if E3.3 feels right on a real phone; two copies of one tag in a route crash, so tags include the list they come from.
5. Schedule day change: the day highlight animates and the new list enters with `FadeIn` from the side of the new day. The old day's rows leave at once, because they hold the same tour keys.

**E4. Touch and progress feedback (size M)** — built 2026-12-20. Pieces in `lib/ui/`: `AppHaptics`, `PressScale` (give its controller to the InkWell or button inside), `BusySwap` (the planned `BusyButton`: swaps a label, an icon or a whole button for a spinner without moving anything), `ClosingRow`.
1. Haptics (none in the app today): light tick on bottom tabs, day strip and set ticks; success on booking, order placed and workout complete; alert when the rest timer ends.
2. Press feedback: cards and big buttons shrink to 0.98 while held. Put it in `SurfaceCard` and one shared wrapper.
3. `SegmentedBar` fills and `Stat` numbers count when the value changes. Screen readers get the final value only.
4. `BusyButton` in `lib/ui/`: label ↔ spinner fades with no width change. It replaces about ten hand-made copies.
5. Booking: the row changes Book → spinner → Booked in place.
6. Workout complete: one short moment (bar fills, trophy alert opens, haptic). Rest bar slides in and out.
7. Rows removed from Log workout and cancelled bookings close smoothly.

**E5. Check (size S)** — tests done 2026-12-20, no golden changed; the real-phone lines below are still open.
- `flutter test` passes, including the 48 goldens. E1.3 and E4.4 touch widgets that appear in them, so explain every golden difference; never refresh them blindly.
- New tests: same theme object for the same palette; reduce motion skips every new animation; changing day and tab quickly throws no duplicate-key or duplicate-Hero error; all tours still run.
- On a real low-end Android phone in profile mode, and on an iPhone: launch, all tabs, Schedule day changes, a long workout with the rest timer. Target: no visible stutter, and frames mostly under 16 ms. Record E1 before and after.

**Order:** commit the current work → E1 → E2 → E3 → E4 → E5. Each step ships on its own. E1 + E2 give most of the smoothness.

**Left out on purpose:** animation packages (Rive, Lottie, `animations`), staggered lists, parallax, blur or glass effects, changes to the colours, fonts or layout.

### Phase F: Daily use and News · size L (planned 2026-12-20, F1–F5 built, F6 open)

Two goals: fix behaviour that gets in the member's way, and add **News**, where every notification is kept. The look does not change. F1 ships first and alone. F2 (server) must be live before F3 (app).

**F1. Fixes (size M, app only)**: built 2026-12-20. The draft lives in `CoachingStore`, keyed per member like the offline queue, so it stays after sign-out and only that member sees it.
1. Rest timer (`coaching/today_view.dart`). Store the end time (`clock.now()` + rest) and work out the seconds left on every tick and on app resume, so a locked phone no longer stops it. Do not start it after the last set. If the rest ended while the app was away, close the bar quietly. Test: move the clock 60 s without ticking, then resume.
2. Home reloads when shown (`home_tab.dart`). Use `ReloadOnShow`, as Schedule does, for the next class and busyness. Also reload after `scanClassQr`. Leave out a class that has already ended. Stop the 2-minute busyness timer while Home is hidden. Test: book in Schedule, go back to Home, see the class.
3. Renew on Home. Show one button in the brand block when the Shop tab exists (`ShellNavigator.has('shop')`): no package → "See packages"; 7 days or 2 sessions left or fewer → "Renew". Both open Shop. Hide "Renew" when another package is already upcoming. Guests keep their own page.
4. Workout draft (`training/log_workout_screen.dart`, `core/session_store.dart`). Save a new workout on the phone shortly after each change and when the app goes to the background. Opening Log workout offers Continue or Start over. Keep the same workout id, so a retry cannot save it twice. Clear it after Save and after Leave. It belongs to one account. Edits of an old workout are not drafted.

**F2. News: server (size M, `Forma/Backend`)**: built 2026-12-20, uncommitted, not deployed. Differences from the steps below: `notificationId` and its unique index were left out, because nothing resends a notification; the list is ordered and paged by `_id` (index member + `_id`), not `createdAt`; link ids sit in one `link` object; disabled logins get no News. For F3: `GET /news` returns {items: [{id, kind, section, link, en, ar or null, read, createdAt}], unread, nextCursor}, `before` = `nextCursor`, `unread=true` lists unread only; `upTo` is the id of the newest item shown; both read routes return {unread}; the push carries `newsId`.

Today nothing is stored per member: a push that is missed or swiped away is gone, and a member who refused notifications gets nothing.
1. New model `MemberNews`, one row per member and notification: `member`, `kind`, `section`, link ids (`orderId`, `planId`, `slotId`), `en` and `ar` {title, body}, `notificationId` (gym-written ones), `readAt`, `createdAt`. Tenant plugin as usual. Indexes: member + createdAt (list), member + readAt (unread), unique member + notificationId where set. Rows are deleted after 90 days (`ttlRetention.js`).
2. Save in the one place every push passes: `services/push/memberPush.js`. `notifyMembers` writes the rows **before** sending, and also when Firebase is off or the member has no phone registered. Only members with an app login (`MemberPortalAccount`) get rows. A failed write is logged and never stops the push or the booking/order behind it.
3. Both languages are stored, so News follows the app language when it changes.
4. Not stored: `checkin_choice` (a question that is only valid for a moment).
5. Gym-written notifications (Management → App notifications) are stored too, for everyone in the chosen group **with an app login**, not only those with a phone registered. The push still goes to phones only. The send screen therefore needs two numbers: people who get it in News and phones that get a push. "No one in this group" then means no app logins. Files: `services/push/appNotifications.js`, and in the dashboard `pages/appNotifications/AppNotifications.jsx` and `components/PushTracker.jsx`; deploy backend and dashboard together. One row per member on purpose: it records who was in the group at send time, which a lookup at read time would lose.
6. The push data gains `newsId`, so a tapped push can be marked read. Older app versions ignore it. `deliver` must also select `member` for each phone, because the id differs per member.
7. Routes under `/member-portal`, signed-in members and guests, mobile only. Every query is limited to the signed-in member.
   - `GET /news?before=&limit=20` → newest first, with `unread` and the next cursor
   - `POST /news/:id/read`
   - `POST /news/read-all` {upTo: the newest row on screen}, so one that arrives in the same second stays unread
   - `GET /badges` → {news: unread, orders: orders the member must act on} (used by F3 and F4)
8. Deleting the app account deletes its News rows, next to `MemberDevice` in `deleteAccount`.
9. Tests: saved without a phone and without Firebase; another member or gym cannot read or mark a row; read-all respects `upTo`; a resend makes no second row. Two existing tests change meaning: `memberPush.test.js` (Firebase off must now still save News) and `appNotifications.test.js` (`NO_RECIPIENTS`). Run `migrate:indexes` on deploy.

**F3. News: app (size M)**: built 2026-12-20. The counts live in `SessionController.newsUnread` / `ordersWaiting` (`ValueNotifier`s, so a count change doesn't rebuild the app). `refreshBadges()` is quiet: an older server without `/badges` keeps the counts at 0. A foreground push's local notification now carries `{section, newsId}` as JSON (a bare section from older builds still opens). Both a News row and a push use `canOpenSection` in `home_shell.dart`. A row with a place calls `push.open(section)`, the same path as a tapped push. `DemoSession` returns no News, so the goldens are unchanged. Tests are in `news_test.dart`, plus a News screen entry in `a11y_test.dart`.
1. **News lives in the Account tab** (owner, 2026-12-20): a "News" row at the top of Account, under the profile header, with the unread count ("9+" above nine). It opens the News screen. The Account icon in the bottom bar shows the same count, so a member on another tab knows there is something new. No bell and no extra tab.
2. `screens/news_screen.dart`: newest first, grouped by Today / Yesterday / date. Each row has an icon for its kind, title, text and time.
3. Read and unread must be clear without colour: unread rows have a bold title, a dot and a tinted background; read rows are plain. Screen readers hear "Unread" first.
4. Filter chips: **All** and **Unread**.
5. **Mark all as read** in the app bar, shown only while something is unread. The rows change at once and go back with a message if the server refuses.
6. Opening News does not mark anything read. Tapping a row marks it read and opens its place (order, booking, coach…), through the same code a tapped push uses (`_onPushOpened`). If that part is switched off, or the news is only text, it opens in a small sheet.
7. Tapping a push marks its row read too. The count refreshes at launch, on resume, when a push arrives and after reading.
8. Loading skeleton, older rows load on scroll, pull to refresh, "No news yet" and "All caught up" empty states, retry on error. English and Arabic.
9. New "News" tour, and the `notifications` tour mentions it. Tests: counts, filter, mark all with rollback, tap targets, 200% text, RTL. Keep the demo session at zero unread, so the existing goldens do not change.

News starts empty: earlier notifications were never saved per member, so they cannot be brought back.

**F4. Home, classes and activity (size M, app only)**: built 2026-12-20. Schedule rows open a details sheet. The row and the sheet share one `ClassSlotAction`, and the row's own button still books in one tap. The next class opens Schedule on its day through `ShellNavigator.showScheduleDay`. Add to calendar uses `add_2_calendar`: the Android `<queries>` INSERT intent and the iOS calendar/contacts strings are added. The Home and Schedule goldens were refreshed: Home has the new order and "Book a class"; on Schedule only the row corners changed, now clipped like `SurfaceCard`.
1. Home order: greeting, alerts, package + QR, scan button, **next class**, coaching, training, PT, busyness. The next class opens Schedule on that day. With booking on and nothing booked, show one "Book a class" row. Update the `home-today` tour.
2. Class details: tapping a Schedule row opens a sheet with time, length, coach, branch, seats, price or "in your package", the cancellation rule, and the same action button as the row. The row's own button keeps working in one tap.
3. "Add to calendar" in that sheet for a booked class. Needs a package (see below).
4. My activity: a count on **Orders** only, for orders waiting for the member's payment or transfer screenshot (`/badges`). An order the gym is checking does not count. This replaces the open C2 item.

**F5. Phone and tablet behaviour (size S–M)**: built 2026-12-20.
- `main.dart` locks phones to portrait from the display's short side, and the iPhone key in `Info.plist` is portrait only.
- `ui/page_width.dart` caps every Scaffold body at 640. It passes through untouched below that width, so phones don't change.
- `core/screen_awake.dart` counts holds (QR + rest) and handles brightness. Plugin errors are ignored, so tests and desktop run without the plugins.
- The rest notification is `PushService.showRest`/`cancelRest`: an Android chronometer with `timeoutAfter`; on iPhone, `scheduleRestOver` (`zonedSchedule` in UTC, with sound) is set when Today goes to the background and cancelled when it comes back.
- Limit: it shares the notification plugin with push, so when Firebase fails to start there is no rest notification.
- Tests: `wide_and_awake_test.dart`, and the `coaching_test` rest checks.
1. Phones stay in portrait; tablets rotate. iPhone through `Info.plist`, Android at start-up when the short side is under 600 dp.
2. On wide screens, limit page content to about 640 dp and centre it, in one shared wrapper used by the tabs and the pushed screens. Test at 1024×768.
3. Full-screen QR: full brightness and screen kept on; both go back to normal on close and when the app is left.
4. Today's workout: keep the screen on while a rest is running.
5. Rest on the lock screen. Android: a notification that counts down by itself, with no alarm permission; it disappears at zero without a sound. iPhone: a "Rest is over" notification at the end time. Skipping or finishing the workout removes it. These are not saved in News.

**F6. Finish (size S)**
- Real low-end Android phone and an iPhone: the open E5 checks, plus the rest timer with the phone locked, QR brightness, and a News push tapped while the app is open, in the background and closed.
- Then decide E3.4 (the price moves from Shop to Package detail). Only do it if E3.3 is smooth there.

**New packages:** approved by the owner on 2026-12-20 and added: `screen_brightness` (F5.3), `wakelock_plus` (F5.3–4), `add_2_calendar` (F4.3), `timezone` (F5.5, iPhone). `flutter build apk --debug` builds with them; iOS has not been built yet.

**Defaults chosen, easy to change before building:** News is kept for 90 days; opening it does not mark everything read; guests get it too.

**Left out:** deleting single news items, pictures in news, notification settings per type, the number on the phone's app icon.

**Order:** F1 → F2 → F3 → F4 → F5 → F6. F1 can go out on its own.

### Workout set · size S–M (built 2026-12-21, real-phone check open)

1. Rest ring (`_RestBar` in `today_view.dart`): an 80 px ring in the nav bar's colours. It moves a step per tick and rests in between, so `pumpAndSettle` still settles; the number beats for the last 3 seconds.
2. New record (`training/record_dialog.dart`): shown after saving a new own workout that beats a known best, with the confetti. A workout without a record shows only the message. `TrainingSet.score` copies the server's `setScore`; keep them in step. Not on coach-plan workouts (Today), which have no records to compare with on the phone.
3. `TrendChart`: fill under the line, the latest value and date above it; a tap shows the nearest day.

### Next class photo · size S (built 2026-12-21, server not deployed)

Home's next class is a photo card when `GET /member-portal/bookings` sends `image` (same rule as the schedule: class photo set and pictures on); the plain card otherwise. Both say "Starts in 2h 15m" in the last 24 hours. Home keeps the first signed link while the picture is the same, so it is not downloaded again on every visit.

### Visit calendar, package passes, share my month (built 2026-12-21, real-phone check open)

1. `widgets/visit_calendar.dart` on top of Check-ins: weeks start on Saturday, days with a visit are filled. The tab loads 100 at a time and keeps loading until the month shown is whole; sharing waits for that.
2. My packages: the active package is a `BrandBlock` pass, one that is over is flat and grey, the rest are plain cards.
3. `widgets/share_month.dart`: a 1080x1920 story (Strava style) with the gym's name and logo, the days trained as a dot calendar, visits, week streak and new records, on the gym's colours or the member's own photo (never uploaded), or see-through (saved to photos, since many apps turn a shared transparent PNG black); never the member's name, number, QR or weight. Opened from Check-ins and the PT monthly report. Records need My training on and the server's `beatsEarlier` (not deployed).

New packages: `share_plus` and `gal` (saves the see-through picture), both needed by 3. iOS has `NSPhotoLibraryAddUsageDescription` for Save Image; iOS not built yet.

### Next class to book, movable share photo (built 2026-12-21, real-phone check open)

- Home, nothing booked: the first class the server marks `bookable`, one in the package before a paid drop-in, with its photo and a Book button. `bookClass` in `schedule_tab.dart` is the one booking flow for both screens. Nothing to offer, no answer, or the gym turned it off (dashboard > Member app > Home screen, `classOffer`): the plain "Book a class" row.
- Share picture: `_MovablePhoto` lets the member drag and pinch their photo. It reacts to a shorter drag than the sheet, or an up-and-down drag would close the sheet.

### Phone home-screen widget (built 2026-12-21; Android checked on an emulator, iPhone never compiled)

- Next class and week streak in the gym's colour; a tap opens the app. `lib/core/phone_widget.dart` sends finished words plus the time each stops being true, so the widget drops an ended class or a broken streak by itself (Android within 30 minutes). `SessionController` updates it with every bookings, check-ins, profile, language or booking change and clears it on sign-out.
- Android: `FormaWidget.kt`. Every update must set every field: Android applies it over the views on screen, so a skipped field keeps the last member's text.
- iPhone: `ios/FormaWidget` (own target, App Group `group.com.forma.formaMember`). xtool renames the group, so `PhoneWidgetStore` reads the name from the embedded profile; `ios-ipa.yml` signs ad hoc so that xtool sees the App Group. App Store builds need the App Group switched on for both app IDs in the Apple Developer account.
- Three more, each with its own look (`home_screen_widgets.png`): check-in QR (white in every gym, for scanners), visits this month (light, ring), package (dark bar colour, sessions + days left). Android: `PhoneWidgets.kt`; iPhone: `FormaWidget.swift`. Each reads one saved part (`pass`, `month`, `package`) that carries its colours, or an `empty` text. The QR is drawn from rows of 0/1 made in Dart. Days left are counted on the phone, the same way as `Subscription.daysLeft`.
- Today's workout (`home_screen_widget_workout.png`): the plan day's name, exercises, sets done in a ring and the days ahead (filled = training day), on the gym's brand gradient; the ring shows a check when done and a moon on a rest day; a tap opens Coaching > Today. The saved `workout` part holds seven days, so it moves to the next day by itself (Android within 30 minutes of midnight). Loaded with Home, updated on every tick (`CoachingApi.onToday`). The tap: Android passes the section in the intent, iPhone uses `forma-widget://workout` (`SceneDelegate`), and `PhoneWidget.takeOpened` hands it to `PushService.open`, as a notification tap does.
- Quick buttons (same picture): My QR (full screen), Scan class, Book, Workout; only those the gym and member have (`PhoneWidget._actions`, sections of `home_shell.dart`).
- iPhone Lock Screen (iOS 16+, `ByPlace` in `FormaWidget.swift`): next class (lines, inline), workout (lines, circle), month (circle), and a QR button that opens the full-screen code, because the Lock Screen's faint single colour can't be scanned.
- Widget picker (`home_screen_widget_picker.png`): sample content, never the sign-in text. Android: the widget layouts' own texts and pictures are the sample (`preview_*`), so every update must set every field, and `widget_loading` stands in until the first one. iPhone: `samplePart` / `FormaEntry(sampleAt:)` when the gallery asks and there is nothing real to show.
- Limits: changes made elsewhere (the gym cancels a class) show after the app is next opened. No booking from the widget itself.

### Shorter Home (built 2026-12-21, real-phone check open)
- Order: greeting, alerts, package + QR, scan button, class, busyness, progress, coaching, training, gallery.
- First load: the package and QR show at once; placeholders stand below until class, busyness and progress have all answered (4 seconds at most), then they fade in together. Later answers open in place.
- The progress card is the ring and the streak; a tap opens Check-ins, where the badges and Share my month are (`BadgesCard`, `ShellNavigator.select('checkins')`, also when Check-ins sits inside My activity).
- The PT balance is a line in the coaching card; its own row only when coaching is off.
- Busyness shows the capacity circle with its percent, always visible (most gyms want it); level, headcount, peak hours and branch picker sit beside it.

## Suggested order and checkpoints
A → B → C1–C2 (ship as one update: the biggest visible win) → C3–C4 → C5–C6 → C7–C8 → D, with golden tests added per phase. Each phase lands separately. `forma_member` isn't under git yet, so set that up (or snapshot) before Phase A, because Phase A touches every screen through the theme.

## Icon mapping (Flutter)
Use Material outlined icons where they exist. Directional ones set `matchTextDirection`.
home → `Icons.home_outlined` · shop → `storefront_outlined` · calendar → `calendar_month_outlined` · activity → `card_membership_outlined` · user → `person_outline` · back → `arrow_back` · qr → `qr_code_2` · dumbbell → `fitness_center` · snow → `ac_unit` · pause → `pause_circle_outline` · block → `block` · users → `group_outlined` · gift → `card_giftcard` · card → `credit_card` · transfer → `swap_horiz` · cash → `payments_outlined` · copy → `content_copy` · upload → `upload_outlined` · lock → `lock_outline` · globe → `language` · moon → `dark_mode_outlined` · bell → `notifications_none` · check-circle → `check_circle_outline` · warn → `warning_amber` · info → `info_outline`.

## Open questions (don't block Phase A)
1. **Dashboard branding form**: should the gym dashboard show a "Member app" preview, with only the two colours that matter for the app marked? Today it saves 7 and the app will read 2.
2. ~~**Full-screen QR brightness**~~: done in F5.3 with `screen_brightness` (no Android permission is needed for app-only brightness).
3. **App size**: the bundled fonts add about 1 MB. The alternative is `google_fonts` with runtime fetch, which means offline first-run falls back to the system font.
