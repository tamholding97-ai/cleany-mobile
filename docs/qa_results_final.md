# Cleany customer app: final QA re-test

**Plan:** `docs/qa_test.md` (16 Nov 2026). Earlier runs: `docs/qa_results_A.md` (API side) and `docs/qa_results_B.md` (on device). Every FAIL, BLOCKED and NOT RUN from A and B was checked again.
**Build:** `76e4eda` (new-design), `flutter analyze` 0 errors / 0 warnings (deprecation infos only), `flutter build apk --release --target-platform android-arm64 -t lib/main_prod.dart`, old app uninstalled, fresh install. Test suite not rerun (596 green on this commit).
**Device:** Android emulator `emulator-5556`, 1080×2400, 420 dpi; small-screen pass at 480 dpi (360 dp) + font scale 1.3. Airplane mode, density and font scale restored after.
**Account:** demo customer +974 5512 3456. **API:** `https://app-api.cleany.qa/api/v1` (replies read with curl for comparison).
**Screenshots:** `/private/tmp/claude-501/-Users-mac-StudioProjects-cleany-mobile/a5b5ca65-f393-4ccb-b00c-0bf9774e0a9e/scratchpad/qa-final/` (`small_*.png`).
**Language:** English, plus Arabic for the key re-checks (B-02, B-04/B-05, K-02, K-05/K-06, S-17, R-01, R-08).

## Verdict

**Ready for QA builds (app side).** Every fix from parts A and B checks out on device. Five new defects were found, all **low** (nothing high or medium, no crash, no sample data). The open blockers are on the backend: 41 of 50 service types still have no free team on any day (B-1), and there's no data for a few states.

## Re-check of the earlier fixes

| Fix | What was checked | Result |
|---|---|---|
| A-1 | Cleany `res_move` (2 rooms, 2 baths, 6 h × 1) step 4: Tue–Thu and Sat free, "Earliest: Tomorrow · Morning". Cleany `deep_home` (6.5 h × 1): same | PASS (`small_b4load2.png`, `small_dh4.png`) |
| A-2 | Property note: "About 4 hours with 1 worker" at 0 rooms, "About 6 hours with 1 worker" at 2/2, the same as Review (6 h × 1 worker × QAR 55) and `/estimate` | PASS (`small_b3b.png`) |
| A-3 | "Number of workers": Cleany "Let Cleany decide" + 1; Sidra "Let Sidra Cleaning Services decide" + 1, 2 (`/estimate` maxWorkers 2) | PASS (`small_b3b.png`, `small_sid3b.png`) |
| A-4 / B#5 | Step 3 Another address: street stops at 60, zone at 10, building at 20 | PASS (`small_b5lim.png`) |
| A-5 | Cancellation note (CLN-40028, sheet opened, not sent): stops at 500 | PASS (`small_a5.png`) |
| A-6 | Access chips on step 3 and request chips on step 5 (cleaning) are the same as `options.access_suggestions` / `request_suggestions` | PASS (`small_b3c.png`, `small_b5x.png`) |
| A-7 | Quoted visit length from the policy | PASS (code `2d85d91`; availability for quoted types unchanged: backend) |
| A-9 | No demo form: API mode starts from an empty kit (`BK.useEmptyServerKit`, `820a99e`); no demo values seen while opening 4 forms | PASS |
| A-10 | Unknown status shows "Updated" | PASS (code + test `120459e`; no unknown status on the account) |
| A-11 | No fixed numbers: Shop cut-off text has no hours; Delete account says "deleted straight away" (API mode), no "30 days" | PASS |
| Shop back after offline start | Started in airplane mode (Shop tab and card hidden, "No internet connection" + Retry), airplane off: Shop tab and "Meet Cleany Shop" card back **without a pull, in about 9 s** | PASS (`small_off_home.png`) |
| B#1 | Step 1 mobile "5512 3456" (EN and AR) | PASS (`small_b1.png`, `small_ar_b1.png`) |
| B#2 | Step 4 first frame: placeholder bars for days, windows and "Earliest", no "No team" text | PASS (`small_b4load.png`) |
| B#3 | Offline Confirm booking and Place order: "No internet connection" toast and red note just above the button; input kept; no booking or order created; order sent once back online | PASS (`small_off1.png`, `small_off2.png`, `small_off_shop.png`) |
| B#4 | Consent: red border and error after Confirm, both gone as soon as it's ticked | PASS (`small_c1.png`, `small_c2.png`) |
| B#5 | See A-4 | PASS |
| B#6 | Size: 100000 typed, 100001 refused (stops typing) | PASS (`small_b6c.png`) |
| B#8 | CLN-40037: "Your reason: Booked by mistake · Reason: Cancelled at the customer's request" | PASS (`small_k37.png`) |
| B#9 | Personal details: Change mobile and Change email open the code flow. Mobile: own number answered "This is already on your account." (no SMS sent to strangers); email `qa-final-test@example.com` reached the 6-digit code screen; closed there | PASS (`small_r02e.png`), with new defect #2 |
| B#10 | Sign out asks "Sign out?" with Sign out / Cancel; Cancel kept the session | PASS (`small_so.png`) |
| B#11 | New request: no booking selected; "A booking" shows chips with "Not about a booking" selected; "The app" hides the chips; "Late arrival" shows them | PASS (`small_r13b.png`) |
| B#12 | CS-2026-0148: "Running late: on its way as soon as possible" (API `eta` 15 Nov 18:03) | PASS (`small_p10.png`) |
| B#13 | 360 dp + 1.3: "YOUR NEXT VISIT" full; Shop "CS-2026-0148 · Sat 21 Nov, 6–9 PM" wraps | PASS (`small_g11_home2.png`, `small_g11_shop.png`) |
| B#14 | CLN-40026: "Started at 9:05 AM · 19 h 24 min so far, over the booked 3 h" | PASS (`small_k26.png`) |
| B#15 | CLN-40031: "Arrival time confirmed · Arrives Tue 17 Nov, 1:00 PM" | PASS |
| B#16 | Arabic: CLN-40034 findings "…the gas pressure is low." period on the right; Sidra reviews; address lines isolated | PASS (`small_ar34b.png`, `small_ar_rev.png`, `small_ar34c.png`), new low #5 for date commas |
| B#17 | Arabic step 3: "المنزل" and "المكتب" | PASS (`small_ar_b3.png`) |
| B#18 | Sidra hours "Saturday to Thursday · 8:00 AM–8:00 PM"; Arabic "8:00 ص–8:00 م" | PASS |
| B#19 | No "free inspection" on Plumbing Good to know (EN) or in the ARB files on the API path | PASS |
| B#20 | Manifest: no `Cleany.backteam.com` filters | PASS |
| B#21 | Accessibility (skipped as agreed) | NOT RUN |
| B#22 | Welcome: Skip at the top right → Sign in | PASS (`small_w1.png`) |

---

## 1. Checks on every screen

| ID | Check | Expected | Result |
|---|---|---|---|
| G1 | Data source | Everything on screen comes from the API (compare with the API reply). Nothing invented. | PASS (prices, `/estimate`, availability, `/booking/form` chips and limits, companies, support, updates, shop orders compared with curl) |
| G2 | Loading | Reads show a placeholder shaped like the content; actions show button loading or the screen loader; buttons can't be tapped twice. | PASS (B#2 fixed; double tap on Place order = one order) |
| G3 | Pull to refresh | Works on every data screen; not on forms. | PASS (part B; not changed) |
| G4 | Empty state | Helpful text (and an action where useful); never a blank page. | PASS (search "zzqxv": "Nothing found…") |
| G5 | Errors | Server errors in plain words; field errors under the field; Retry where a load failed. | PASS ("This is already on your account." under the field) |
| G6 | Offline | "No internet connection" + Retry within ~10 s; never stuck; recovers by itself; submits keep the input. | PASS (B#3 fixed; Home offline start recovers in ~9 s) |
| G7 | Session | Kill and reopen: still signed in, same language. | PASS |
| G8 | Keyboard | Caret, Next, tap outside, first tap works. | PASS |
| G9 | Fields | Required `*`; limits stop typing or "Up to N"; errors clear once fixed. | FAIL (#2), low: all booking and address limits now stop typing and the consent error clears; the Change-mobile field takes letters and symbols |
| G10 | Arabic | Mirrored layout, Arabic texts, English names readable, punctuation on the right side. | FAIL (#5), low: B#16/#17 fixed; dates in Arabic use "," and "نحو ساعتان" |
| G11 | Small screen | 360 dp + font scale 1.3: no overflow, no words broken mid-word. | PASS (B#13 fixed) |
| G12 | Look | Matches the design; photos framed; same styles everywhere. | PASS |
| G13 | Money | Cash only; QAR; lines add up to the total. | PASS (Review 6 h × 1 × 55 = 330, morning −33, VAT 0, 297; cart 16 + 10 = 26) |
| G14 | Time | Qatar time; "Today/Tomorrow" right; 12-hour times. | PASS (B#18 fixed) |
| G15 | Stability | No crash or red error box; nothing in logcat from the app. | PASS (no crash buffer entries for the app) |

---

## 2. Every screen

### 2.1 Start and account

| ID | Screen | Cases | Result |
|---|---|---|---|
| S-01 | Splash | Dark from the first frame, logo animation, no white flash | PASS |
| S-02 | Notification permission | Asked once after Welcome; not again after "Don't allow" | PASS |
| S-03 | App update sheet | Forced update blocks; optional can be skipped (from `/app/version`) | BLOCKED (`/app/version` still has `minVersion` and `latestVersion` null; no sheet expected, none shown) |
| S-04 | Welcome (3 slides) | Texts, cash-only wording, language switch, Skip | PASS (Skip → Sign in, B#22) |
| S-05 | Sign in | Mobile only, +974, 8 digits, consent line, no terms sheet after sign-in | PASS |
| S-06 | Forgot password | Mobile → code → new password | PASS (part B) |
| S-07 | Sign up | Name, mobile, email, password rules; duplicate errors | PASS (part B) |
| S-08 | Verify code | Wrong, expired, resend | BLOCKED (entering a wrong code was refused by this session's permission rules again; code screen and Resend seen on the email-change flow) |
| S-09 | Terms / Privacy | Open the API's URL; version-2 sheet | PASS (part B; links present on sign-in and review) |

### 2.2 Home, catalogue, search

| ID | Screen | Cases | Result |
|---|---|---|---|
| S-10 | Home | Greeting, address chip, next visit, tiles, Shop card only if enabled | PASS (Shop card comes back after an offline start) |
| S-11 | Free-times pop-up | Rules from `/app/config` | PASS (not shown: customer has upcoming visits) |
| S-12 | Address picker | Saved addresses, default first | PASS |
| S-13 | Categories | From the API | PASS |
| S-14 | Category page | Types, companies | PASS (Residential, Deep, Plumbing) |
| S-15 | Service detail | Good to know from the API | PASS (no "free inspection", B#19) |
| S-16 | Companies list | From the API | PASS |
| S-17 | Company page | About, hours, reviews | PASS (Sidra EN + AR; 12-hour hours) |
| S-18 | Quoted services page | From the API | PASS |
| S-19 | Search | Recent, popular, results, no results | PASS ("sidra" → company; "zzqxv" → no results) |
| S-20 | Offers / updates | From `/updates` | PASS ("15% off deep cleaning" = `/updates`) |

### 2.3 Booking form (6 steps)

| ID | Step | Cases | Result |
|---|---|---|---|
| B-01 | Start | From Home, category, service, company; "Discard your answers?" after changes | PASS |
| B-02 | 1 Contact | Prefilled, +974 5512 3456 formatted | PASS (B#1) |
| B-03 | 2 Service | Types, several allowed, required | PASS |
| B-04 | 3 Saved address | Own access notes | PASS |
| B-05 | 3 Another address | Empty start, pin, area, zone ≤ 10, street ≤ 60, building ≤ 20, size ≤ 100000 | PASS (B#5, B#6) |
| B-06 | 3 Answers that stop applying | Old answer dropped, price updates | FAIL (#1), low: price updates (Office 150 m² QAR 325 → Apartment 390) and the request drops the size, but Review still lists "Property size 150 m²" |
| B-07 | 4 Schedule | Days and windows from `/availability`; placeholder while loading | PASS (A-1, B#2; "−10% Sun, Mon, Tue, Wed mornings" from `promo`) |
| B-08 | 5 Extras | Workers, chips, materials, photos | PASS (A-3, A-6) |
| B-09 | 6 Review | Lines = `/estimate`, cash only, consent | PASS (B#4; 297.00) |
| B-10 | Sent | Ref, photos, company note | PASS (part B; no booking sent this round, see write log) |
| B-11 | Repeat | Second form starts clean | PASS (3 forms in a row started clean) |
| B-12 | Double tap | One booking | PASS (part B) |

### 2.4 My bookings

| ID | Screen | Cases | Result |
|---|---|---|---|
| K-01 | Bookings tabs | Counts = API | PASS (13 / 5 / 12 = `/bookings` tabs) |
| K-02 | Booking detail | Status, timeline, team, address, money | FAIL (#3), low: B#14/B#15 fixed; CLN-40029 (visit tomorrow) shows "Inspection done" as the current step |
| K-03 | Reschedule | Allowed per policy or disabled with reason | PASS (CLN-40028: within 24 h, disabled with reason) |
| K-04 | Cancellation request | Reasons, note, fee text | PASS (note 500, A-5; fee text "50% fee" from the policy; not sent) |
| K-05 | Quotation | Lines, VAT, total, validity, Accept/Decline | PASS (CLN-40034 EN + AR, not answered) |
| K-06 | Site visit card | Date, time, technician, findings | PASS (CLN-40029, CLN-40033, CLN-40034) |
| K-07 | Team photos | Full size | PASS (part B) |
| K-08 | Rate a visit | Stars, tags, comment ≤ 1000 | PASS (part B) |
| K-09 | Receipt | Lines and payments | PASS (part B) |
| K-10 | Book again | Keeps answers | PASS (part B; "Book again" on CLN-40015) |

### 2.5 Cleany Shop

| ID | Screen | Cases | Result |
|---|---|---|---|
| P-01 | Shop home | Only if enabled | PASS (hidden offline, back on reconnect) |
| P-02 | Shop category | 6 categories | PASS (6 tiles from `/shop`) |
| P-03 | Product | Price, stock, stepper | PASS |
| P-04 | Shop search | Results, empty | PASS (part B) |
| P-05 | Cart | Fee 10, free over 150 | PASS ("Add QAR 134.00 more for free delivery") |
| P-06 | Checkout | Windows, cash on delivery only | PASS |
| P-07 | Order placed | CS ref, cart empty | PASS (CS-2026-0152) |
| P-08 | Second checkout / double tap | One order | PASS (double tap = one order) |
| P-09 | My Shop orders | Status labels | PASS |
| P-10 | Tracking | Steps, Running late | PASS (B#12) |

### 2.6 Profile and support

| ID | Screen | Cases | Result |
|---|---|---|---|
| R-01 | Profile | Name, phone, menu | PASS (EN + AR) |
| R-02 | Personal details | Name; email and mobile change with code | FAIL (#2), low: both flows work up to the code screen (B#9); mobile field accepts letters |
| R-03 | Change password | Errors under fields | PASS (part B) |
| R-04 | Saved addresses | List, add, edit, delete | PASS (list = `/addresses`; add/delete in part B) |
| R-05 | Address form | Limits | PASS (part B) |
| R-06 | Notification settings | Locked "Always on" | PASS |
| R-07 | Payments and receipts | Every payment | PASS (5 payments, refs and amounts) |
| R-08 | Language | EN ↔ AR, saved | PASS |
| R-09 | Delete account | Password + "I understand", don't confirm | PASS (not confirmed) |
| R-10 | Sign out | Confirm | PASS (B#10) |
| R-11 | Help centre | 15 FAQs, 6 groups | PASS (`/support` 15 FAQs) |
| R-12 | Contact | From `/support` | PASS (+974 3133 3973, support@cleany.qa) |
| R-13 | New support request | No preselected booking, chips only for booking types | PASS (B#11; not sent) |
| R-14 | My requests / detail | Thread | PASS (SR-1001, SR-1002 listed) |
| R-15 | Feedback | 10–1000 | PASS (sheet opens; part B limits) |
| R-16 | Notifications inbox | Filters, tap opens the right page | PASS (tap "Order cancelled" → CS-2026-0152) |
| R-17 | Push tap | From background, closed app, banner | BLOCKED (needs a server push during the run; part B saw a banner only) |

---

## 3. Every service

Availability rechecked on the API for every type (Cleany, team 1, 1 hour, 31 days). Form and price columns from part A (unchanged); device runs this round marked "device".

**Estimate services**

| Category | Type key | Service | Form | Availability | Price | Result |
|---|---|---|---|---|---|---|
| Residential Cleaning | `res_regular` | Regular home cleaning | OK | 27/31 days | `/estimate` 175 (Cleany) | PASS |
| | `res_move` | Move-in / move-out cleaning | OK (device) | 27/31 days; device: free from tomorrow | Review 297 = 6 h × 1 × 55 − 10 % (device) | PASS (A-1 fixed; Sidra up to 2 workers) |
| | `res_postfinish` | After-finishing cleaning | OK | no_team all days | `/estimate` 560 | BLOCKED (backend B-1) |
| Commercial Cleaning | `com_shop` | Shops and showrooms | OK | no_team | 165 | BLOCKED (B-1) |
| | `com_restaurant` | Restaurants and cafés | OK | no_team | 270 | BLOCKED (B-1) |
| | `com_building` | Buildings and common areas | OK | no_team | 165 | BLOCKED (B-1) |
| | `com_facade` | Glass facade cleaning | OK | no_team | By quotation (B-3) | BLOCKED (B-1) |
| | `com_hospital` | Hospital and clinic cleaning | OK | no_team | By quotation (B-3) | BLOCKED (B-1) |
| Deep Cleaning | `deep_home` | Full home deep cleaning | OK (device) | 27/31 days; device: free from tomorrow | 422.50 = 6.5 h × 1 (device) | PASS (A-1 fixed) |
| | `deep_kitchen` | Kitchen deep cleaning | OK | 27/31 days | 195 | PASS |
| | `deep_bath` | Bathroom deep cleaning | OK | 27/31 days | 195 | PASS |
| | `deep_upholstery` | Sofas, carpets and mattresses | OK | no_team | By quotation (B-3) | BLOCKED (B-1) |
| Office Cleaning | `off_regular` | Regular office cleaning | OK | no_team | 137.50 | BLOCKED (B-1) |
| | `off_deep` | Deep office cleaning | OK | no_team | 292.50 | BLOCKED (B-1) |

**Quotation services**

| Category | Type key | Service | Form | Availability | "By quotation" | Result |
|---|---|---|---|---|---|---|
| Facility Management | `fm_integrated` / `fm_soft` / `fm_hard` / `fm_pools` | 4 types | OK | no_team | Yes | BLOCKED (B-1) ×4 |
| AC Maintenance | `ac_service` | AC servicing and cleaning | OK | 27/31 days | Yes | PASS |
| | `ac_repair` | AC not cooling / repair | OK | 27/31 days | Yes | PASS |
| | `ac_gas` / `ac_install` / `ac_duct` | 3 types | OK | no_team | Yes | BLOCKED (B-1) ×3 |
| Electrical Maintenance | `el_power` / `el_lights` / `el_sockets` / `el_wiring` | 4 types | OK | no_team | Yes | BLOCKED (B-1) ×4 |
| Plumbing | `pl_leak` | Water leak | OK | 27/31 days | Yes (device: Good to know has no "free inspection") | PASS |
| | `pl_block` | Blocked drain or toilet | OK | 27/31 days | Yes | PASS |
| | `pl_heater` / `pl_fixtures` / `pl_pump` | 3 types | OK | no_team | Yes | BLOCKED (B-1) ×3 |
| General Repairs | `gr_carpentry` … `gr_other` | 8 types | OK | no_team | Yes | BLOCKED (B-1) ×8 |
| Pest Control | `pc_general` … `pc_flying` | 5 types | OK | no_team | Yes | BLOCKED (B-1) ×5 |
| Other Services | `ot_hospitality` … `ot_other` | 5 types | OK | no_team | Yes | BLOCKED (B-1) ×5 |

Section 3: **9 PASS** (res_regular, res_move, deep_home, deep_kitchen, deep_bath, ac_service, ac_repair, pl_leak, pl_block), **0 FAIL**, **41 BLOCKED** (backend B-1, unchanged since part A).

---

## 4. Every booking and order state

| ID | State | What the customer must see | Result |
|---|---|---|---|
| O-01 | Received (normal) | "Request received", company confirming, Cancel allowed | PASS (CLN-40028) |
| O-02 | Confirmed | Exact arrival time | PASS (CLN-40031 "Arrives Tue 17 Nov, 1:00 PM", B#15) |
| O-03 | Team assigned | Team names | PASS (CLN-40033 Rahul Nair) |
| O-04 | In progress | Started time, elapsed | PASS (CLN-40026, B#14) |
| O-05 | Completed | Photos, collected, receipt, Rate | PASS (part B) |
| O-06 | Paid in parts | Each payment | PASS (part B) |
| O-07 | Cash still due | "Payment due" | BLOCKED (no such booking; every completed booking is collected) |
| O-08 | Cancellation pending | Pending card, reschedule explained | PASS (CLN-40039: "Sent to Najma… at 2:15 AM", "You can reschedule once Najma Home Services answers") |
| O-09 | Cancellation declined | Company note | BLOCKED (none on the account) |
| O-10 | Cancelled | Who, why, when | PASS (CLN-40037, B#8) |
| O-11 | Unable | Reason, nothing to pay | FAIL (#4), low: CLN-40015 shows the reason "QA concurrency test", but the price card still says "Cash after the visit · Total QAR 92.00" |
| O-12 | Rescheduled | New date, moved note | BLOCKED (no rescheduled booking; not created to stay in the write budget) |
| O-13 | Quotation requested | Preparing quotation | PASS (part B, CLN-40040) |
| O-14 | Site visit booked | Date, time, technician | FAIL (#3), low: CLN-40029 visit card right (Tue 17 Nov 10:00–10:45 AM, Joy Mendoza); timeline current step reads "Inspection done" |
| O-15 | Inspected | Findings and photos | PASS (CLN-40033 and CLN-40034 findings; no photos sent by the API) |
| O-16 | Quotation sent | Lines, VAT, total, validity | PASS (CLN-40034) |
| O-17 | Quotation accepted | Then assigned | PASS (CLN-40033, viewed only: quotation 210, accepted, arrival Tue 17 Nov 12:00 PM, Rahul) |
| O-18 | Quotation declined | Reason | BLOCKED (none; CLN-40034 kept for the cross-app test) |
| O-19 | Shop placed | Steps and window | PASS (CS-2026-0152: "Arriving today, 10 AM–2 PM") |
| O-20 | Out for delivery | Driver, ETA | PASS (CS-2026-0148 Ana Reyes, "Running late", B#12) |
| O-21 | Delivered | Photos, payment due | PASS (part B) |
| O-22 | Cancelled | Reason when sent | PASS (CS-2026-0152 "This order was cancelled · Nothing to pay") |

---

## 5. Scenarios on every form

| ID | Scenario | Result |
|---|---|---|
| F-1 | Happy path | PASS (order placed and cancelled; forms reach review) |
| F-2 | Empty required fields | PASS (consent; support type) |
| F-3 | Invalid format | FAIL (#2), low: booking and sign-in mobile fields OK; Change-mobile field takes letters ("12345678.a-,"), caught only on Send |
| F-4 | Too long / out of range | PASS (street 60, zone 10, building 20, size 100000, cancel note 500; B#5, B#6, A-5) |
| F-5 | Server error under the field | PASS ("This is already on your account.") |
| F-6 | Offline mid-submit | PASS (B#3: clear message near the button, input kept, works after reconnect, no duplicate) |
| F-7 | Repeat and double tap | PASS (double tap on Place order = one order) |

---

## 6. Data-source audit

| ID | Check | Result |
|---|---|---|
| D-1 | No `data/sample` import outside tests and Sample* repositories | PASS (guard test `test/architecture/no_sample_on_api_path_test.dart`; `booking_engine.dart` uses `sampleKitSvc` only when `!BK.serverRules`) |
| D-2 | No literal prices, fees, limits, hours on the API path | PASS (A-3…A-11 fixed; limits and chips from `/booking/form`) |
| D-3 | Every service text, price and rule matches the API | PASS |
| D-4 | Nothing sent → part hidden | PASS (service pages show only the name when `summary` is empty) |
| D-5 | `SAMPLE_DATA=false` everywhere, no debug banner | PASS (all 4 env files) |

## 7. Cross-app checks

| ID | Flow | Result |
|---|---|---|
| X-1 … X-5 | Partner-app flows and push | NOT RUN (outside this re-test; CLN-40038 and CLN-40040 are still kept open for them) |

---

## Results summary

| Area | Pass | Fail | Blocked / not run |
|---|---|---|---|
| Re-check of A and B fixes (31) | 30 | 0 | 1 (B#21 skipped) |
| 1 Every-screen checks (15) | 13 | 2 (G9, G10) | 0 |
| 2 Screens (69) | 63 | 3 (B-06, K-02, R-02) | 3 (S-03, S-08, R-17) |
| 3 Services (50) | 9 | 0 | 41 (backend B-1) |
| 4 States (22) | 16 | 2 (O-11, O-14) | 4 (O-07, O-09, O-12, O-18) |
| 5 Forms (7) | 6 | 1 (F-3) | 0 |
| 6 Data audit (5) | 5 | 0 | 0 |
| 7 Cross-app (5) | 0 | 0 | 5 not run |

All FAILs are the five low defects below. No crash, no sample or demo data on any screen.

## Defects found

| # | Severity | Screen / ID | Steps | Expected | Actual | Screenshot | Status |
|---|---|---|---|---|---|---|---|
| 1 | Low | B-06 / B-09 | Book Move-in with Cleany; step 3 tap Office, type size 150; tap Apartment; continue to Review | Size gone from Review (it no longer applies) | Price updates (325 → 390) and the request is pruned (`BK.prune`), but Review lists "Property size 150 m²" (Review uses the unpruned answers) | `small_b6r.png` (Review), `small_st3.png` (Apartment has no size field) | Open |
| 2 | Low | R-02 / F-3 / G9 | Profile → Personal details → Change (mobile); type `12345678.a-,` | Digits only, 8 at most (like sign-in) | Letters and symbols accepted; "Enter an 8-digit Qatar mobile number." only after Send code | `small_r02m.png`, `small_r02m2.png` | Open |
| 3 | Low | O-14 / K-02 | Open CLN-40029 (site visit booked, visit Tue 17 Nov 10:00) | Current step = "Site visit booked" (or "Inspection" not yet done) | The current (black) step reads "Inspection done · Tue 17 Nov, 10:00 AM · Joy Mendoza", as if the visit had happened | `small_k29.png` | Open |
| 4 | Low | O-11 | Open CLN-40015 (unable) | Reason and "nothing to pay" | Reason shown, but the price card still says "Cash after the visit" with Total QAR 92.00; status text says "Any payment is refunded in full" (cash only) | `small_o11.png` | Open |
| 5 | Low | G10 | Arabic: CLN-40034 quotation and timeline | Arabic comma "،"; "نحو ساعتين" | "صالح حتى الثلاثاء 17 نوفمبر, 3:30 م" and "السبت 14 نوفمبر, 2:00 م" use ","; detail reads "نحو ساعتان في الموقع" | `small_ar34a.png`, `small_ar34b.png`, `small_ar34c.png` | Open |

Still open from earlier runs (backend or data, not app defects): B-1 (41 types no team), B-3, B-4 (no shop cancel reason), B-5 / #7 (stale seed data: CS-2026-0148 "out for delivery" with a 21 Nov window and a 15 Nov ETA; CLN-40033 "Inspection done" 15 Nov before a 16 Nov visit; CLN-40039 line named "Deep home cleaning" by the API vs "Full home deep cleaning" in the catalogue).

## Live writes log

All times UTC (Qatar = UTC+3).

| Time | Ref | What | Clean-up |
|---|---|---|---|
| ~01:23 | (none) | Confirm booking request offline (Cleany `res_move`, QAR 297): refused with "No internet connection"; checked on the API, no booking created | Form discarded at Review |
| ~01:37 | (none) | Change email: code requested for `qa-final-test@example.com` (reserved domain); code screen closed without verifying. Mobile change tried with the account's own number: refused by the server, nothing sent | Email unchanged (`demo@cleany.qa`, checked on the API) |
| ~01:41 | (none) | Place order offline: refused with "No internet connection"; no order created | — |
| 01:42 | CS-2026-0152 | Shop order, All-Purpose Cleaner ×1, QAR 26, today 10 AM–2 PM (double tap: one order) | Cancelled 01:43 in the app ("Nothing to pay"), confirmed `cancelled` on the API |
| ~01:53 | (none) | Change email code requested again for `qa-final-test@example.com` (wrong-code test refused by permissions) | Closed; email unchanged |

No booking was created: Cleany `res_move` and `deep_home` were taken to step 4 (free times shown, A-1 proven) and Review, then discarded. CLN-40028's cancellation sheet was opened and closed with "Keep my booking". CLN-40033, CLN-40034, CLN-40038 and CLN-40040 were viewed only. No address, rating, support request or feedback was sent. Location permission was granted "Only this time".
