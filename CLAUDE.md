# Cleany — customer app

Flutter app for Cleany customers in Qatar: booking cleaning and maintenance visits, quotations, bookings, notifications and profile. English and Arabic (RTL). Android + iOS.

The companion app for partner companies and their teams is a separate project: `../cleany-partner` (https://github.com/tamholding/cleany-partner). The two never share code; the partner app copied this app's `lib/core` and app shell.

## Key facts

| | |
|---|---|
| Android package | `com.sayndtech.cleany` (changed from `com.cleany.Cleany`) |
| iOS bundle id | `com.sayndtech.cleany` (Firebase project `cleany-ea0f7`, same as Android) |
| Firebase | project `cleany-ea0f7`: `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` (owner, 15 Nov); iOS push entitlement + background mode |
| Backend | `https://app-api.cleany.qa/api/v1` · Swagger `https://app-api.cleany.qa/api/docs` · spec saved in `docs/api/app-api.openapi.json` |
| Design source | Web prototype v1.7 (`~/Downloads/cleany-app-v1.7`, README describes every flow and rule) |
| Flutter | 3.50.0, Dart 3.14; Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20 (Flutter 3.50 needs Gradle ≥ 9.3.1, AGP ≥ 9.1.1). `android.newDsl=false` and `android.builtInKotlin=false` keep the old DSL and the `kotlin-android` plugin for now |
| Git remote | `https://github.com/tamholding/cleany-mobile.git` |

Read `ARCHITECTURE.md` for folders, networking, Riverpod, the UI kit, routes and sample data. It is the reference for code style.

## Commands

```bash
flutter run                          # assets/env/default.env
flutter run -t lib/main_prod.dart    # or main_dev / main_staging
flutter analyze                      # 0 errors, 0 warnings (Flutter 3.50 deprecation infos only)
flutter test                         # 633 tests (flutter test -j 2 on an 8 GB machine)
flutter gen-l10n                     # after editing lib/l10n/app_en.arb / app_ar.arb
flutter build appbundle --release --split-debug-info=build/symbols   # Play Console upload (smaller app; keep build/symbols for Crashlytics)
```

## Configuration

- `assets/env/*.env`: `API_BASE_URL`, `API_TIMEOUT_MS`, `ENVIRONMENT`, `SAMPLE_DATA`.
- `SAMPLE_DATA=false` (current, all four files, and it stays so in every shipped build): the app talks to the real API. Nothing of the sample (texts, prices, demo cards or codes) may show in API mode; the `Sample*` repositories are for tests.
- Payments: **cash only** for now (owner, 15 Nov), bookings and Shop orders alike (`cashOnlyProvider`); card on site / on delivery, online and pay links stay in the code but aren't offered until the card gateway comes.
- `SAMPLE_DATA=true`: every feature uses its in-memory `Sample*Repository` (the prototype's demo backend), for demos and offline UI work.
- Screens with no backend yet are hidden in API mode (`useApiProvider`, `shopEnabledProvider`). Don't show sample data next to real data.
- **API only (owner, 15 Nov):** no business value of the app's own on the API path. The catalogue and the booking form are built from `GET /catalog?include=types,providers` + `GET /booking/form` (`BK.useServerKit`); rules, limits, reasons, tags and names come from `/catalog` `booking.*`, `/app/config` `values`/`defaults`, `/support`. What the API has no field for is hidden (a C-item in `docs/backend.md`), never invented. Spec-only limits live in `BookingLimits` / `AddressLimits`. `test/architecture/no_sample_on_api_path_test.dart` fails if an API repository or a screen imports a sample module; sample data lives in `data/sample/`. Full list: `docs/hardcoded-audit.md`.

## Release and signing

- Upload keystore `android/app/cleany-upload.jks`, passwords in `android/key.properties` (alias `upload`).
- Upload certificate SHA-256: `4B:54:68:6C:C6:90:54:DF:48:5B:2E:59:BF:A3:37:C2:A6:AD:49:8C:87:A3:41:D6:96:3D:84:F6:89:32:E7:C5`. It was re-issued with a start date of 1 Nov 2026 because the Mac clock was 11 hours ahead and Play rejected a "not yet valid" certificate.
- Both files were committed (`c873f32`, `bb19818`) and are on GitHub, even though `android/.gitignore` excludes them. Decided 14 Nov: keep them, no Play upload-key reset.
- Version: `1.0.5+2` (15 Nov; `1.0.4+1` was the first Play upload). Bump both for every upload.
- Release build: R8 minify + resource shrink (rules in `android/app/proguard-rules.pro`), `allowBackup=false`, `usesCleartextTraffic=false`, no debug banner, release logs one line per call (no headers or bodies), Crashlytics on in release (`android/app/build.gradle` is the file Gradle uses; `build.gradle.kts` is unused).
- Permissions: internet, location (the address map), notifications (`POST_NOTIFICATIONS`, asked once after Welcome: `core/services/notification_prompt.dart`); media permissions are removed (the photo picker needs none). iOS usage strings in `Info.plist` and `en.lproj` / `ar.lproj/InfoPlist.strings` (camera, photos, microphone for video, location).
- Native splash `#19130F` on both platforms (Android 12+: `values-v31` / `values-night-v31` `windowSplashScreenBackground`); the partner app matches it.
- `google-services.json` has `package_name` edited to `com.sayndtech.cleany`, but Firebase still has the app registered under the old package. Register the new package in Firebase project `cleany-674fe` and replace the file (and `lib/firebase_options.dart`).
- Store assets: `store_assets/icon-1024.png` and `store_assets/google_play/icon-512.png` (new icon, 15 Nov). The Play screenshots and feature graphic aren't in the repo.

## Status (15 Nov 2026)

### Done
- Build fixes: Gradle 8.14.3; `font_awesome_flutter` 11 (`FaIconData`); runs on Android emulator and iOS simulator.
- Package rename, signing, release AAB, Play listing (texts, category House & Home, advertising ID: yes, analytics only).
- New design from prototype v1.7 ported (about 51 screens): Home, catalog and search, 6-step booking form, quotations, bookings (Upcoming/Active/Past, detail, reschedule, cancellation request), Shop, profile, support, notifications.
- **API integration** with `app-api.cleany.qa`:
  - Auth: sign-in by **mobile number only** (no email), sign-up + SMS code (email confirmed later), forgot/reset password by mobile, change password, logout, token refresh in `AuthInterceptor` (one refresh + retry on `TOKEN_EXPIRED`). Signing in is the Terms/Privacy acceptance (no sheet after it).
  - App version check at start (forced/optional update sheet), device registration.
  - Catalog, categories, companies, availability, `POST /estimate`.
  - Bookings: create, list, detail, policy, quote accept/decline, site-visit approve/decline, reschedule, cancel request.
  - Notifications (inbox, read, read-all, settings), profile (name, email/phone change with code, delete), support/FAQ, feedback, legal (terms, privacy, accept sheet).
- The test customer (`demo@cleany.qa`) signs in live; the tester checks every build on the emulator.

### Remaining
- **Backend gaps:** `docs/backend.md` (kept in sync with `/Users/mac/StudioProjects/backend.md`), C-items up to C124. Hidden until the API has them: photos of types and services (C37), family lines (C108), service summaries and what's included (C109), the confirmation note (C110), access/request suggestions (C111), support phone/WhatsApp/hours/address (C117).
- Online payment (card gateway) is off: cash only.
- The map pin's area still uses the app's 12 boxes (`booking_areas.dart`) until `/areas` sends `bounds` (C116).
- App side, still to do: forcing `mustChangePassword`, a global maintenance screen, refreshing tokens before they expire, wiring `/app/errors`, `/app/activity` and `/app/usage`.
- Firebase for the new package (push), iOS bundle id/signing/TestFlight.
- Arabic/RTL pass and full regression, then QA builds (Day 10 = 18 Nov in `../Cleany_10_Day_Plan.xlsx`).

## Gotchas

- `CustomColors.champ` is a gradient (`CssLinearGradient`), not a `Color`.
- `AppCard(padding:)` takes a `double`; `Screen` has no bottom-bar slot (put `BottomBar` last in `children`); `showSheet(context, builder: (context, close) => ...)`.
- Every user-facing string needs both English and Arabic in the ARB files; runtime keys go through `strings_lookup.dart` (`context.t('st_$status')`).
- All business time is Qatar time (`Fmt.qatar`, UTC+3).
- Fields close the keyboard on a tap outside when the finger lifts (`onTapUpOutside`); never add an app-wide tap-to-dismiss handler (it closed the keyboard right after it opened).
