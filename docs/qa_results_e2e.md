# Customer app E2E results (20 Nov 2026)

- Build: `new-design` from afd88f2 to b7619b4, release APK (`android-arm64`, `main_prod`), emulator-5556 (Medium_Phone, 1080x2400), uninstall + install (first launch). Live API `app-api.cleany.qa`, the test customer.
- `flutter analyze`: 0 errors, 0 warnings. `flutter test -j 2`: all green (715).
- Live writes: `docs/e2e-writes.md`.
- Host note: the Mac ran at load 15-23 (a second simulator, Android Studio); one ANR (key dispatch timeout) happened while typing on the support request. Not reproducible after reinstall; counted as environment.

| Scenario | Result | Notes |
|---|---|---|
| Welcome (EN/AR switch, no Skip, Create account / Sign in / guest) | PASS | |
| Sign-up up to the code screen, duplicate mobile | PASS | Exactly one toast with the server's message; no code screen. |
| Forgot password (mobile only) | PASS | Code sent, code screen shown (not completed). |
| Sign-in, wrong password | PASS | One toast, same text as the box. |
| Sign-in, correct | PASS→FIXED | The Home hero flashed the guest pill ("Sign in…") for a moment after signing in. Fixed 393512f. |
| Home: category photo tiles, Cleany placeholder + fade | PASS | Photos from `/catalog` (`photo.medium`, `photoPosition`); placeholder until the picture lands. |
| Home: "Cleaning and maintenance" slideshow | FAIL→FIXED | Cleany's featured services (Regular home cleaning, Full home deep cleaning) were empty brown cards: the type has `photo: null` but its `featured` entry has a photo. Fixed 85b81aa. |
| Home: company cards corners | PASS | Rounded top corners, no grey wedges. |
| Home: next-visit deck (swipe, dots, "1 of 2") | PASS (2 visits live) | Swipe forward and loop, dots follow, counter right; also with system animations off (test added). |
| Home: next-visit card duration | FAIL→FIXED | 2.5 h showed "3 hours"; the Cleany quotation (no hours from the API) showed "1 hour". Fixed 15377c1. |
| Home: "Choose your location" sheet (3 addresses, ⋮ Edit / Set as default / Delete, Show all, Add new) | PASS | With a 3rd address added. No-address auto-open: logic covered by `location_sheet_test` (only after a good, empty read; never offline/loading/sample). |
| Address add / edit / delete | PASS | Added QAVilla (map pin, Msheireb), renamed, deleted from Saved addresses. Note: the first Remove tap did nothing visible once (ANR period); second worked. |
| Shop: products, cart, free-delivery bar | PASS | Bar uses `settings.freeOver` 150, fee 10. |
| Shop checkout days/slots vs `/shop/delivery` | PASS | Fri 20: 10-2 closed ("friday"), 2-6 and 6-9 open; matches. |
| Shop order + tracker bar | PASS | CS-2026-0159 placed; bar above tabs on Home and Shop; Track opens tracking; cancelled → bar hidden. |
| Booking, residential (Sidra) to Review | PASS | Step 3 saved-address card + Change; days/windows = `/availability` (Sat 21: M/A open, E no team; Sun 22: M −10 %, A, E); Review lines = `/estimate` (92.50 + 30 − 9.25 = 113.25). Submitted CLN-40102. |
| Step 3 Change → pick another address | FAIL→FIXED | Picking Office for one booking changed the account's default (Home location) to Office. Fixed 91a3712 (default restored on the account). |
| Booking, AC quotation (Cleany) | PASS | "Free inspection"; Sun 22 afternoon/evening as `/availability`, morning no team. Submitted CLN-40103. |
| Booking detail (company, cancel line from `/policy`, reschedule) | PASS | Cancel line "Accepted before Sat 21 Nov, 8:00 AM: no fee" = `/policy` freeUntil 05:00Z. Reschedule opens (not saved). |
| Cancellation request (Sidra) | PASS | Reasons = `/policy.reasons`; sent; button "Request sent", reschedule note shown. |
| Receipt (quotation) | FAIL→FIXED | Service line showed "QAR 0.00" (API sent no amount). Fixed 15377c1. |
| Profile: details (contacts locked), addresses, notifications settings, payments | PASS | |
| Language EN↔AR | PASS | RTL tabs, Home, Profile, Shop, Search. |
| Help: FAQs, contact (from `/support`), new request + reply, feedback (opened only) | PASS | SR-1003 created, reply shown. |
| Notifications inbox: tap one → only it read | PASS | 112 → 111; only "Order placed" read; opened the order. |
| Update sheets (logic) | PASS | Live min 1.0.4 / latest 1.0.6; app 1.0.6 → none; checked live with X-App-Version 1.0.5 → optional, 1.0.3 → required. |
| Offline on every tab, recovery | PASS (one fix) | Home/Bookings/Shop/Profile keep cached data or show "No internet connection" + Retry; recover when back online. |
| Home location pill after a fresh start | FAIL→FIXED | While the first address read was on its way (about 10 s on the loaded host) the pill said "Add a new address" to a customer with 2 addresses. Fixed 16a7db0. |
| Home location pill area name (AR, slow start) | FAIL→FIXED | Showed the raw key "the_pearl" until the booking form loaded. Now the API's `area.name`. Fixed a20b328. |
| Search with no popular searches (offline, and live today) | FAIL→FIXED | An empty "Popular searches" heading. Fixed b7619b4. |
| Error toasts: offline add-to-cart | PASS | One toast "No internet connection". |
| 360 dp + font 1.3 (AR) | PASS | Home, Search, Shop; no overflow. Step 3 paired fields at 1.3 covered by `property_step_address_test`. |
| Data rule | PASS after fixes | Nothing seen that the API didn't send, apart from brand content. |

## Bugs fixed
1. 85b81aa Home slideshow: featured Cleany services had no picture.
2. 393512f Guest pill flashed after sign-in.
3. 91a3712 Booking step 3 Change changed the account's default address.
4. 15377c1 Visit length rounded (2.5 → 3) / invented (1 h) on Home; QAR 0.00 on quotation receipt lines.
5. b7619b4 Empty "Popular searches" heading.
6. 16a7db0 Home pill said "Add a new address" while addresses were loading.
7. a20b328 Home pill showed the raw area key (the_pearl).

## Left open
- CLN-40103 (Cleany quotation): no cancel path for the customer; Cleany admin to close. CLN-40102: cancellation request awaits Sidra. SR-1003: support to close.
- `/search/home` returns no trending/popular searches (backend data).
