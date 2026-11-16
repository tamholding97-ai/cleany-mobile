# Cleany customer app: QA results, part B (on device)

**Plan:** `docs/qa_test.md` (16 Nov 2026), sections 1, 2, 4, 5 and the on-device part of 3.
**Build:** `a83c589` (new-design, includes 8133a06), `flutter build apk --release --target-platform android-arm64 -t lib/main_prod.dart`, uninstalled and installed fresh (first launch).
**Device:** Android emulator `emulator-5556`, 1080×2400, 420 dpi; small-screen pass at 480 dpi (360 dp) + font scale 1.3, restored after.
**Account:** demo customer +974 5512 3456. **API:** `https://app-api.cleany.qa/api/v1` (replies read with curl for comparison; token deleted afterwards).
**Checks:** `flutter analyze`: 0 errors, 0 warnings (deprecation infos only). `flutter test -j 2`: **559 passed**, 0 failed (emulator idle).
**Screenshots:** `/private/tmp/claude-501/-Users-mac-StudioProjects-cleany-mobile/a5b5ca65-f393-4ccb-b00c-0bf9774e0a9e/scratchpad/qa-B/` (`small_*.png` = scaled copies).
**Language:** English first, then the key screens in Arabic (S-05, S-07, S-06, S-10, B-01…B-09, K-01, K-02, K-05, P-01, P-05, P-06, P-10, R-01, R-09, R-11…R-16).

---

## 1. Checks on every screen

| ID | Check | Expected | Result |
|---|---|---|---|
| G1 | Data source | Everything from the API | FAIL (#19): all checked values matched the API (catalog, prices, `/estimate`, availability, quotes, receipts, payments, support, shop, notifications, updates, company stats), except the "Good to know" line "A free inspection, then a quotation", which no API field backs |
| G2 | Loading | Placeholders shaped like content; button loaders; no double taps | FAIL (#2): skeletons and button loaders everywhere; but step 4 says "No team is free in the next 30 days" while availability is still loading |
| G3 | Pull to refresh | Data screens, not forms | PASS |
| G4 | Empty state | Helpful text | PASS (search "no results", shop search, empty cart text) |
| G5 | Errors | Plain words, under fields, Retry | PASS |
| G6 | Offline | "No internet connection" + Retry, recovers | FAIL (#3): Home/Bookings/Search/Shop/Payments OK (Retry, recovers by itself); submits offline show "Something went wrong" (below the fold) instead of the offline message. Input is kept |
| G7 | Session | Still signed in after kill, same language | PASS |
| G8 | Keyboard | Caret, Next, tap outside, first tap works | PASS |
| G9 | Fields | Required `*`, limits, errors clear | FAIL (#4, #5, #6) |
| G10 | Arabic | Mirrored, Arabic texts, punctuation | FAIL (#16, #17), low: layout fully mirrored and translated; English free text and addresses break bidi order |
| G11 | 360 dp + 1.3 | No overflow / no broken words | FAIL (#13), low: two labels cut with "…"; no overflow boxes |
| G12 | Look | Matches design | PASS |
| G13 | Money | Cash only, QAR, lines add up | PASS (review = `/estimate` to the cent in 4 cases; receipts and Payments sum correctly; no card wording) |
| G14 | Time | Qatar time, Today/Tomorrow, 12-hour | FAIL (#18), low: company hours shown as "08:00–20:00" |
| G15 | Stability | No crash, nothing in logcat | PASS (no app errors; only geolocator info lines) |

## 2. Every screen

### 2.1 Start and account

| ID | Screen | Result |
|---|---|---|
| S-01 | Splash | PASS (dark from first frame, no white flash) |
| S-02 | Notification permission | PASS (asked once on first launch; "Don't allow" not asked again) |
| S-03 | App update sheet | BLOCKED (`/app/version` has no min or latest version; no sheet expected, none shown) |
| S-04 | Welcome | PASS with note (#22): 3 slides, texts, cash wording on slide 3, EN/AR switch; no separate "Skip" (Sign in, Create account and Guest are always on screen) |
| S-05 | Sign in (EN + AR) | PASS (letters blocked, 8 digits, bad prefix flagged, empty and wrong-password errors, consent line with links, no terms sheet after sign-in) |
| S-06 | Forgot password (AR) | PASS (unknown number gets the same neutral answer; 6 code boxes). Resend timer not checked |
| S-07 | Sign up (AR) | PASS (empty errors under each field; duplicate mobile error from the server under the mobile field; no account created) |
| S-08 | Verify code | BLOCKED (wrong-code test refused by the session's permission rules; no test inbox) |
| S-09 | Terms / Privacy | PASS (links open `url` from `/legal/{kind}`: `cleany.qa/en/terms`, `cleany.qa/ar/privacy`). Version-2 sheet not shown, as the account already accepted |

### 2.2 Home, catalogue, search

| ID | Screen | Result |
|---|---|---|
| S-10 | Home (EN + AR) | PASS (greeting, default address chip, next visit = CLN-40028 today morning, 11 category tiles, Shop banner because `shop.enabled`, featured services with Cleany prices, partner companies, history with Book again, pull to refresh) |
| S-11 | Free-times pop-up | PASS (not shown after sign-in, and not shown at app start because the customer has upcoming visits and `who = no_upcoming`) |
| S-12 | Address picker | PASS (Home default first, Office, add new) |
| S-13 | Categories | PASS |
| S-14 | Category page (Deep Cleaning) | PASS (3 companies; prices 55/50/51 per hour match `/catalog/deep_cleaning`) |
| S-15 | Service detail | FAIL (#19), low: "Good to know" values (rates, materials, policy hours) match the API, except "free inspection" |
| S-16 | Companies list | PASS |
| S-17 | Company page (Najma, Sidra; EN + AR) | PASS (about, since, badges, stats 4.0 / 2 reviews / 2 jobs / ~20 min, reviews list including the new review) |
| S-18 | Quotation categories | PASS |
| S-19 | Search | PASS (recent and popular match `/search/home`; service "drain", company "sidra", category "pest"; "no results" state). Arabic word not typed (adb can't inject Arabic) |
| S-20 | Offers / updates | PASS (Offers and news tab: three items from `/updates`) |

### 2.3 Booking form (6 steps)

| ID | Step | Result |
|---|---|---|
| B-01 | Start | PASS (from Home, category, company, search, Book again; "Discard your answers?" on Back, EN + AR) |
| B-02 | 1 Contact (EN + AR) | FAIL (#1), low: prefilled, name capped at 100, email at 200, business at 160, field errors shown; mobile not formatted ("55123456") |
| B-03 | 2 Service | PASS (types of the category, several allowed "Up to 4", required check) |
| B-04 | 3 Saved address | PASS (Home shows its own access notes; Office has none and shows none) |
| B-05 | 3 Another address | FAIL (#5): starts empty, map pin, area from pin (Msheireb), location permission prompt; street allows 70 characters, zone stops at 6 |
| B-06 | 3 Answers that stop applying | PASS (Office 300 m² = QAR 600 → Apartment drops the size, QAR 180) |
| B-07 | 4 Schedule (EN + AR) | FAIL (#2): days and windows match `/availability` (Available / Full / No team, Fri "No team", −10 % morning promo); loading frame shows the "no team in 30 days" text |
| B-08 | 5 Extras | PASS (materials rate from the company; "+" → Camera/Gallery, no video; picker limited to 4; "+" hidden at 4/4). Workers question missing = known A-3 |
| B-09 | 6 Review (EN + AR) | PASS (lines and totals equal `/estimate`: 472, 360, 113.25 with morning discount; VAT 0 line; company named; cash only; consent required) |
| B-10 | Sent | PASS (ref shown, 4 photos uploaded and compressed, note names the company) |
| B-11 | Repeat | PASS (next booking starts clean) |
| B-12 | Double tap | PASS (3 bookings submitted with a double tap; one each) |

### 2.4 My bookings

| ID | Screen | Result |
|---|---|---|
| K-01 | Tabs | PASS (10/5/12 then 11, 12, 13 as bookings were added; same as `counts`) |
| K-02 | Detail (EN + AR) | FAIL (#7, #14, #15), low: status, team, address parts, answers and money lines match; small wording and date issues |
| K-03 | Reschedule | PASS (CLN-40039: allowed, new times from availability; CLN-40026: disabled with the reason) |
| K-04 | Cancellation request | PASS (reasons from policy, optional message, free-cancel text, pending card after sending) |
| K-05 | Quotation (EN + AR) | PASS (CLN-40034: materials, labour, VAT 0 %, total 340, valid until; Accept sheet and Decline reasons from `declineReasons`; neither confirmed) |
| K-06 | Site visit card | PASS on CLN-40034 (date, time, technician Rahul Nair, findings); CLN-40029 not opened |
| K-07 | Team photos | PASS (CLN-40011 finish photos) |
| K-08 | Rate a visit | PASS (stars, tags from `reviewTags`, comment capped at 1000, rated CLN-40025) |
| K-09 | Receipt | PASS (CLN-40024; CLN-40011 shows both cash payments 50 + 75) |
| K-10 | Book again | PASS (CLN-40037: services, Sidra, Home, 1 room, 1 bathroom, one-time kept; no "0 m²") |

### 2.5 Cleany Shop

| ID | Screen | Result |
|---|---|---|
| P-01 | Shop home (EN + AR) | PASS |
| P-02 | Shop category (Bathroom Care) | PASS (3 products, prices). Other 5 seen on Home tiles only |
| P-03 | Product | PASS (price, size, "Only 3 left", stepper stops at stock 3, "View cart" after adding) |
| P-04 | Shop search | PASS |
| P-05 | Cart (EN + AR) | PASS (fee 10, free over 150, quantity change, remove) |
| P-06 | Checkout (EN + AR) | PASS (windows from `/shop/delivery`, "next Cleany visit" option from `visit`, cash on delivery only) |
| P-07 | Order placed | PASS (CS-2026-0150, cart empty after) |
| P-08 | Second checkout | PASS (CS-2026-0151 straight after; double tap = one order) |
| P-09 | My Shop orders | PASS |
| P-10 | Tracking (EN + AR) | FAIL (#12), low: steps match `/track`; ETA on CS-2026-0148 is stale |

### 2.6 Profile and support

| ID | Screen | Result |
|---|---|---|
| R-01 | Profile (EN + AR) | PASS |
| R-02 | Personal details | FAIL (#9): name validation OK; mobile and email are locked ("contact support"), no change-with-code flow as the plan describes |
| R-03 | Change password | PASS (weak new password rule, wrong current password error under the field; success not run, to keep the shared password) |
| R-04 | Saved addresses | PASS (add with map and loader, remove with confirm and loader) |
| R-05 | Address form | PASS (street 60, building 20, required street) |
| R-06 | Notification settings | PASS (4 locked "Always on", Announcements toggle saved, checked on the API) |
| R-07 | Payments and receipts | PASS (7 payments from `/payments`, sums per booking) |
| R-08 | Language | PASS (EN ↔ AR whole app, kept after sign-out) |
| R-09 | Delete account (AR) | PASS (button disabled until password and checkbox; not confirmed) |
| R-10 | Sign out | FAIL (#10): no confirmation; back to Welcome, data cleared |
| R-11 | Help centre (EN + AR) | PASS (15 FAQs in 6 groups, search box) |
| R-12 | Contact (EN + AR) | PASS (phone, WhatsApp, email, hours, address equal `/support.contact`) |
| R-13 | New support request (EN + AR) | FAIL (#11), low: types from the API, min 5 message, photos up to 4; booking chip stays selected for non-booking types |
| R-14 | Requests / detail (EN + AR) | PASS (reply sent, labelled "You") |
| R-15 | Feedback (AR) | PASS (min 10 error, capped at 1000; not sent) |
| R-16 | Notifications (EN + AR) | PASS (groups, Shop filter, tap opens the right order and marks it read, Offers and news tab) |
| R-17 | Push tap | PARTIAL: a server push arrived as a banner (CS-2026-0151, Arabic); tap-through not tested |

## 3. Every service (on device: one type per category)

| Category | Type | Form | Availability | Price | Result |
|---|---|---|---|---|---|
| Residential Cleaning | `res_regular` + `res_move` (Sidra) | PASS | PASS | PASS (472 = `/estimate`) | PASS (submitted, CLN-40038) |
| Deep Cleaning | `deep_home` (Najma) | PASS | PASS | PASS (360 = `/estimate`) | PASS (submitted, CLN-40039, cancel requested) |
| Commercial Cleaning | `com_shop` | PASS (size required for commercial) | No team (all 30 days) | PASS (220 = `/estimate`) | BLOCKED at step 4 (backend: no team) |
| Office Cleaning | `off_regular` | PASS | No team | PASS (137.50 = `/estimate`) | BLOCKED at step 4 (no team) |
| Facility Management | `fm_soft` | PASS (required services, contract type, facility type, total area) | No team | Quotation | BLOCKED at step 4 (no team) |
| AC Maintenance | `ac_service` | PASS | PASS (Tue 17 available) | By quotation | PASS (review reached, discarded) |
| Electrical Maintenance | `el_lights` | PASS | No team | Quotation | BLOCKED at step 4 (no team) |
| Plumbing | `pl_block` | PASS (description, started, urgency, photo) | PASS | By quotation | PASS (submitted, CLN-40040) |
| General Repairs | `gr_painting` | PASS (problem places, urgency) | No team | Quotation | BLOCKED at step 4 (no team) |
| Pest Control | `pc_general` | PASS | No team | Quotation | BLOCKED at step 4 (no team) |
| Other Services | `ot_carwash` | PASS | No team | Quotation | BLOCKED at step 4 (no team) |

Every "No team" case shows a clear message ("No team is free in the next 30 days. Pick a date instead." and "No team is free for these services on these days."), and the API agrees: `/availability` returns no free window for these types (the API tester's known backend gap).

## 4. Every booking and order state

| ID | State | Result |
|---|---|---|
| O-01 | Received | PASS (CLN-40038, CLN-40039: "Request received", company confirming; cancellation allowed for partner companies) |
| O-02 | Confirmed | FAIL (#15), low: CLN-40031 exact arrival 1:00 PM (= API 10:00Z); step text still says "choosing" |
| O-03 | Team assigned | PASS (CLN-40026, CLN-40032 team names and initials) |
| O-04 | In progress | FAIL (#14), low: CLN-40026 started 9:05 AM, arrived 9:02 AM; elapsed shown as "17:35 of 3:00" |
| O-05 | Completed | PASS (CLN-40011 photos, collected, receipt; CLN-40025 rated) |
| O-06 | Paid in parts | PASS (CLN-40011 50 + 75 on receipt and in Payments) |
| O-07 | Cash still due | BLOCKED (no such booking) |
| O-08 | Cancellation pending | PASS (CLN-40039 pending card; reschedule explained "after Najma replies") |
| O-09 | Cancellation declined | BLOCKED (none) |
| O-10 | Cancelled | FAIL (#8), low: CLN-40037 shows when and the server's text, not the customer's reason |
| O-11 | Unable | NOT RUN on device (CLN-40015) |
| O-12 | Rescheduled | NOT RUN (only cancelled CLN-40036) |
| O-13 | Quotation requested | PASS (CLN-40040 card "Request received"; notification "Cleany will book a free site visit") |
| O-14 | Site visit booked | NOT RUN (CLN-40029 not opened) |
| O-15 | Inspected | PASS on CLN-40034 visit card (findings; no photos sent) |
| O-16 | Quotation sent | PASS (CLN-40034) |
| O-17 | Quotation accepted | NOT RUN (CLN-40033 untouched) |
| O-18 | Quotation declined | NOT RUN (CLN-40034 kept for the cross-app test) |
| O-19 | Shop placed | PASS (CS-2026-0150, CS-2026-0151) |
| O-20 | Out for delivery | FAIL (#12), low: CS-2026-0148 driver Ana Reyes; stale "about 5 min" |
| O-21 | Delivered | PASS (CS-2026-0144: photos, "Payment due QAR 26.00 in cash", Buy again) |
| O-22 | Cancelled | PASS (CS-2026-0150/0151 "This order was cancelled · Nothing to pay"; no reason sent) |

## 5. Scenarios on every form

Forms covered: sign-in, forgot, sign-up, booking steps 1–6, booking address, saved address, personal details, change password, cancellation, quote decline sheet (opened only), rating, support request, reply, feedback, checkout.

| ID | Scenario | Result |
|---|---|---|
| F-1 | Happy path | PASS (3 bookings, 2 orders, address add/remove, rating, cancellation, support request, reply) |
| F-2 | Empty required fields | PASS (sign-in, sign-up, step 1, step 2, step 4, consent, review stars, support message, feedback, name) |
| F-3 | Invalid format | PASS (letters blocked in mobile, bad prefix, bad email, weak password) |
| F-4 | Too long / out of range | FAIL (#5, #6): name 100, email 200, business 160, review 1000, feedback 1000, saved street 60, building 20 stop typing; booking-step street and size don't |
| F-5 | Server error under the field | PASS (wrong current password; duplicate mobile on sign-up; wrong sign-in password) |
| F-6 | Offline mid-submit | FAIL (#3): input kept and works when back online (no duplicate), but the message is generic and off screen |
| F-7 | Repeat and double tap | PASS (booking ×3, order ×2, review, support request: one write each) |

---

## Results summary

| Area | Pass | Fail | Blocked / not run |
|---|---|---|---|
| 1 Every-screen checks (15) | 8 | 7 | 0 |
| 2 Screens (78) | 62 | 11 | 5 (S-03, S-08 blocked; R-17 partial; S-19 Arabic word and P-02 other categories partly) |
| 3 Services, on device (11 categories) | 4 reached review | 0 | 7 blocked at step 4 (no team, backend) |
| 4 States (22) | 11 | 4 | 7 (O-07, O-09 no data; O-11, O-12, O-14, O-17, O-18 not run) |
| 5 Forms (7) | 5 | 2 | 0 |

Most FAILs are low severity. Nothing crashed, and no sample or demo data showed on any screen.

## Defects found

| # | Severity | Screen / ID | Steps | Expected | Actual | Screenshot | Status |
|---|---|---|---|---|---|---|---|
| 1 | Low | B-02 | Start any booking, step 1 | Mobile formatted "5512 3456" | Raw "55123456" (EN and AR) | `small_k10_1.png`, `small_ar_b0.png` | Open |
| 2 | Medium | B-07 / G2 | Go to step 4; look at the first frame | Loading placeholder | Under "Immediate": "No team is free in the next 30 days. Pick a date instead." until availability loads, then it changes to "Earliest: Today…" | `small_k10_4load.png`, `small_bn_4load.png` | Open |
| 3 | Medium | F-6 / G6 | Airplane mode, tap Confirm booking request (or Place order) | "No internet connection", visible near the button | "Something went wrong. Please try again." shown below the fold, so the screen looks unchanged. Input kept; works after reconnect, no duplicate | `small_f6_3.png`, `small_f6_shop2.png` | Open |
| 4 | Low | B-09 / G9 | Review: tap Confirm without consent, then tick consent | Error clears when fixed | Red border and "Please fill this in" stay after ticking until the next submit | `small_b10_send1.png` | Open |
| 5 | Medium | B-05 / F-4 | Step 3 → Another address; type 70 characters in Street, 12 digits in Zone | Street ≤ 60, zone ≤ 10, building ≤ 20 (plan; `limits.saved_address`) | Street takes 70 (formatter uses POST /bookings `street` 120), zone stops at 6; no "Up to" hint. The Saved addresses form enforces 60/20 correctly | `small_b05_lim.png` | Open (decide which limits apply) |
| 6 | Low | B-05 / G9 | Office → type size 9999999 | Typing stops or "Up to 100000" at once | Accepted; price silently turns to "Quotation"; "Up to 100000" only after Continue | `small_b05_size.png`, `small_b05_cont.png` | Open |
| 7 | Low (backend data) | K-02 | Open CLN-40024 | Completed step dated 7 Nov (`completedAt`) | Timeline shows "Completed 3 Nov" (seed `events[].createdAt` = 3 Nov, `completedAt` = 7 Nov) | `small_d24_1.png` | Backend seed |
| 8 | Low | O-10 | Open CLN-40037 (cancelled) | Who, why (customer's reason), when, company note | Shows when and the server text "Cancelled at the customer's request"; the chosen reason "Booked by mistake" (`cancellation.reason`) isn't shown | `small_d37_1.png` | Open |
| 9 | Low (plan vs app) | R-02 | Profile → Personal details | Email: verified state, send again, code; mobile change with code | Mobile and email locked: "It can't be changed in the app; contact support" | `small_r02.png` | Confirm intended scope |
| 10 | Medium | R-10 | Profile → Sign out | Confirmation first | Signs out at once (`profile_page.dart` `onPressed: onSignOut`, no sheet) | `small_so.png` | Open |
| 11 | Low | R-13 | New request, pick "The app" (`aboutBooking: false`), send | No booking linked | First booking chip stays selected; SR-1002 got linked to CLN-40026 | `small_r13_sent.png` | Open |
| 12 | Low | P-10 / O-20 | Open CS-2026-0148 | ETA from `eta` (now 11 h in the past) | "Ana Reyes is on the way · about 5 min" from the stale `etaMin` | `small_o20.png` | Open |
| 13 | Low | G11 | 360 dp + font 1.3: Home and Shop | No cut words | "YOUR NEXT VI…" on the next-visit card; order ref "CS-202…" on Shop "Your orders" | `small_g11_a.png`, `small_g11_g.png` | Open |
| 14 | Low | O-04 / K-02 | Open CLN-40026 (in progress since yesterday) | Clear elapsed time | "Started at 9:05 AM · 17:35 of 3:00 so far" | `small_g11_e.png` | Open |
| 15 | Low | O-02 | Open CLN-40031 (confirmed) | "Arrival time confirmed: Tue 17 Nov, 1:00 PM" | The step reads "Sidra Cleaning Services is choosing the exact arrival time. · Tue 17 Nov, 1:00 PM" | (dump text) | Open |
| 16 | Low | G10 | Arabic: CLN-40034 findings; Sidra reviews; addresses | English text in Arabic layout keeps its period on the right | ".pressure is low", ".QA B: Joy was on time and thorough"; street names split the Arabic address line | `small_ar_k05b.png`, `small_ar_s17r.png`, `small_ar_k02b.png` | Open |
| 17 | Low | G10 | Arabic step 3 / checkout addresses | Same handling for both saved labels | "Home" shows as "المنزل", "Office" stays English | `small_ar_b04b.png`, `small_ar_p06.png` | Open |
| 18 | Low | G14 | Company page → About (Najma) | 12-hour times | "Every day 08:00–20:00" | `small_s17n_about.png` | Open |
| 19 | Low | G1 / S-15 | Plumbing service → Good to know | Only API facts | "A free inspection, then a quotation": nothing in `/catalog` `booking.policy` says the inspection is free (the server's own notification text says "free site visit") | `small_s15_pl.png` | Confirm or source from API |
| 20 | Low (config) | — | `android/app/src/main/AndroidManifest.xml` | No foreign app links | Two `autoVerify` intent filters for host `Cleany.backteam.com` (leftover) | — | Open |
| 21 | Low (a11y) | B-03 | Service tile selected (tick shown) | `checked=true` for screen readers | uiautomator reports `checked=false, selected=false` | `small_ac2.png` | Open |
| 22 | Low (plan vs app) | S-04 | Welcome slides | A Skip control | None (actions always visible, so nothing blocks) | `m_welcome.png` | Confirm |

Known and not re-raised: A-1 (wrong team size for Cleany `res_move` / `deep_home` availability), A-3 (no "Number of workers" question), 41 of 50 types with no team (backend).

## Live writes log

All times UTC (Qatar = UTC+3).

| Time | Ref | What | Clean-up |
|---|---|---|---|
| 22:53 | CLN-40025 | Review 4★, tags On time + Thorough, "QA B: Joy was on time and thorough." | Kept (rating test) |
| 22:59 | **CLN-40038** | Normal booking, Sidra, `res_regular` + `res_move`, Mon 16 Nov afternoon, QAR 472, 4 photos (Book again from CLN-40037) | **Kept open for cross-app tests** |
| 23:14 | CLN-40039 | Normal booking, Najma, `deep_home`, Wed 18 Nov afternoon, QAR 360 (after an offline attempt; no duplicate) | Cancellation requested 23:15 ("Booked by mistake"); pending Najma's decision |
| 23:20 | **CLN-40040** | Quotation request, Cleany, `pl_block`, Tue 17 Nov evening, 1 photo | **Kept open for cross-app tests** (Cleany bookings can't be cancelled by the customer) |
| 23:23 | CS-2026-0150 | Shop order, Glass Cleaner ×2, QAR 38 | Cancelled 23:24 |
| 23:25 | CS-2026-0151 | Shop order, Toilet Gel ×1, QAR 23 (after an offline attempt; no duplicate) | Cancelled 23:49 |
| 23:30 | address "QA B temp address" | Saved address, Msheireb, zone 3, street "QA B Street", bldg 7 | Removed 23:30 |
| 23:31 | notification settings | Announcements off then on | Restored (on) |
| 23:33 | SR-1002 | Support request "The app": "QA B test request from the QA run, please close it." (linked to CLN-40026 by #11) | Open; needs closing by customer care |
| 23:34 | SR-1002 | Reply "QA B reply: thanks." | — |

No AC quotation was created: Cleany bookings can't be cancelled by the customer, so a second open quotation couldn't be cleaned up. The AC flow was taken to review and discarded. No other writes. CLN-40033 was not touched; CLN-40034 was not accepted or declined. Feedback, password change, account deletion, quote accept/decline and rescheduling were opened but not submitted.

**Refs left open for cross-app tests:** CLN-40038 (normal, Sidra, received), CLN-40040 (quotation, Cleany plumbing, received). CLN-40039 is waiting for Najma to accept the cancellation.
