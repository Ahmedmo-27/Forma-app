# Forma member app

One Flutter app for every Forma gym. Members sign in on the general Forma
sign-in screen; the app then switches to their gym's logo and color palette.

## How it works

1. **Sign in (Forma look).** Username `<gym-slug>.<member-id>` (e.g. `ironclub.1024`)
   and the password the gym sent on WhatsApp — the same account as the web
   member portal (`/member/login`).
2. The app calls `POST /api/member-portal/login` with the header
   `X-Forma-Client: mobile`. The backend:
   - checks the password, then the gym's status, then the gym's **`mobile_app`**
     entitlement. Without it the answer is `403 MOBILE_APP_NOT_ENABLED` and the
     app shows "Your gym has not enabled the mobile app yet".
   - returns the bearer `token` in the body and the `gym` summary:
     name, slug, logoUrl and `palette` (`Tenant.settings.branding.palette`).
3. **Gym theme.** `FormaPalette.fromTenant` is a port of
   `Frontend/src/lib/brandingTheme.js` (same defaults, same "Leap starter" and
   "same as Forma" fallbacks). `TenantTheme.build` maps it to Material:
   primary/secondary/accent → ColorScheme, background → scaffold, text → body text,
   navbar → app bar and bottom bar, icon → icons. Text on colored surfaces picks
   light or dark automatically, so any palette stays readable.
4. Every launch calls `/me`, which re-sends the gym summary, so palette and logo
   changes in gym settings reach the app on next open. The last palette is
   cached so the app opens in the gym's colors immediately.
5. If the platform turns `mobile_app` off for the gym, every app request gets
   `403 MOBILE_APP_NOT_ENABLED` and the app signs the member out with that message.
   The web portal is unaffected.

## Turning the app on for a gym

`mobile_app` is a normal entitlement in `Backend/src/config/featureRegistry.js`
(off by default, `backfill: null`). Super admin can grant it:

- for a whole tenant type / plan (add `mobile_app` to its features), or
- for one gym (`featureOverrides.add`), or
- as a time-boxed feature trial.

## Screens

The bottom-bar tabs depend on the person (member or guest) and the modules the gym
turned on; `shellTabsFor` in `lib/screens/home_shell.dart` is the source of truth.
In short: Home (check-in QR, current package), Shop and Schedule (catalog module),
Coaching, My activity (packages, check-ins, bookings, orders, requests) and Account.
Packages are paid at reception, by InstaPay screenshot, or by card on the gym's
Paymob page. Push notifications go through Firebase (`lib/core/push_service.dart`).

First sign-in with the gym-issued password goes straight to **Change password**
(`mustChangePassword`), like the web portal.

## Run

```bash
flutter pub get
# Android emulator → backend on this machine (default)
flutter run
# Any other API
flutter run --dart-define=API_BASE_URL=https://api.forma-official.com/api
```

Debug Android builds allow plain `http` (for `10.0.2.2:5000`); release builds need https.

## Layout

```
lib/
  config/env.dart              API base URL (--dart-define)
  core/api_client.dart         HTTP + X-Forma-Client header + error codes
  core/session_store.dart      token in secure storage, gym branding cache
  models/                      gym branding, /me profile, attendance
  theme/forma_palette.dart     brandingTheme.js port
  theme/tenant_theme.dart      palette → ThemeData + BrandColors extension
  state/session_controller.dart  sign in/out, refresh, app-disabled handling
  screens/                     login, home shell + 4 tabs, change password
```
