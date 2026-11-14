# Cleany — customer app

Flutter app for Cleany customers in Qatar: booking cleaning and maintenance visits, quotations, bookings, notifications and profile. English and Arabic (RTL). Android + iOS.

The companion app for partner companies and their teams is a separate project: `../cleany-partner` (https://github.com/tamholding/cleany-partner). The two never share code; the partner app copied this app's `lib/core` and app shell.

## Key facts

| | |
|---|---|
| Android package | `com.sayndtech.cleany` (changed from `com.cleany.Cleany`) |
| iOS bundle id | still `com.cleany.Cleany` (not changed yet) |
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
flutter test                         # 447 tests (flutter test -j 2 on an 8 GB machine)
flutter gen-l10n                     # after editing lib/l10n/app_en.arb / app_ar.arb
flutter build appbundle --release    # Play Console upload
```

## Configuration

- `assets/env/*.env`: `API_BASE_URL`, `API_TIMEOUT_MS`, `ENVIRONMENT`, `SAMPLE_DATA`.
- `SAMPLE_DATA=false` (current, all four files, and it stays so in every shipped build): the app talks to the real API. Nothing of the sample (texts, prices, demo cards or codes) may show in API mode; the `Sample*` repositories are for tests.
- Payments: **cash only** for now (owner, 15 Nov), bookings and Shop orders alike (`cashOnlyProvider`); card on site / on delivery, online and pay links stay in the code but aren't offered until the card gateway comes.
- `SAMPLE_DATA=true`: every feature uses its in-memory `Sample*Repository` (the prototype's demo backend), for demos and offline UI work.
- Screens with no backend yet are hidden in API mode (`useApiProvider`, `shopEnabledProvider`). Don't show sample data next to real data.

## Release and signing

- Upload keystore `android/app/cleany-upload.jks`, passwords in `android/key.properties` (alias `upload`).
- Upload certificate SHA-256: `4B:54:68:6C:C6:90:54:DF:48:5B:2E:59:BF:A3:37:C2:A6:AD:49:8C:87:A3:41:D6:96:3D:84:F6:89:32:E7:C5`. It was re-issued with a start date of 1 Nov 2026 because the Mac clock was 11 hours ahead and Play rejected a "not yet valid" certificate.
- Both files were committed (`c873f32`, `bb19818`) and are on GitHub, even though `android/.gitignore` excludes them. Decided 14 Nov: keep them, no Play upload-key reset.
- Release build: R8 minify + resource shrink, `allowBackup=false`, `usesCleartextTraffic=false` (`android/app/build.gradle` is the file Gradle uses; `build.gradle.kts` is unused).
- `google-services.json` has `package_name` edited to `com.sayndtech.cleany`, but Firebase still has the app registered under the old package. Register the new package in Firebase project `cleany-674fe` and replace the file (and `lib/firebase_options.dart`).
- Play Store assets are in `store_assets/google_play/` (4 screenshots 1080×1920, icon 512, feature graphic 1024×500). One screenshot shows test data ("ahmed22").

## Status (12 Nov 2026)

### Done
- Build fixes: Gradle 8.14.3; `font_awesome_flutter` 11 (`FaIconData`); runs on Android emulator and iOS simulator.
- Package rename, signing, release AAB, Play listing (texts, category House & Home, advertising ID: yes, analytics only).
- New design from prototype v1.7 ported (about 51 screens): Home, catalog and search, 6-step booking form, quotations, bookings (Upcoming/Active/Past, detail, reschedule, cancellation request), Shop, profile, support, notifications.
- **API integration** with `app-api.cleany.qa`:
  - Auth: email or mobile login, sign-up + code, sign-in by code, forgot/reset password, change password, logout, token refresh in `AuthInterceptor` (one refresh + retry on `TOKEN_EXPIRED`).
  - App version check at start (forced/optional update sheet), device registration.
  - Catalog, categories, companies, availability, `POST /estimate`.
  - Bookings: create, list, detail, policy, quote accept/decline, site-visit approve/decline, reschedule, cancel request.
  - Notifications (inbox, read, read-all, settings), profile (name, email/phone change with code, delete), support/FAQ, feedback, legal (terms, privacy, accept sheet).
- Verified live only with public GETs (catalog, companies, availability, support, legal, version). Signed-in flows are tested against the schema with mocks (no test account yet).

### Remaining
- **Backend gaps:** see `/Users/mac/StudioProjects/api_rem.md`, section 1 (shared with the backend team). The main blockers are a test account, live availability (every slot shows full), the booking detail and status docs, the booking request schema, online payment, and sign-up taking both email and mobile.
- Hidden until the backend has them: Shop, online payment and receipts, rate visit, support tickets, offers/news feed, booking photos, saved addresses (kept only in memory).
- App side, still to do: forcing `mustChangePassword`, a global maintenance screen, refreshing tokens before they expire, wiring `/app/errors`, `/app/activity` and `/app/usage`.
- Firebase for the new package (push), iOS bundle id/signing/TestFlight.
- Arabic/RTL pass and full regression, then QA builds (Day 10 = 18 Nov in `../Cleany_10_Day_Plan.xlsx`).

## Gotchas

- `CustomColors.champ` is a gradient (`CssLinearGradient`), not a `Color`.
- `AppCard(padding:)` takes a `double`; `Screen` has no bottom-bar slot (put `BottomBar` last in `children`); `showSheet(context, builder: (context, close) => ...)`.
- Every user-facing string needs both English and Arabic in the ARB files; runtime keys go through `strings_lookup.dart` (`context.t('st_$status')`).
- All business time is Qatar time (`Fmt.qatar`, UTC+3).
- The uncommitted working tree mixes the redesign and the API work. Commit before starting anything large.
