# Release Forma Member to the App Store (from a Mac)

| | |
|---|---|
| App | Forma Member, version in `pubspec.yaml` (`1.0.0+1` = version 1.0.0, build 1) |
| Bundle IDs | `com.forma.formaMember` and the widget, `com.forma.formaMember.widget` |
| App Group | `group.com.forma.formaMember` (app and widget) |
| Capabilities | App: Push Notifications, HealthKit, App Groups. Widget: App Groups |
| Flutter | 3.47.9 stable, the version our GitHub build uses |
| Xcode | 26 or newer (Apple requires the iOS 26 SDK for uploads) |
| CocoaPods | Required (`brew install cocoapods`): the `video_compress` plugin needs it. Flutter creates `ios/Podfile` on the first build; commit it |

## 1. One-time setup

1. Clone the repo and run `flutter pub get`, then
   `flutter build ios --config-only --release --dart-define=APP_ENV=prod` so Xcode has its settings.
2. Open `ios/Runner.xcworkspace`. Under Signing & Capabilities, choose the paid team for **both** targets,
   `Runner` and `FormaWidget`, with automatic signing on. Commit that change so the next release has it.
   If Xcode says a bundle ID is not available, stop and tell us: changing it also means a new Firebase iOS app.
3. In App Store Connect, create the app: iOS, bundle ID `com.forma.formaMember`.
4. Push notifications: in the Apple Developer account create an APNs key (.p8). Upload it in Firebase, project
   `forma-app-member` > Project settings > Cloud Messaging > the iOS app, with its Key ID and the Team ID.
   Apple lets you download the key only once. Keep it safe and never commit it.

## 2. Build and upload

```bash
flutter build ipa --release --dart-define=APP_ENV=prod
```

**Never leave out `APP_ENV=prod`.** Without it the app looks for a server on the phone itself (`localhost`) and
nobody can sign in. Do not start with Product > Archive in Xcode: it reuses the settings of the last Flutter build.

Upload `build/ios/ipa/*.ipa` with the Transporter app, or open `build/ios/archive/Runner.xcarchive` in Xcode and
choose Distribute App.

Every upload needs a new build number: `1.0.0+1`, then `1.0.0+2`, and so on.

## 3. Test with TestFlight on a real iPhone

These have not been tested with App Store signing:

- [ ] Sign in, sign out, change password
- [ ] A push notification arrives with the app closed
- [ ] Home screen and Lock Screen widgets show the member's data, and tapping one opens the right page
- [ ] My health: connect, see numbers, Disconnect and delete
- [ ] Camera (class QR), photo upload, form clip video, add to calendar
- [ ] Arabic, and an iPad (the app supports iPad, so Apple may review it on one)

## 4. Store page

- Privacy policy: https://www.forma-official.com/privacy
- Text, links and screenshots are ready in `app-store/LISTING.md`.
- Encryption is already answered in `Info.plist` (no non-exempt encryption).

### App Privacy answers (draft, the app owner confirms)

Tracking: **No**. Everything is for App Functionality.

| Data | Linked to the member | Why it is there |
|---|---|---|
| Name, phone number | Yes | Profile |
| Health, Fitness | Yes | My health, body measurements, InBody, workouts |
| Photos or Videos, Audio | Yes | Payment proof, profile picture, form clips with sound |
| Purchase History | Yes | Packages and orders |
| Other User Content | Yes | Requests and notes to the gym |
| User ID, Device ID | Yes | Sign-in, push notifications |
| Crash Data, Performance Data | No | Sentry |

Checked against the code on 22 December 2026. Not collected: location, contacts, browsing history, advertising data.
Calendar events stay on the phone. Card details are typed on Geidea's own page and never reach Forma, so Payment Info
is not declared.

Deploy the website before submitting: the policy text about Sentry and the support page are new.

### App Review notes

Two demo sign-ins exist, a main one and a spare; the app owner sends them privately. Enter the main one only in App
Store Connect, never in this repo. Before submitting:

- [ ] Both sign-ins open the app without asking for a new password
- [ ] The spare is ready: the reviewer may test Delete account, which ends the main one
- [ ] The demo gym's data is current: member bookings end on 28 December 2026, the timetable in early February 2027

Suggested note:

> Forma Member is for members of gyms that use Forma. The gym issues the sign-in; the app does not create accounts.
> Packages, classes and sessions are real-world services used at the gym, so they are paid at reception, by bank
> transfer (InstaPay) or by card, not with In-App Purchase. Apple Health is optional and read-only: Account >
> My health. To delete an account: Account > Delete account.

## 5. Submit

Attach the tested build to the version and choose **Manually release this version**, so we pick the launch time.
Keep the live server up and the demo sign-in working until the review ends.
