# Cleany customer app — full QA test plan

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
| S-04 | Welcome (3 slides) | Texts from the app/API, cash-only wording, language switch; no Skip button (owner, 17 Nov) | |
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
| Residential Cleaning | `res_regular` | Regular home cleaning | | | | |
| | `res_move` | Move-in / move-out cleaning | | | | |
| | `res_postfinish` | After-finishing cleaning | | | | |
| Commercial Cleaning | `com_shop` | Shops and showrooms | | | | |
| | `com_restaurant` | Restaurants and cafés | | | | |
| | `com_building` | Buildings and common areas | | | | |
| | `com_facade` | Glass facade cleaning | | | | |
| | `com_hospital` | Hospital and clinic cleaning and disinfection | | | | |
| Deep Cleaning | `deep_home` | Full home deep cleaning | | | | |
| | `deep_kitchen` | Kitchen deep cleaning | | | | |
| | `deep_bath` | Bathroom deep cleaning | | | | |
| | `deep_upholstery` | Sofas, carpets and mattresses | | | | |
| Office Cleaning | `off_regular` | Regular office cleaning | | | | |
| | `off_deep` | Deep office cleaning | | | | |

Also: several services in one booking (e.g. `res_regular` + `res_move`) with Cleany and with a partner company; the same service with each company that offers it (Cleany, Sidra, Najma…).

**Quotation services** (site visit, then a quotation)

| Category | Type key | Service | Form | Availability | "By quotation" | Result |
|---|---|---|---|---|---|---|
| Facility Management | `fm_integrated` | Integrated facility management | | | | |
| | `fm_soft` | Soft services (cleaning, hospitality) | | | | |
| | `fm_hard` | Technical maintenance (MEP) | | | | |
| | `fm_pools` | Pool and facility maintenance | | | | |
| AC Maintenance | `ac_service` | AC servicing and cleaning | | | | |
| | `ac_repair` | AC not cooling / repair | | | | |
| | `ac_gas` | Gas refill | | | | |
| | `ac_install` | Installation or relocation | | | | |
| | `ac_duct` | Duct cleaning | | | | |
| Electrical Maintenance | `el_power` | Power cut or tripping breaker | | | | |
| | `el_lights` | Lights and fittings | | | | |
| | `el_sockets` | Sockets and switches | | | | |
| | `el_wiring` | Wiring and distribution board | | | | |
| Plumbing | `pl_leak` | Water leak | | | | |
| | `pl_block` | Blocked drain or toilet | | | | |
| | `pl_heater` | Water heater | | | | |
| | `pl_fixtures` | Taps, sinks and fixtures | | | | |
| | `pl_pump` | Water pump or tank | | | | |
| General Repairs | `gr_carpentry` | Carpentry, doors and kitchens | | | | |
| | `gr_painting` | Painting and walls | | | | |
| | `gr_aluminium` | Aluminium, windows and metalwork | | | | |
| | `gr_floors` | Parquet, tiles and finishing | | | | |
| | `gr_ceilings` | False ceilings | | | | |
| | `gr_civil` | Screed and civil works | | | | |
| | `gr_appliance` | Appliances (dishwasher and others) | | | | |
| | `gr_other` | Another repair | | | | |
| Pest Control | `pc_general` | Cockroaches and ants | | | | |
| | `pc_bedbugs` | Bed bugs | | | | |
| | `pc_rodents` | Rats and mice | | | | |
| | `pc_termites` | Termites | | | | |
| | `pc_flying` | Mosquitoes and flies | | | | |
| Other Services | `ot_hospitality` | Hospitality services | | | | |
| | `ot_carwash` | Car wash | | | | |
| | `ot_babysitting` | Babysitting | | | | |
| | `ot_parking` | Parking area works | | | | |
| | `ot_other` | Something else | | | | |

Quotation forms: problem places (several), urgency, description ≤ 2000, photos max 4.

---

## 4. Every booking and order state

Find each state in the account's bookings (or create it within the write budget) and check the list card, the detail, the timeline, the actions offered and the money shown.

| ID | State | What the customer must see | Result |
|---|---|---|---|
| O-01 | Received (normal) | "Request received", company confirming, Cancel allowed | |
| O-02 | Confirmed / accepted | Exact arrival time | |
| O-03 | Team assigned | Team names and avatars | |
| O-04 | On the way / in progress | Live status, started time | |
| O-05 | Completed | Team photos, money collected, receipt, Rate | |
| O-06 | Completed, paid in parts | Each payment on the receipt and in Payments | |
| O-07 | Completed, cash still due | "Payment due" clearly | |
| O-08 | Cancellation pending | Pending card, Reschedule state explained | |
| O-09 | Cancellation declined | Company note, Reschedule available again | |
| O-10 | Cancelled | Who, why, when, company note | |
| O-11 | Unable (company couldn't do it) | Reason, nothing to pay | |
| O-12 | Rescheduled | New date, moved note | |
| O-13 | Quotation requested | "Preparing your quotation" | |
| O-14 | Site visit booked | Visit card: date, time, technician | |
| O-15 | Inspected | Findings and photos | |
| O-16 | Quotation sent | Lines, VAT, total, validity, Accept / Decline | |
| O-17 | Quotation accepted | Confirmation; "{company} is choosing the arrival time"; then assigned | |
| O-18 | Quotation declined | Reason shown | |
| O-19 | Shop: placed / confirmed / packed | Steps and window | |
| O-20 | Shop: out for delivery | Driver name, ETA | |
| O-21 | Shop: delivered | Photos, paid or payment due, receipt | |
| O-22 | Shop: cancelled / rejected | Reason when sent | |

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
| D-1 | Code: no `data/sample` import outside tests and the Sample* repositories (guard test passes) | |
| D-2 | Code: no literal prices, fees, limits, hours, phone numbers, service texts or photos on the API path (`docs/hardcoded-audit.md` up to date) | |
| D-3 | Screen: every service text, photo, price and rule matches the API reply | |
| D-4 | Screen: when the API sends nothing (summary, photo, FAQ, contact), the part is hidden, not filled with sample text | |
| D-5 | `SAMPLE_DATA=false` in every env file; release has no demo tools or debug banner | |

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

## Results summary (final run, 16 Nov 2026)

Release build of `new-design` on an Android emulator against the live API. Full per-item results: `docs/qa_results_A.md` (services, data audit), `docs/qa_results_B.md` (every screen), `docs/qa_results_final.md` (re-test). All defects found were fixed and re-checked; 604 automated tests pass.

| Area | Pass | Fail | Blocked |
|---|---|---|---|
| 1 Every screen checks | 13 | 2 → fixed | 0 |
| 2 Screens | 63 | 3 → fixed | 3 (no app versions in `/app/version`; wrong-code entry not run; push needs the server) |
| 3 Services | 9 | 0 | 41 (no team on the server on any day: backend C152) |
| 4 States | 16 | 2 → fixed | 4 (no booking in that state on the test account) |
| 5 Forms | 6 | 1 → fixed | 0 |
| 6 Data audit | 5 | 0 | 0 |
| 7 Cross-app | run in the cross-app rounds (see the regression report) | | push blocked (backend B1) |

**Verdict:** the customer app is ready for a QA build. Open items are on the backend (C152 services with no team, C153 Cleany team size, B1 push, Shop cancel reason, stale test data).

## Defects found

| # | Severity | Screen / ID | Steps | Expected | Actual | Screenshot | Status |
|---|---|---|---|---|---|---|---|

## Live writes log

| Time | Ref | What | Clean-up |
|---|---|---|---|
