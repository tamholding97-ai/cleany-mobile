# Cleany customer app — QA results, Part A (API side, no emulator)

**Run:** 16 Nov 2026, tester A, live API `https://app-api.cleany.qa/api/v1`, demo customer account, branch `new-design` @ `8133a06`. Covers section 3 (every service), section 4 (states, API side) and section 6 (data audit). Sections 1, 2, 5, 7 are part B (device).

**For:** testers (people and test agents) · **App:** Cleany customer app (`com.sayndtech.cleany`) · **Version of this plan:** 16 Nov 2026

This plan covers **every screen, every service, every booking and order state, and every form** of the customer app. Run it on a **release build** against the **live API** (`https://app-api.cleany.qa/api/v1`), in **English and Arabic**.

## How to run

- Build: `flutter build apk --release --target-platform android-arm64 -t lib/main_prod.dart`, uninstall the old app, install. Run `flutter analyze` (0 errors, 0 warnings) and `flutter test -j 2` (all green) with the emulator idle.
- Test account: the demo customer `+974 5512 3456` (password from the team; never write it in reports).
- Fill the **Result** column: `PASS`, `FAIL (#defect)`, or `BLOCKED (reason)`. Add a screenshot name for every FAIL.
- Every live write (booking, order, address, review, request) goes in the **Live writes log** at the end, with its ref and how it was cleaned up.
- **Write budget per run:** up to 4 bookings (2 normal services, 2 quotation services), 3 Shop orders, 1 address, 1 support request, ratings on completed visits. Cancel what you create unless it's needed for a cross-app test.

### The data rule (check on every screen)

Every text, price, fee, limit, time, list and photo must come from the API. **No sample, demo, mock or built-in data** may show: no invented names, prices, photos, reviews, FAQs, phone numbers or service descriptions. When the API sends nothing, the app hides the part or shows neutral wording. Any value on screen that the API didn't send is a **FAIL** (record the screen, the value and which API call should provide it).

---

## 1. Checks on every screen

| ID | Check | Expected | Result |
|---|---|---|---|
| G1 | Data source | Everything on screen comes from the API (compare with the API reply). Nothing invented. | |
| G2 | Loading | Reads show a placeholder shaped like the content; actions show button loading or the screen loader; buttons can't be tapped twice. | |
| G3 | Pull to refresh | Works on every data screen; not on forms. | |
| G4 | Empty state | Helpful text (and an action where useful); never a blank page. | |
| G5 | Errors | Server errors in plain words; field errors under the field; Retry where a load failed. | |
| G6 | Offline | Airplane mode: "No internet connection" + Retry within ~10 s; never stuck on a placeholder or blank; recovers by itself when back online; submits keep the input. | |
| G7 | Session | Kill and reopen: still signed in, same language; expired token refreshes silently. | |
| G8 | Keyboard | First tap opens it with a caret; Next moves to the next field; tap outside closes it; first tap on a button works. | |
| G9 | Fields | Required = red `*`; limits stop typing or show "Up to N"; errors clear once fixed. | |
| G10 | Arabic | Mirrored layout, Arabic texts, English names readable, punctuation on the right side. | |
| G11 | Small screen | 360 dp + font scale 1.3: no overflow, no words broken mid-word. | |
| G12 | Look | Matches the design; photos framed; same styles everywhere. | |
| G13 | Money | Cash only; QAR; lines add up to the total (materials, VAT when sent). | |
| G14 | Time | Qatar time; "Today/Tomorrow" right; 12-hour times. | |
| G15 | Stability | No crash or red error box; nothing in logcat from the app. | |

---

## 2. Every screen

### 2.1 Start and account

| ID | Screen | Cases | Result |
|---|---|---|---|
| S-01 | Splash | Dark from the first frame, logo animation, no white flash | |
| S-02 | Notification permission | Asked once after Welcome; not again after "Don't allow" | |
| S-03 | App update sheet | Forced update blocks; optional can be skipped (from `/app/version`) | |
| S-04 | Welcome (3 slides) | Texts from the app/API, cash-only wording, language switch, Skip | |
| S-05 | Sign in | Mobile only: +974, 8 digits, starts 3/5/6/7, letters blocked; empty/wrong/right password; "By continuing you agree…" with links; no terms sheet after sign-in | |
| S-06 | Forgot password | Mobile → code (6 digits, resend timer) → new password rules; unknown number answers the same | |
| S-07 | Sign up | Name 2–100, mobile, email, password rules; duplicate mobile/email errors under fields; → code screen | |
| S-08 | Verify code | Wrong, expired, resend | |
| S-09 | Terms / Privacy | Open the API's URL in the browser; version-2 sheet once for a signed-in customer, Back doesn't dismiss it | |

### 2.2 Home, catalogue, search

| ID | Screen | Cases | Result |
|---|---|---|---|
| S-10 | Home | Greeting, address chip (saved default), next visit card, category tiles (from `/catalog`, one font size), Shop card only if enabled, pull to refresh | |
| S-11 | Free-times pop-up | Rules from `/app/config` (`who`, `everyDays`, `aheadDays`); not after sign-in; not for customers with upcoming visits when `no_upcoming`; offer badge only from `promo` | |
| S-12 | Address picker (Home chip) | Lists saved addresses, default first, add new | |
| S-13 | Categories | Families and categories from the API; photos only if sent | |
| S-14 | Category page (each of 11) | Types, companies offering it, tips/"good to know" if sent | |
| S-15 | Service detail (each type) | Summary, included/excluded, team size only if sent; Book button | |
| S-16 | Companies list | Rating, reviews count, badges, languages from the API | |
| S-17 | Company page (Cleany, Sidra, Najma, others) | About, since, reviews, services; nothing invented | |
| S-18 | Maintenance / quoted services page | Quotation categories from the API | |
| S-19 | Search | Recent and popular from the API; results for a service, a category, a company, an Arabic word; "no results" state | |
| S-20 | Offers / updates | From `/updates`; hidden if empty | |

### 2.3 Booking form (6 steps)

| ID | Step | Cases | Result |
|---|---|---|---|
| B-01 | Start | From Home, category, service, company, free-times pop-up, Book again; "Discard your answers?" on Back after changes | |
| B-02 | 1 Contact | Prefilled from the account (+974 5512 3456 formatted); name ≤ 100, email ≤ 200, business ≤ 160; Next through fields | |
| B-03 | 2 Service | Types of the category; several services where allowed; required `*` | |
| B-04 | 3 Where: saved address | Its own access notes; Save this address works or explains why | |
| B-05 | 3 Where: another address | Starts empty; map pin with loader; area from the pin; zone ≤ 10, street ≤ 60, building ≤ 20; property type, rooms/bathrooms (required), size "Up to 100000" | |
| B-06 | 3 Answers that stop applying | Change property type after typing a size: the old answer is dropped, price still updates | |
| B-07 | 4 Schedule | Days and windows from `/availability`; Closed / Full / "No team" with other companies (only when others offer it); "next N days" from the API; offer badges from `promo` | |
| B-08 | 5 Extras | Workers (max from the API), materials, frequency, notes ≤ limits; photos: "+" → Camera/Gallery only (no video), max 4, gallery limited to what's left | |
| B-09 | 6 Review | Lines and total equal `/estimate`; materials and VAT lines; company name in every note ({company} filled); cash only; consent required | |
| B-10 | Sent | Ref shown; photos upload with progress; success note names the booking's company | |
| B-11 | Repeat | A second booking straight after starts clean | |
| B-12 | Double tap | "Confirm" tapped twice creates one booking | |

### 2.4 My bookings

| ID | Screen | Cases | Result |
|---|---|---|---|
| K-01 | Bookings tabs | Upcoming / Active / Past with counts matching the API | |
| K-02 | Booking detail | Status, timeline (right last date, current step = real status), team names and avatars, address (only existing parts), answers, money lines (services, materials, VAT, total), payment state | |
| K-03 | Reschedule | Allowed per policy; disabled with a reason otherwise; new times from availability | |
| K-04 | Cancellation request | Reasons from the API, note, fee text from the policy; pending / declined (with company note) / accepted states | |
| K-05 | Quotation | Lines, materials, labour, VAT, total, validity; Accept with confirmation sheet; Decline with reasons | |
| K-06 | Site visit card | Date, time, technician (Arabic name in Arabic), findings and photos | |
| K-07 | Team photos | After the job, open full size | |
| K-08 | Rate a visit | Stars, tags from `/app/config`, comment ≤ 1000 | |
| K-09 | Receipt | Lines, each cash payment, amount paid = collected, seller from the receipt | |
| K-10 | Book again | Keeps services, address, rooms, bathrooms, frequency; no "0 m²" | |

### 2.5 Cleany Shop

| ID | Screen | Cases | Result |
|---|---|---|---|
| P-01 | Shop home | Only if enabled (`/app/config`); categories and products from `/shop` | |
| P-02 | Shop category (each of 6) | Cleaning Solutions, Laundry Care, Kitchen Care, Cleaning Tools, Home Fragrance, Bathroom Care | |
| P-03 | Product | Price, size, stock, max per product from the API; stepper = cart quantity; "View cart" when in cart | |
| P-04 | Shop search | Results and empty state | |
| P-05 | Cart | Change quantity, remove; delivery fee and free-delivery threshold from `/shop` | |
| P-06 | Checkout | Address, delivery window from `/shop/delivery` (past windows hidden), cash on delivery only (`values.shopPaymentMethods`), no card wording | |
| P-07 | Order placed | CS ref; cart empty after | |
| P-08 | Second checkout | Works straight after; double tap creates one order | |
| P-09 | My Shop orders | List with status labels from the API | |
| P-10 | Shop order tracking | Steps: placed → confirmed → packed → out for delivery (driver, ETA) → delivered (photos, paid or payment due); cancelled/rejected with reason when sent; "Running late" after the window | |

### 2.6 Profile and support

| ID | Screen | Cases | Result |
|---|---|---|---|
| R-01 | Profile | Name, phone formatted, menu labels distinct (EN/AR) | |
| R-02 | Personal details | Name edit; email shown with verified state, send again, enter code; mobile change with code | |
| R-03 | Change password | Wrong current, weak new, success; errors under fields | |
| R-04 | Saved addresses | List, add (map + loader), edit, delete (confirm + loader), default | |
| R-05 | Address form | Limits, required fields per the API | |
| R-06 | Notification settings | Toggles saved; locked types show "Always on" | |
| R-07 | Payments and receipts | Every payment (bookings and Shop), sums per booking, opens the right receipt; no card text | |
| R-08 | Language | EN ↔ AR, whole app, saved | |
| R-09 | Delete account | Password + "I understand"; **don't confirm** | |
| R-10 | Sign out | Confirm; back to sign-in; data cleared | |
| R-11 | Help centre | 15 FAQs in 6 categories from `/support`; search if present | |
| R-12 | Contact | Phone, WhatsApp, email, hours, address from `/support` | |
| R-13 | New support request | Types from the API, description 5–2000, booking chips (active, today, recent; no cancelled), photos max 4 | |
| R-14 | My requests / request detail | Thread, reply ≤ 2000, own messages labelled as the customer | |
| R-15 | Feedback | 10–1000 characters | |
| R-16 | Notifications inbox | Groups/filters (Shop under Shop), read, read all, tap opens the right booking/order/request | |
| R-17 | Push tap | Opens the right page from background, closed app and in-app banner (needs server push) | |

---

## 3. Every service

For **every type** below: open the service page (S-15), start a booking, fill the form to the **review step** with valid answers, and check:
the form comes from `GET /booking/form` (questions, required marks, limits), availability loads (or a clear "No team"), the price is the server's `/estimate` (estimate services) or "Price by quotation" (quotation services), nothing invented. **Discard** at the review unless it's one of the bookings you submit.

**Estimate services** (price shown before booking)

| Category | Type key | Service | Form | Availability | Price | Result |
|---|---|---|---|---|---|---|
| Residential Cleaning | `res_regular` | Regular home cleaning | OK¹ | Cleany: ok 27/31 days; Najma: ok 31/31 days; Sidra: ok 27/31 days | Server /estimate: Cleany 175 (3.5 h x 1; kit 3.5 h x 1); Najma 145.25 (3.5 h x 1; kit 3.5 h x 1); Sidra 171.5 (3.5 h x 1; kit 3.5 h x 1) | PASS (API side) |
| | `res_move` | Move-in / move-out cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed); Sidra: ok 22/31 days | Server /estimate: Cleany 390 (6 h x 1; kit 4.0 h x 2); Sidra 520 (4 h x 2; kit 4.0 h x 2) | FAIL (#A-1) Cleany: app asks /availability for team 2 → "No team" every day; server prices 1 worker × 6 h and has 26 free windows for that. Sidra: PASS |
| | `res_postfinish` | After-finishing cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 560 (8 h x 1; kit 4.0 h x 2) | BLOCKED (#B-1) also with the server's own 8 h × 1 (no_team/full); kit note shows 4 h × 2 (#A-2) |
| Commercial Cleaning | `com_shop` | Shops and showrooms | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 165 (3 h x 1; kit 3.0 h x 1) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `com_restaurant` | Restaurants and cafés | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 270 (4.5 h x 1; kit 3.0 h x 2) | BLOCKED (#B-1); also kit 3 h × 2 vs server 4.5 h × 1 (#A-1/#A-2) |
| | `com_building` | Buildings and common areas | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 165 (3 h x 1; kit 3.0 h x 1) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `com_facade` | Glass facade cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (API: no `estimate` for this type; plan lists it as an estimate service) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `com_hospital` | Hospital and clinic cleaning and disinfection | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (API: no `estimate` for this type; plan lists it as an estimate service) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Deep Cleaning | `deep_home` | Full home deep cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed); Najma: ok 26/31 days; Sidra: ok 26/31 days | Server /estimate: Cleany 422.5 (6.5 h x 1; kit 3.5 h x 2); Najma 420 (3.5 h x 2; kit 3.5 h x 2); Sidra 441 (3.5 h x 2; kit 3.5 h x 2) | FAIL (#A-1) Cleany: app asks team 2 → "No team"; server prices 1 × 6.5 h, 26 free windows. Najma/Sidra: PASS |
| | `deep_kitchen` | Kitchen deep cleaning | OK¹ | Cleany: ok 27/31 days | Server /estimate: Cleany 195 (3 h x 1; kit 3.0 h x 1) | PASS (API side) |
| | `deep_bath` | Bathroom deep cleaning | OK¹ | Cleany: ok 27/31 days | Server /estimate: Cleany 195 (3 h x 1; kit 3.0 h x 1) | PASS (API side) |
| | `deep_upholstery` | Sofas, carpets and mattresses | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (API: no `estimate` for this type; plan lists it as an estimate service) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Office Cleaning | `off_regular` | Regular office cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 137.5 (2.5 h x 1; kit 2.5 h x 1) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `off_deep` | Deep office cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | Server /estimate: Cleany 292.5 (4.5 h x 1; kit 3.0 h x 2) | BLOCKED (#B-1); also kit 3 h × 2 vs server 4.5 h × 1 (#A-1/#A-2) |

Also: several services in one booking (e.g. `res_regular` + `res_move`) with Cleany and with a partner company; the same service with each company that offers it (Cleany, Sidra, Najma…).

**Quotation services** (site visit, then a quotation)

| Category | Type key | Service | Form | Availability | "By quotation" | Result |
|---|---|---|---|---|---|---|
| Facility Management | `fm_integrated` | Integrated facility management | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `fm_soft` | Soft services (cleaning, hospitality) | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `fm_hard` | Technical maintenance (MEP) | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `fm_pools` | Pool and facility maintenance | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| AC Maintenance | `ac_service` | AC servicing and cleaning | OK¹ | Cleany: ok 27/31 days | By quotation (pricing=quote) | PASS (API side) |
| | `ac_repair` | AC not cooling / repair | OK¹ | Cleany: ok 27/31 days | By quotation (pricing=quote) | PASS (API side) |
| | `ac_gas` | Gas refill | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ac_install` | Installation or relocation | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ac_duct` | Duct cleaning | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Electrical Maintenance | `el_power` | Power cut or tripping breaker | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `el_lights` | Lights and fittings | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `el_sockets` | Sockets and switches | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `el_wiring` | Wiring and distribution board | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Plumbing | `pl_leak` | Water leak | OK¹ | Cleany: ok 27/31 days | By quotation (pricing=quote) | PASS (API side) |
| | `pl_block` | Blocked drain or toilet | OK¹ | Cleany: ok 27/31 days | By quotation (pricing=quote) | PASS (API side) |
| | `pl_heater` | Water heater | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pl_fixtures` | Taps, sinks and fixtures | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pl_pump` | Water pump or tank | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| General Repairs | `gr_carpentry` | Carpentry, doors and kitchens | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_painting` | Painting and walls | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_aluminium` | Aluminium, windows and metalwork | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_floors` | Parquet, tiles and finishing | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_ceilings` | False ceilings | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_civil` | Screed and civil works | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_appliance` | Appliances (dishwasher and others) | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `gr_other` | Another repair | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Pest Control | `pc_general` | Cockroaches and ants | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pc_bedbugs` | Bed bugs | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pc_rodents` | Rats and mice | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pc_termites` | Termites | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `pc_flying` | Mosquitoes and flies | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| Other Services | `ot_hospitality` | Hospitality services | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ot_carwash` | Car wash | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ot_babysitting` | Babysitting | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ot_parking` | Parking area works | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |
| | `ot_other` | Something else | OK¹ | Cleany: no_team all 31 days (Fri: morning closed) | By quotation (pricing=quote) | BLOCKED (#B-1 backend: no_team on every day for every company offering it) |

Quotation forms: problem places (several), urgency, description ≤ 2000, photos max 4.

**Part A notes for section 3**

- **¹ Form:** `GET /booking/form` (version 2) for all five families uses only field keys, conditions (`scheduled`, `business`, `home`, `size`) and placeholders (`{company}`, `{h}`, `{n}`, `{rate}`) that `BK.serverKit` / `BK.fields` handle; no raw placeholder can show (`BK.fill` drops unknown ones). Exception for every family: the **Number of workers** question is never shown (#A-3). Unused but served: `options.access_suggestions`, `request_suggestions` (#A-6), `limits.fields`, `limits.saved_address`, `limits.cancel_note` (#A-4, #A-5), `fields.hours` / `duration` (no family asks them).
- **Availability** was called exactly as the app does (`types`, `hours` and `teamSize` from the kit's estimate, or 2 h × 1 for quoted types (`techVisitHours`), `days=31`, `company` only for partners), sample answers: apartment, 2 rooms, 2 bathrooms (residential/deep); commercial or office, 150 m² (commercial/office).
- **Estimate** body copied from `_estimateBody` (`category`, `types`, `rooms`, `bathrooms`, `size`, `workers: auto`, `hours: {}`, `materials: company`, `date`/`window` = first free window, `wantsQuote: false`). The review shows the server's lines and total (`_priceOf`); the app derives only the team/hours note on the Property step and the `/availability` request (#A-1, #A-2).
- **Several services:** `res_regular + res_move`: Cleany /estimate 565 (1 × 9.5 h, maxWorkers 1), app would ask availability for 2 × 5 h → no_team every day; with 1 × 9.5 h → full/no_team every day. Sidra 586 (2 × 5 h, same as the kit) → 21 free windows: PASS.
- **Same service, each company:** `res_regular` Cleany 175 / Najma 145.25 (morning −10 % = 12.25) / Sidra 171.5; `deep_home` Cleany 422.5 / Najma 420 / Sidra 441. Companies' `maxWorkers` differ per type (Cleany 1, Najma 2, Sidra 2–3).
- **Immediate** booking type was not checked (needs the device); it may still let the quoted "no team" types be sent.

---

## 4. Every booking and order state

Find each state in the account's bookings (or create it within the write budget) and check the list card, the detail, the timeline, the actions offered and the money shown.

| ID | State | What the customer must see | Result |
|---|---|---|---|
| O-01 | Received (normal) | "Request received", company confirming, Cancel allowed | API: CLN-40020 (Cleany, estimate), CLN-40028 (Sidra, estimate, policy cancel allowed fee 141 = 50 %). Mapping `received` OK. Device check pending |
| O-02 | Confirmed / accepted | Exact arrival time | API: CLN-40031 (Sidra, confirmed, reschedule + cancel allowed). Mapping OK |
| O-03 | Team assigned | Team names and avatars | API: CLN-40021 (Cleany), CLN-40022 / CLN-40027 (Sidra), team of 1 each. Mapping OK |
| O-04 | On the way / in progress | Live status, started time | API: CLN-40026 (Cleany, in_progress; onTheWayAt/arrivedAt/startedAt set). No separate on-the-way status on the server (app maps `on_the_way` to assigned if ever sent) |
| O-05 | Completed | Team photos, money collected, receipt, Rate | API: CLN-40024 (Cleany, reviewed), CLN-40025 (Sidra, can review + receipt), CLN-40012 (Sidra, 2 finish photos path: 1). Mapping OK |
| O-06 | Completed, paid in parts | Each payment on the receipt and in Payments | API: CLN-40012 (Sidra, 2 cash payments, 472) and CLN-40011 (Cleany, immediate, 2 payments, 125) |
| O-07 | Completed, cash still due | "Payment due" clearly | BLOCKED: no booking in this state (every completed booking is `collected`, balance 0) |
| O-08 | Cancellation pending | Pending card, Reschedule state explained | API: CLN-40016 (Najma, cancellation `pending`; policy reschedule reason `cancel_pending` → app "cancel_pending"; cancel reason `pending` → "requested") |
| O-09 | Cancellation declined | Company note, Reschedule available again | BLOCKED: none now. CLN-40036 had `cancel.declined` in its events but was cancelled later (history only) |
| O-10 | Cancelled | Who, why, when, company note | API: CLN-40037, 40036, 40023 (Sidra, `cancellation.status` accepted, companyNote set); 40014/17/18/19 (QA) |
| O-11 | Unable (company couldn't do it) | Reason, nothing to pay | API: CLN-40015 (Cleany, `unable`, payment void). Mapping OK |
| O-12 | Rescheduled | New date, moved note | Partial: CLN-40036 (rescheduled=1, event booking.rescheduled) but now cancelled; no live rescheduled booking |
| O-13 | Quotation requested | "Preparing your quotation" | API: CLN-40035, CLN-40013 (Cleany, plumbing, received + quote), CLN-40030 (Sidra deep_cleaning quote) |
| O-14 | Site visit booked | Visit card: date, time, technician | API: CLN-40029 (Sidra, visit_scheduled, siteVisit.status scheduled) |
| O-15 | Inspected | Findings and photos | BLOCKED: none currently `inspected` (CLN-40033/40034 passed through it; siteVisit done with findings) |
| O-16 | Quotation sent | Lines, VAT, total, validity, Accept / Decline | API: CLN-40034 (Cleany AC, quote_sent, quotes.final sent, can acceptFinal/declineFinal) — the quote's visit date is 13 Nov (stale) |
| O-17 | Quotation accepted | Confirmation; "{company} is choosing the arrival time"; then assigned | API: CLN-40033 (upcoming) and CLN-40032 (active): quote accepted → assigned, 210 |
| O-18 | Quotation declined | Reason shown | BLOCKED: no `quote_declined` booking on the account |
| O-19 | Shop: placed / confirmed / packed | Steps and window | BLOCKED: no shop order placed/confirmed/packed now (active orders: 1, out_for_delivery) |
| O-20 | Shop: out for delivery | Driver name, ETA | API: CS-2026-0148 (out_for_delivery, driver Ana Reyes, phone null, etaMin 5, payment due 80) |
| O-21 | Shop: delivered | Photos, paid or payment due, receipt | API: CS-2026-0142 (delivered, cash collected 42, 2 photos), CS-2026-0144 (delivered, payment due 26, 1 photo) |
| O-22 | Shop: cancelled / rejected | Reason when sent | API: CS-2026-0143/0145/0146/0147/0149 cancelled by the customer. No reason field in the API reply (#B-4); no `rejected` status exists in the API |

---

## 5. Scenarios on every form

For each form (sign-in, forgot, sign-up, code, booking steps 1–6, address, personal details, password, cancellation, decline, rating, support request, reply, feedback, checkout):

| ID | Scenario | Result |
|---|---|---|
| F-1 | Happy path | |
| F-2 | Empty required fields | |
| F-3 | Invalid format (mobile, email, numbers) | |
| F-4 | Too long / out of range (each limit from the API or spec) | |
| F-5 | Server error answer shown under the right field | |
| F-6 | Offline mid-submit: input kept, clear message, works when back | |
| F-7 | Repeat (twice in a row) and double tap | |

---

## 6. Data-source audit (no mock or hard-coded data)

| ID | Check | Result |
|---|---|---|
| D-1 | Code: no `data/sample` import outside tests and the Sample* repositories (guard test passes) | PASS — `flutter test test/architecture/` 2/2 green; only provider files import sample modules |
| D-2 | Code: no literal prices, fees, limits, hours, phone numbers, service texts or photos on the API path (`docs/hardcoded-audit.md` up to date) | FAIL (#A-3…#A-9) — see the A2 findings below; `docs/hardcoded-audit.md` is out of date where the server now serves the values (limits.fields, saved_address, cancel_note, access/request suggestions) |
| D-3 | Screen: every service text, photo, price and rule matches the API reply | BLOCKED (device, part B). API side: types have empty `summary`, `included`, `excluded`, `photo` null, `teamSize` null for all 50 |
| D-4 | Screen: when the API sends nothing (summary, photo, FAQ, contact), the part is hidden, not filled with sample text | BLOCKED (device, part B). Code hides summary/team size/photo when absent (audit rows checked) |
| D-5 | `SAMPLE_DATA=false` in every env file; release has no demo tools or debug banner | PASS — `SAMPLE_DATA=false` in default/dev/staging/prod.env; `debugShowCheckedModeBanner: false`; no demo tools left in lib (only unused ARB strings `demoJumpNextB`, `dcShop*`) |

---

## 7. Cross-app checks (with the partner app)

| ID | Flow | Result |
|---|---|---|
| X-1 | Normal service: book → company accepts → team → start → end with photos → cash → receipt → rating | |
| X-2 | Quotation service: request → site visit → inspection → quotation → accept → work → completed | |
| X-3 | Shop: order → accepted → driver → on the way → delivered with photos → paid | |
| X-4 | Cancellation and reschedule seen correctly on both sides | |
| X-5 | Push: each step sends a notification that opens the right screen (needs server push, backend B1) | |

---

## Results summary (fill in)

| Area | Pass | Fail | Blocked |
|---|---|---|---|
| 1 Every screen checks | | | |
| 2 Screens | | | |
| 3 Services | 7 | 2 | 41 |
| 4 States (API side) | 16 found | 0 | 6 not on the account (O-07, O-09, O-15, O-18, O-19; O-12 history only) |
| 5 Forms | | | |
| 6 Data audit | 2 | 1 | 2 (device) |
| 7 Cross-app | | | |

## Defects found (Part A)

### App

| # | Severity | Screen / ID | Where | Expected | Actual | Fix |
|---|---|---|---|---|---|---|
| A-1 | **High** | B-07 Schedule (res_move, deep_home, any Cleany job over ~4 h) | `api_booking_repository.dart:907-921` `_visit` → `booking_engine.dart:439-481` `formLines` / `formTeam` | Free times for the visit the server prices | `/availability` is asked with the kit's own team (global `autoWorkers`, max 5) and hours, not the company's. Cleany's `maxWorkers` is 1, so the app asks 2 × 4 h for `res_move` → "No team" on every day, while the server's estimate is 1 × 6 h with 26 free windows. Same for `deep_home` (2 × 3.5 vs 1 × 6.5). The hours mismatch also means a window can be offered for 4 h while the visit is 6 h | Once `/estimate` has answered, use its `workers` and `hours` (they already include the company's `maxWorkers`) for `/availability`; until then wait (pending), don't ask with the kit's numbers |
| A-2 | Medium | B-05/B-06 Property step note | `book_property_page.dart:643` (`BK.estimate(p)` → `est_team`) | The team and hours the server will price | "About 4 hours with 2 workers" for Cleany `res_move` while Review says 6 h × 1 worker (same for res_postfinish, com_restaurant, deep_home, off_deep) | Show the server's `hours`/`workers` from the form's `/estimate` (or hide the note until it arrives) |
| A-3 | Medium | B-08 Extras: workers | Server puts `workers` in `form.<family>.property`; `book_property_page.dart` has no `workers` block, `book_extras_page.dart:399` only looks in `fields('extras')` | "Number of workers" (max from the API) | Never shown in API mode, for every family; always `auto` | Render `workers` from whichever step the server lists it in; cap the choices at the company's `maxWorkers` from `/estimate`; word "Let Cleany decide" through `BK.forCompany` for partners |
| A-4 | Low | B-05, R-05 limits | `booking_areas.dart:140-165` `BookingLimits`, `:199-209` `AddressLimits` | Limits from the API | Hard-coded (values match today). The form now serves `limits.fields` (size, rooms, zone 20, street 120…) and `limits.saved_address` (zone 10, street 60, building 20, unit 40, label 40) | Read `BK.limits['fields']` / `['saved_address']`; keep constants only as fallback; update `docs/hardcoded-audit.md` ("no endpoint serves" is no longer true) |
| A-5 | Low | K-04 cancellation note | `bookings/presentation/widgets/booking_parts.dart:1523` `maxLength: 300` | 500 (`limits.cancel_note.max`) | 300 | Use the server's `cancel_note` limit (review comment 1000 in `rate_page.dart:252` matches `limits.review_comment`, also hard-coded) |
| A-6 | Low | B-05 access notes, B-08 requests | `book_property_page.dart:845`, `book_extras_page.dart:313` (`!BK.serverRules`) | Chips from `options.access_suggestions` / `request_suggestions` | Hidden in API mode though the server now sends both lists (C111 answered) | Show the server's suggestions as chips |
| A-7 | Low | B-07 quoted services | `booking_engine.dart:437` `techVisitHours = 2` | Visit length from `booking.policy.siteVisitMinutes` (45) | Availability for every quoted type asks for 2 h | Use `siteVisitMinutes / 60` (no effect on results today: still no_team) |
| A-8 | Low | P-10 / O-22 | `api_shop_repository.dart:449` reads `cancel.reason` | The reason when sent | The order reply has no `cancel` object; the reason can never show | Agree the field with backend (#B-4) |
| A-9 | Low | All booking screens before `/booking/form` loads | `booking_kit.dart:70` `_kit = bookingKitData` | Nothing until the server's form is in | The demo kit (rates, texts, areas, max 5 workers, chips) is the default in API mode until `useServerKit` runs (e.g. if `/booking/form` fails) | Start from an empty kit when `useApiProvider` is true |
| A-10 | Low | K-01…K-04 | `api_booking_repository.dart:70` `_ => 'received'` | Neutral wording for an unknown status | Any new server status shows as "Request received" | Map unknown to a neutral "Updated" state and log it |
| A-11 | Low | R-09, P-06, pay later | `delete_account_page.dart:76` ARB `deleteB` ("within 30 days"); `checkout_page.dart:675` `spWinClosed` ("two hours", known C122); `pay_later_page.dart:131` `BookingConfig.rescheduleMinHours` (24) | Values from the API | Fixed numbers in text (pay later is unreachable while cash only) | Take the grace period / cut-off from the API or drop the number from the sentence |

Info (not defects): `GOOGLE_MAPS_KEY` is in every `assets/env/*.env` and ships in the APK — make sure it is restricted to the app's package/SHA in Google Cloud. Brand claims (`gtkTeamB`, `servicesSub`, `catMaintNote`, `companyLine`) are known as C123.

### Backend

| # | Severity | What | Evidence |
|---|---|---|---|
| B-1 | **High** | 41 of 50 types can never be booked for a date: `/availability` answers `no_team` on every day of the next 31 for every company offering them, even with team 1 | res_postfinish, com_shop, com_restaurant, com_building, com_facade, com_hospital, deep_upholstery, off_regular, off_deep, fm_integrated, fm_soft, fm_hard, fm_pools, ac_gas, ac_install, ac_duct, el_power, el_lights, el_sockets, el_wiring, pl_heater, pl_fixtures, pl_pump, gr_carpentry, gr_painting, gr_aluminium, gr_floors, gr_ceilings, gr_civil, gr_appliance, gr_other, pc_general, pc_bedbugs, pc_rodents, pc_termites, pc_flying, ot_hospitality, ot_carwash, ot_babysitting, ot_parking, ot_other. Bookable: res_regular, res_move (Sidra; Cleany only 1 worker), deep_home (Najma, Sidra; Cleany 1 worker), deep_kitchen, deep_bath, ac_service, ac_repair, pl_leak, pl_block. Needs staff with these skills on Cleany (and partners) |
| B-2 | Medium | Cleany has one skilled worker per cleaning type (`maxWorkers` 1 in every Cleany estimate), so long jobs never fit: res_postfinish 8 h × 1 → full/no_team every day; res_regular+res_move 9.5 h × 1 → none | `/estimate` `maxWorkers: 1`; availability with the server's own numbers |
| B-3 | Low | `com_facade`, `com_hospital`, `deep_upholstery` have no `estimate` (priced by quotation) though their categories are `pricing: estimate`; the QA plan lists them as estimate services | `/catalog?include=types,providers` |
| B-4 | Low | Shop orders: no cancel/reject reason field and no `rejected` status (enum: placed, confirmed, packed, out_for_delivery, delivered, cancelled) | `GET /shop/orders/{id}` for CS-2026-0143…0149 |
| B-5 | Low | Stale test data: CLN-40034 `quote_sent` for a 14 Nov visit; CLN-40021/40022/40027 `assigned` for 15 Nov still in Active; CLN-40026 `in_progress` since 15 Nov 09:05 | `/bookings?tab=…`, `/bookings/{id}/policy` |
| B-6 | Info | Every type has empty `summary`, `included`, `excluded`, `photo` null and `teamSize` null, so the service pages (S-15) have only the name | `/catalog` |

## Live writes log

| Time | Ref | What | Clean-up |
|---|---|---|---|
| — | — | Part A made no writes (only GET, `POST /auth/login` and `POST /estimate`) | — |
