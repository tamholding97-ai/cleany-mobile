# Cleany — regression test plan (customer app + partner app)

**For:** testers (people and test agents) · **Version:** 15 Nov 2026 · **Run it:** before every QA build and every store upload.

Both apps run on the live APIs only (`SAMPLE_DATA=false`): customer `app-api.cleany.qa`, partner `partner-api.cleany.qa`. Test the **release** build (`flutter build apk --release -t lib/main_prod.dart`; arm64 emulator: `--target-platform android-arm64`), install from scratch (uninstall first) so first-launch behaviour is real.

**Test accounts:** customer `+974 5512 3456`; partner admins `ops@sidra.qa` (owner), `desk@sidra.qa` (manager), `ops@cleany.qa` (Cleany, also Shop); employees `E1001`–`E1004`. Passwords: ask the team — never write them in reports or files.

**How to record:** for each case write PASS / FAIL / BLOCKED (with reason), the build (`git log -1`), screenshot names, and for every live write the ref (CLN-…, CS-…) in the run log.

---

## 0. Checks that apply to every screen (run on each screen below)

| ID | Check | Expected |
|---|---|---|
| G1 | Data source | Every text, price, fee, time, limit, list and photo comes from the API. No sample/demo text, names, numbers or images. Missing API data is hidden or neutral, never invented. |
| G2 | Loading | Every GET shows a shimmer shaped like the content; every POST/DELETE shows button loading or the screen loader; buttons can't be double-tapped. |
| G3 | Pull to refresh | Works on every data screen (lists, details, profile, home); not on forms. |
| G4 | Empty state | Helpful text (and an action where useful), never a blank screen. |
| G5 | Errors | Server errors show a human message; validation errors show **under the field** they belong to; Retry where a load failed. |
| G6 | Offline | Airplane mode: loads show an offline state with Retry; submits keep the input and show "No internet connection"; works again when back online. |
| G7 | Session | Killing and reopening the app keeps the session and language; expired access token refreshes silently. |
| G8 | Keyboard | First tap on a field opens the keyboard with a caret; tapping the box padding also works; Next moves to the next field with the keyboard staying up; tapping another field keeps it; tap outside closes it; the first tap on a button while typing works. |
| G9 | Fields | Required fields have a red `*`; optional ones say so; limits stop typing or show "Up to N"; errors clear as soon as the field is fixed. |
| G10 | Arabic / RTL | Switch to Arabic: layout mirrored, chevrons/icons flipped, numbers and English names stay readable (LTR runs), Arabic comma "،", no clipped text. |
| G11 | Layout | No overflow at 360 dp width and font scale 1.3; long names/addresses ellipsize; touch targets ≥ 48 dp. |
| G12 | Look | Matches the design (cards, buttons, chips, colours); photos framed; consistent between the two apps. |
| G13 | Money | Cash only; QAR with 2 decimals where the API gives them; lines add up to the total (with VAT when sent). |
| G14 | Time | All business times in Qatar time; "Today/Tomorrow" correct around midnight. |
| G15 | Release | No debug banner, no demo tools; app name and icon right; no crash in logcat. |

**Field scenarios for every form:** happy path · empty · invalid format · too long / out of range · server error · offline mid-submit · repeat use (do it twice in a row).

---

## 1. Customer app (`cleany-mobile`)

### 1.1 Launch and app start
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-L1 | Native splash → animated splash | Cold start | Dark background from the first frame (no white flash), logo animation, then Welcome or Home. |
| C-L2 | Notification permission | First launch | Asked **once**, after Welcome is visible. Deny → relaunch → not asked again. Fresh install → Allow works. |
| C-L3 | App version check | Server says update needed | Forced update sheet blocks; optional update can be skipped. |
| C-L4 | Launcher | Home screen | New gold "Cleany" icon (round mask, themed icon), name "Cleany". |

### 1.2 Welcome, sign-in, sign-up, password
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-A1 | Welcome | Slides, language switch, Skip | Texts say cash only ("Pay in cash. Track every visit."); language switch works. |
| C-A2 | Sign in | Mobile field | "Mobile number *", +974 prefix, phone keyboard, digits only (letters/@ blocked), max 8 digits, must start 3/5/6/7. Placeholder is neutral (no real number). |
| C-A3 | Sign in | Empty / wrong password / right password | Errors under fields; wrong password: "number and password don't match"; success → Home with button loader. |
| C-A4 | Sign in | Terms | "By continuing you agree to the Terms of Service and Privacy Policy"; **no** terms sheet after sign-in; links open in the browser. |
| C-A5 | Forgot password | Mobile → code → new password | Mobile only (same rules as sign-in); 6-digit code; new password 8–72 with rules; resend timer. |
| C-A6 | Sign up | Name, mobile, email, password | Name 2–100; mobile 8 digits 3/5/6/7; valid email; password rules; duplicate mobile/email errors under the field; → mobile code screen (stop here with test numbers). |
| C-A7 | Verify code | Wrong / expired / resend | Errors shown; resend works after the timer. |
| C-A8 | Sign out | Profile → Sign out | Confirm, back to Welcome/sign-in, data cleared; sign in again works. |

### 1.3 Home, catalogue, search, companies
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-H1 | Home | Signed in | Greeting, next visit card, categories (from `/catalog`), Shop banner only if enabled by `/app/config`. |
| C-H2 | Home | Free-times pop-up | Not right after sign-in; not for customers with upcoming visits when config says `no_upcoming`; times and offer badge from `/availability`; "Book this time" opens the form pre-filled. |
| C-H3 | Categories / category / kit category | Browse | Groups and names from the API; photos/summaries only if the API has them. |
| C-H4 | Services / service detail | Open a service | Summary, included items, team size, policies from the API (hidden when empty); Book button. |
| C-H5 | Maintenance page | Quotation services | Listed from the API; booking goes to the inspection form. |
| C-H6 | Search | By name / keyword / Arabic | Results from API keywords; empty state for no match. |
| C-H7 | Companies / company page | Open Sidra and Cleany | Rating, reviews, languages, badges, "since" from the API; "Sidra Cleaning Services team" wording. |

### 1.4 Booking — normal service (6 steps)
| ID | Step | Case | Expected |
|---|---|---|---|
| C-B1 | Start | From Home / service / company | Form built from `GET /booking/form`; discard prompt "Discard your answers?" on Back. |
| C-B2 | 1 Contact | Name, mobile, email, business | Prefilled from profile ("+974 5512 3456", no doubled prefix); limits name 100, email 200, business 160; mobile rules. |
| C-B3 | 2 Service | One service / several services | Several services in one booking allowed where the API allows; red `*` on required choices. |
| C-B4 | 3 Where | Saved address | Its own access notes; no Google Maps link field; "Save this address" works or explains why not. |
| C-B5 | 3 Where | Another address | Starts empty; map picker with loader on "current location"; area from the pin; property type, rooms/bathrooms (required `*`), size "Up to 100000". |
| C-B6 | 3 Where | Change property type after typing a size | Answers that no longer apply are dropped; price still updates. |
| C-B7 | 4 Schedule | Days and windows | From `/availability`; closed days, "Full", "No team" (with other-companies link); offer badges only where the API sends `promo`; "next N days" from the API. |
| C-B8 | 5 Extras | Workers, materials, photos | Photo "+" → Camera/Gallery only (no video), up to the API limit, thumbnails with ✕, "Up to N photos"; notes ≤ limits. |
| C-B9 | 6 Review | Price | Lines and total equal `/estimate`; morning offer only where the server applies it; cash only ("Cash after the visit"); consent required. |
| C-B10 | Sent | Submit | Booking ref shown; photos upload with progress; offline mid-submit keeps the form. |
| C-B11 | Repeat | Second booking straight after | Clean form, no leftovers. |
| C-B12 | Fields | Every field's limits vs spec | Size ≤ 100000, floors ≤ 300, units, building name ≤ 100, notes ≤ 500/1000/2000 as served. |

### 1.5 Booking — inspection service (quotation)
| ID | Case | Expected |
|---|---|---|
| C-I1 | Book a plumbing/AC repair with problem places (several) and photos | Sent with no price ("Price by quotation"); photos uploaded. |
| C-I2 | After the partner books the site visit | Detail shows the site-visit card: date, time, technician. |
| C-I3 | After the inspection | Findings and inspection photos shown. |
| C-I4 | Quotation | Lines, materials, labour, VAT line, total add up; validity date. |
| C-I5 | Accept | **Confirmation sheet** with amount and "paid in cash after the visit"; status updates. |
| C-I6 | Decline | Reasons from the API, note ≤ limit, confirmation; status "Quotation declined". |
| C-I7 | Then | Work booked → assigned → in progress → completed as in 1.6. |

### 1.6 My bookings
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-K1 | Bookings | Upcoming / Active / Past tabs | Counts and items match the server; pull to refresh. |
| C-K2 | Booking detail | Any booking | Timeline with the right last date; answers ("1" not "1.0"); address titled by building/area (never "Other", no empty parts); team names; money lines incl. materials and VAT. |
| C-K3 | Reschedule | Inside / outside the allowed hours | Disabled inside the policy window (from the API); new time from availability. |
| C-K4 | Cancellation request | Reason required `*`, note | Fee text from the policy; company's answer shown when declined (needs C107). |
| C-K5 | Rate a visit | Completed booking | Stars, tags from `/app/config`, comment ≤ 1000. |
| C-K6 | Receipt | Completed + paid | Seller from the receipt, lines, cash paid, total. |
| C-K7 | Photos | After the team ends the job | Team photos visible, open full size. |

### 1.7 Shop
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-S1 | Shop home / category / search | Browse | Only if enabled; products, prices, tints from the API. |
| C-S2 | Product | Stepper | Shows the cart quantity; max per product from the API; "View cart" when in cart. |
| C-S3 | Cart | Change qty / remove | Totals update; delivery fee and free-over threshold from `/shop`. |
| C-S4 | Checkout | Address, delivery window, cash | Windows from `/shop/delivery`; past windows hidden; cash on delivery only; wording without card refunds. |
| C-S5 | Order placed | Submit | CS ref shown; cart empty afterwards. |
| C-S6 | Repeat | Second checkout straight after | Works; cart starts empty. |
| C-S7 | My Shop orders / order detail | Status | Accepted, driver assigned, on the way, delivered (photo), rejected (reason). |

### 1.8 Profile and settings
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-P1 | Profile | Overview | Name, phone "+974 5512 3456", distinct labels for Shop orders and support requests (EN/AR). |
| C-P2 | Personal details | Edit name; email | Email shown; "Not verified" + Enter code + Send email again when unverified; changes with code for email/mobile. |
| C-P3 | Change password | Wrong current / weak new / success | Errors under each field; success toast. |
| C-P4 | Addresses | Add (map pin + loader), edit, delete (confirm + loader), default | Limits zone 10 / street 60 / building 20; list refreshes. |
| C-P5 | Notification settings | Toggle | Saved to the server; survives relaunch. |
| C-P6 | Payments | — | Cash only; no card options shown. |
| C-P7 | Language | EN ↔ AR | Whole app switches; saved. |
| C-P8 | Legal | Terms / Privacy | Open in the browser from the API's URL (final texts needed: C27). |
| C-P9 | Delete account | Reason ≤ 500 | Sheet works; **do not confirm** on the test account. |

### 1.9 Support and notifications
| ID | Screen | Case | Expected |
|---|---|---|---|
| C-N1 | Help | FAQ, contact | FAQ by category from `/support`; phone/WhatsApp/hours only when set. |
| C-N2 | New support request | Type, description 5–2000, photos | Types from the API; photo picker rules; sent with ref. |
| C-N3 | Requests / request detail | Reply ≤ 2000 | Thread updates; pull to refresh. |
| C-N4 | Feedback | 10–1000 | Sent with toast. |
| C-N5 | Notifications inbox | Read, read all, tap | Opens the right booking/order; badge count updates. |
| C-N6 | Updates / offers | — | Only if the API has a feed; otherwise hidden. |

---

## 2. Partner app (`cleany-partner`) — admin

### 2.1 Launch and sign-in
| ID | Screen | Case | Expected |
|---|---|---|---|
| P-L1 | Splash | Cold start | Dark, no white flash (Android 12+ too). |
| P-L2 | Sign-in (first screen) | Notification prompt | Asked once on first launch. |
| P-L3 | Sign-in | Email / employee ID, password | `*` on both; email format checked under the field; "E" + digits for employees; wrong password message; keyboard Next works; loader hides the keyboard. |
| P-L4 | Sign-in | Language switch | Stays after sign-in. |
| P-L5 | Forgot password | — | Flow per API. |
| P-L6 | Launcher | Icon | Gold "Cleany PARTNER" icon, name "Cleany Partner". |

### 2.2 Home, orders, team
| ID | Screen | Case | Expected |
|---|---|---|---|
| P-H1 | Home | Totals | Waiting/today/completed counts from the API; greeting by time ("Hello" 00–05). |
| P-O1 | Orders | New / Current / History | Counts; cards start with the CLN ref, show type (service / inspection / delivery) and the one next action; search by ref/customer/area; paging. |
| P-O2 | Order detail | Any order | Customer, phone (+974 format), address (existing parts only), floor, access notes, **booked services with hours and amounts**, customer photos (framed), money, job log, duration (2.5 h stays 2.5 h, end 11:30). |
| P-O3 | Accept (normal service) | At a time | Sheet names the day ("Today, Sun 15 Nov"); only free times; offline keeps the choice. |
| P-O4 | Reject | Reason ≤ 500 | Danger style; confirmation. |
| P-O5 | Assign | Team needed N | **Search** by name/ID/title; free / busy / not trained; checkboxes; "Choose N more"; selected stay visible; offline keeps the selection. |
| P-O6 | Inspection order | New card | "Book a site visit"; visit slots from `/visit-slots`; inspector picker with search; after booking only the visit row + Change. |
| P-O7 | Quotation accepted | Book the work | Sheet titled "Book the work"; shows the customer's own day/time separately from the picked day; assign. |
| P-O8 | Declined / closed orders | — | Decline reason shown; Call/Copy/Maps hidden. |
| P-T1 | Team | List | Search + filter (free today / busy), employee ID, jobs today, same avatar colour everywhere, Arabic job titles. |
| P-N1 | Notifications | New order, assigned, accepted… | Tap opens the order; read all; no wallet/fee notices. |
| P-A1 | Account | Profile | Owner / Manager role; language; **Change password** (wrong current, rules 8–200 with a letter and a number, Discard changes? on ✕); sign out with confirm. |

### 2.3 Shop deliveries — admin (Cleany only)
| ID | Case | Expected |
|---|---|---|
| P-D1 | Shop orders list | New / current / past with counts; CS ref, customer, area, window, items, total, cash on delivery. Hidden for companies without Shop. |
| P-D2 | Shop order detail | Items with qty and prices, delivery fee, total, window, address, notes, timeline. |
| P-D3 | Accept / reject (reason) | Confirmation; customer sees the result. |
| P-D4 | Assign driver | Candidates with search, free/busy. |

## 3. Partner app — employee

| ID | Screen | Case | Expected |
|---|---|---|---|
| P-E1 | Sign-in | Employee ID + password | Works with keyboard Next. |
| P-E2 | My jobs | Active / Past | Day headers, "Next" pill, type label (service / inspection / delivery); "No active jobs" empty state; Past shows "Still to collect: QAR X" in the warning colour while owed. |
| P-E3 | Job detail | — | Customer + Call/Copy/Maps (hidden when finished); floor; access; services with hours (no amounts); team. |
| P-E4 | Start | Before / at the time | Locked with "Start opens Today, 8:00 AM" until `startOpensAt`; then Start (stays locked after success). |
| P-E5 | Timer | Running / overtime | "1 h 05 m / 2 h 30 m"; overtime "+9 m over the booked time" in warning colour. |
| P-E6 | End | Photos | "+" → Camera/Gallery, max 4, gallery limited to what's left, framed square thumbnails, resized; offline keeps photos. |
| P-E7 | Cash | Partial, then the rest | Empty/0 refused; above the balance asks to confirm; "Collect the rest"; job log "Cash collected · QAR …". |
| P-E8 | Inspection | Issue ≤ 1000, findings ≤ 4000, photos | Counters; errors above counters; scroll to first error. |
| P-E9 | Quotation | Work lines 1–30 × ≤ 300, materials (name ≤ 120, qty 1–10000, price ≤ 1,000,000), labour, duration 1–365 | Total > 0; confirmation sheet with the total large; "Back to edit" sends nothing; "Change the quotation" / "Send the change". |
| P-E10 | Delivery job | Picked up → On the way → Delivered (photo) → cash | Steps in order; confirmation for money; customer sees each step. |
| P-E11 | Notices | — | New job/assignment opens the job. |
| P-E12 | Account | Change password, language, sign out | As P-A1. |
| P-E13 | Repeat | Two jobs in a row | Second job starts clean. |

---

## 4. Cross-app end-to-end flows (run all four every release)

| ID | Flow | Steps | Check in the other app |
|---|---|---|---|
| E2E-1 | **Normal service** | Customer books (Sidra or Cleany) → admin accepts at a time → assigns team → employee Start → End with photos → cash partial → rest | Customer: confirmed with time, team names, in progress, completed, team photos, cash paid, receipt, rate. |
| E2E-2 | **Inspection service** | Customer books repair with photos → admin books site visit → employee inspection with photos + quotation → customer accepts (confirm) → admin books the work + assigns → employee Start → End → cash | Customer: site-visit card, findings, quotation with VAT, accepted, completed, receipt, rate. Partner: quotation accepted shows "Book the work". |
| E2E-3 | **Quotation declined** | As E2E-2 up to the quotation → customer declines with a reason | Partner admin sees the decline reason; no further actions. |
| E2E-4 | **Shop delivery** | Customer orders (cash on delivery) → admin accepts → assigns driver → driver picked up → on the way → delivered with photo → cash | Customer: each status with a notification, delivery photo, paid, receipt. Also: a second order **rejected** with a reason → customer sees it. |
| E2E-5 | **Cancellation request** | Customer requests cancellation → company answers | Partner sees the request; customer sees the answer (and fee per policy). |
| E2E-6 | **Reschedule** | Customer reschedules an upcoming booking | Partner sees the new time; employee job moves. |

### 4.1 Several at the same time (concurrency)

| ID | Case | Expected |
|---|---|---|
| CC-1 | Customer sends 3 bookings at the same moment (different services/days) | All created, distinct refs, correct prices. |
| CC-2 | 2 bookings for the same company, day and window with limited capacity | The server accepts only what fits and refuses the rest with a clear message; never over-books; availability updates. |
| CC-3 | Double tap "Send request" / identical booking sent twice | Only one booking (button disabled while sending; server idempotency). |
| CC-4 | 3 Shop checkouts at the same moment | Distinct CS refs, right totals and fees each. |
| CC-5 | Same product at the per-product max in 2 parallel checkouts; double tap "Place order" | Max/stock rules hold; only one order per tap. |
| CC-6 | Two admins accept the same order at the same moment | Exactly one wins; the other sees a clear "already accepted" message and the screen refreshes. |
| CC-7 | Same employee assigned to two overlapping jobs in parallel | The clash is refused or clearly flagged. |
| CC-8 | Driver taps a delivery step twice / two devices | Idempotent, clean message, no double step. |
| CC-9 | 10 parallel loads of bookings, Shop orders, admin orders | Consistent data, no server errors. |

Notifications: for every step above, the other side gets a push/inbox notice that opens the right screen (needs Firebase, B1).

---

## 5. Release checklist (both apps)

| ID | Check |
|---|---|
| R1 | `flutter analyze`: 0 errors, 0 warnings. `flutter test -j 2`: all green (record the count). |
| R2 | Release AAB builds and is signed with the upload key; version code higher than the last upload. |
| R3 | `SAMPLE_DATA=false` in every env file; the "no sample import on the API path" test passes. |
| R4 | Permissions: only what's used (customer: internet, notifications, camera/photos via picker, location; partner: internet, notifications). |
| R5 | iOS: display name, usage texts EN + AR, bundle id confirmed (partner id typo open). |
| R6 | Firebase files for both packages (push, Crashlytics). |
| R7 | Terms and Privacy final texts live (C27). |
| R8 | Store assets: icon 512, feature graphic, screenshots without test data. |
