# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 16 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.

## Customer app: still not fixed (checked live, 16 Nov)

We checked every customer item again on the live customer API on 16 November (afternoon, test customer, read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🔴 | **C152** | **38 of 50 services have no free time in the next 14 days**, for every company offering them (`/availability`, `days=14`, the estimate's own hours and team): res_postfinish, all com_* (5), deep_upholstery, off_regular, off_deep, all fm_* (4), ac_gas, ac_install, ac_duct, all el_* (4), all gr_* (8), all pc_* (5), all ot_* (5): every open window answers `no_team`. Bookable: res_regular, res_move, deep_home, deep_kitchen, deep_bath, ac_service, ac_repair and all 5 pl_*. Also: Cleany's evening (4–8 PM) is `no_team` on all 14 days, even for res_regular. | Trained staff and working hours for these services (and Cleany's evenings), or switch them off so customers don't see services they can't book. |
| 🔴 | **B1** | Can't be seen from the API: the device is registered (`GET /devices`: `pushEnabled: true`). | Configure FCM (service account for `cleany-ea0f7`, iOS APNs key) and send a push for every notice; tell us when, and we test on a phone. |
| 🟠 | **C153** | Partly. Long Cleany visits now fit a morning (res_regular + res_move 8.5 h × 1 and deep_home + deep_kitchen 8.5 h × 1: 10 free mornings each). But Cleany is still `maxWorkers: 1`, so a big home is priced as one very long visit: res_regular + res_move, 4 rooms / 3 baths → `/estimate` 15 h × 1 worker, and `/availability` with those hours answers `VALIDATION_ERROR` "Hours ≤ 12" (the catalog's `maxVisitHours` is 10). | More than one Cleany cleaner per type (so `/estimate` splits the hours), or have `/estimate` keep within `maxVisitHours` (or answer "quotation") instead of pricing a visit no day can take. |
| 🟠 | **C150** | Partly. A newly answered request is right (CLN-40016, decided 16 Nov 08:17: `cancelReason` "mistake"). Older ones still carry the company's words: CLN-40042 and CLN-40043 (chose `plans`, `cancelReason` "Cancelled as asked - QA …"), CLN-40036, CLN-40037 / CLN-40047 ("Cancelled at the customer's request"), CLN-40014, 40017, 40018, 40019 ("QA concurrency test"). | Fix the bookings cancelled before the change: the customer's reason in `cancelReason`, the company's words only in `cancellation.companyNote`. |
| 🟠 | **C143** | Partly. Done: CS-2026-0148 cancelled, CLN-40016 cancelled. Still open: SR-1002 (`/support-requests`: `open`) and CLN-40039 (Najma, `received`, cancellation `pending` since 15 Nov). | Close SR-1002 and accept CLN-40039's cancellation. |
| 🟡 | **C156** | Partly. The old stale bookings are gone; CLN-40058 is still `quote_sent` for a 15 Nov visit (yesterday). | Close or move it. |
| 🟡 | **C159** | Not fixed, new rows: CLN-40048 `completedAt` 8 Nov but its `completed` event is 4 Nov; CLN-40049 14 Nov vs event 10 Nov. | Seed `events[]` with the booking's own times. |
| 🟡 | **C135** | Not fixed: CLN-40011 `instructions` = "Ask tQA test booking". | Fix the seed text. |
| 🟡 | **C151** | Partly. The receipt's address is now sent in parts (no repeated area). Sidra's `company.address` still ends in lowercase: "Al Sadd Street, Building 12, doha". | Capitalise it ("Doha"). |
| 🟡 | **C154** | No answer yet: com_facade, com_hospital and deep_upholstery still have no `estimate` while their categories are `pricing: estimate`. | Confirm they're priced by quotation on purpose. |
| 🟡 | **C145, C146** | Can't check: none of the 14 Shop orders is accepted, packed or out for delivery. Seen: `driver {name}` on delivered orders; `tracking.late` is now sent (`false` on all), but isn't in the spec. | Nothing for now; add `tracking.late` (and the new `eta`) to the spec. We'll check on the next order. |
| 🟡 | **C141** | Can't check without placing an order. | Nothing for now. |
| 🟡 | **C128** | Can't check: CLN-40010 is no longer on the test account. | Tell us if it was fixed or removed. |
| 🟡 | **C109, C157** | 0 of 50 services have a `summary`, `description`, `included`, `excluded` or `teamSize`. | Dashboard content (Cleany's team). |
| 🟡 | **C37** | Partly: all 11 categories now have a photo. Still `photo: null` on 50 of 50 services, 18 of 18 Shop products and 6 of 6 Shop categories. | Dashboard content (Cleany's team). |
| 🟡 | **C116** | 0 of 12 areas have an outline (`/areas`: `bounds`, `boundary`, `center` all null). | Dashboard content (Cleany's team). |
| 🟡 | **C108, C110** | `/catalog` `families` have no subtitle or photo; `booking.policy.confirmationNote` is null. | Dashboard content (Cleany's team). |
| 🟡 | **C118** | Partly: Cleany's page now has badges (verified, insured), languages and `partnerSince`; `about` is empty. | Fill "about" (Cleany's team). |
| 🟡 | **C18** | Sidra and Najma: only the "verified" badge, `languages: []`. | Dashboard content (Cleany's team). |
| 🟡 | **C53** | `GET /app/version`: `minVersion`, `latestVersion` and `storeUrl` are null. | Set them once the apps are in the stores. |
| 🟡 | **C158** | Owner action (Google Cloud), not visible from the API. | Restrict the Maps key. |

## Partner app: still not fixed (checked live, 16 Nov)

We checked every partner item again on the live partner API on 16 November (afternoon; ops@sidra.qa, desk@sidra.qa, ops@cleany.qa, E1001–E1004; read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟠 | **P57** | Not fixed, and more of them: 14 notices in 5 logins name one order but carry another order's `bookingId` (re-seeding reused the ids). E.g. E1004 `quote_declined` "CLN-40008" → CLN-40058; E1004 `visit_assigned` / `quote_accepted` / `job_assigned` "CLN-40010" → CLN-40059; E1001 and E1002 `job_assigned` "CLN-40001" → CLN-40052 and "CLN-40002" → CLN-40055; ops@cleany.qa `quote_accepted` "CLN-40033" → CLN-40057; ops@sidra.qa `review_added` "CLN-40025" and "CLN-40005" → CLN-40049. Tapping them opens the wrong order. | Delete the stale notices (admins and team members), and keep ids unique when re-seeding. |
| 🟠 | **P60** | Not fixed: `GET /shop/orders/{id}/candidates` (CS-2026-0155, 0153, 0148) has no `jobTitleAr` (Rahul Nair, Ana Reyes), while `/team` and `/orders/{id}/candidates` have it ("فني", "قائدة الفريق"). | Add `jobTitleAr` to the Shop driver candidates. |
| 🟡 | **P58** | Not fixed: English `message` is still the raw validator text: `GET /orders?pageSize=500` → "pageSize: Number must be less than or equal to 100" (Arabic is fine: "pageSize: يجب ألا يزيد على 100"). `GET /orders/{id}/visit-candidates` without `start` → "Some information is missing or invalid." with no `field`. | Plain English ("Up to 100."), no field name in `message`; always send `field`. |
| 🟡 | **P59** | Not fixed: the `/orders` row schema still lacks `cancelPending`, `paymentStatus`, `area`, `endAt`, `immediate` (all sent), and types `hours` and `total` as integer (CLN-40019 sends 2.5 and 122.5). | Add the fields; type `hours` and `total` as `number`. |
| 🟡 | **P62** | Not fixed: CLN-40036 has `rescheduled: 1` on `GET /orders/{id}`, but its `/orders` row has neither `rescheduled` nor `movedFrom`. | Add `rescheduled` and `movedFrom` to the rows. |
| 🟡 | **P61** | Not fixed: `declineReasonName` is not in the spec (nor `declineReasonKey`). No declined quotation on the live server to look at. | Send `declineReasonName {en, ar}` with the key, as `cancellation.reasonName`, and document both. |
| 🟡 | **P50** | Partly. New notices are 12-hour ("CLN-40040, Wed 18 Nov, 4:00 PM", "4:00 م"). Notices made before 16 Nov keep 24-hour English ("CLN-40036, Thu 19 Nov, 12:00", "CLN-40010, Mon 16 Nov, 16:00"), and their Arabic has a leading zero ("04:00 م", new ones "2:00 م"). | Re-word or remove the older notices. |
| 🔴 | **B1** | Can't check from the API. The spec now says every notice is pushed within a minute, with `noticeId` in the push `data`. | Tell us when it's live; we test on a phone (admin and team logins). |
| 🟡 | **P51** | Can't check without two parallel writes. The spec now says accept, assign and site-visit booking run one at a time per company. | Nothing; we'll test it on the next test round. |
| 🟡 | **P52** | Can't check without repeating a write. The spec says a repeated step answers 200; `WRONG_STEP` now reads "This step isn't open for this order now." (no web wording). | Nothing; we'll test it on the next test round. |
| 🟡 | **P49** | Can't check without recording a payment. `AMOUNT_TOO_HIGH` is in the spec. | Nothing; we'll test it on the next job. |
| 🟡 | **P30** | Can't check without sending a quotation. The spec says `field` (e.g. `materials[1].price`) and an Arabic `message`. | Nothing; we'll test it on the next quotation. |
| 🟡 | **P36** | Can't check: no order is `quote_accepted` on the live server (CLN-40058 is `quote_sent`). The spec now describes the right days and window. | Nothing; we'll test it on the next accepted quotation. |
| 🟡 | **P43** | Can't check: `items[].photo` is sent but `null` on every Shop order and delivery, because none of the 18 products has a photo (C37). | Add product photos (Cleany's team); we'll check after. |

## Start here: the most important items

We re-checked these on the live servers on 16 November. Full details for each number are in the sections below.

| | # | What to do | Why it matters |
|---|---|---|---|
| 🔴 | **B1** | **Push notifications are not sent.** Both apps register their device with Firebase project `cleany-ea0f7` (apps `com.sayndtech.cleany` and `com.sayndtech.cleanypartner`); the customer's device shows `pushEnabled: true` on `GET /devices`, and the server creates every notice, but no FCM message is sent. Add the Firebase service account (Project settings → Service accounts → Generate new private key) to the server and send FCM for every notice; upload the iOS APNs key (.p8) in Firebase → Cloud Messaging. | Neither app receives push notifications |
| 🔴 | **C152** | 38 of the 50 types answer `no_team` on every day for every company (list in C152). | Most services can never be booked |
| 🟠 | **C153** | Cleany has one skilled worker per cleaning type (`maxWorkers: 1`): a big home is priced as one visit longer than `/availability` accepts. | Big Cleany cleanings can't be booked |
| 🟠 | **C143** | Clean up test leftovers: close SR-1002 (QA support request) and CLN-40039 (Najma, pending cancellation). | Test data in the live system |
| 🟠 | **P57** | 14 partner notices open the wrong order (re-seeding reused booking ids); delete them. | Tapping a notice opens another order |
| 🟠 | **P60** | Shop driver candidates have no `jobTitleAr`. | Arabic shows English job titles |
| 🟡 | **C109, C116, C37, C108, C110, C118** | Dashboard content for Cleany's team: service summaries and what's included, area outlines, photos (services, products, Shop categories), family subtitles, the confirmation note, Cleany's "about". | Until filled, those parts of the apps stay hidden |
| 🟡 | the rest | Smaller items: documentation, wording, seed data, Arabic names (sections 2–4). | Polish and clarity |

---

## 1. Blocking our testing (P1)

| # | Server | Needed |
|---|---|---|
| C152 | customer | **38 of the 50 types can never be booked for a date.** `GET /availability` (14 days, the estimate's own hours and team, QA 16 Nov afternoon) answers `no_team` on every open window for every company that offers them: res_postfinish, com_shop, com_restaurant, com_building, com_facade, com_hospital, deep_upholstery, off_regular, off_deep, fm_integrated, fm_soft, fm_hard, fm_pools, ac_gas, ac_install, ac_duct, el_power, el_lights, el_sockets, el_wiring, gr_carpentry, gr_painting, gr_aluminium, gr_floors, gr_ceilings, gr_civil, gr_appliance, gr_other, pc_general, pc_bedbugs, pc_rodents, pc_termites, pc_flying, ot_hospitality, ot_carwash, ot_babysitting, ot_parking, ot_other. Bookable: res_regular (Cleany, Najma, Sidra), res_move (Cleany, Sidra), deep_home (Cleany, Najma, Sidra), deep_kitchen, deep_bath, ac_service, ac_repair, pl_leak, pl_block, pl_heater, pl_fixtures, pl_pump. Cleany's evening window (4–8 PM) is `no_team` on every day for every type. Give Cleany (and the partners) staff with these skills, or hide the types. |
| C153 | customer | **Cleany has one skilled worker per cleaning type** (`maxWorkers: 1` in every Cleany `/estimate`). Long visits now fit a morning (res_regular + res_move 8.5 h × 1: 10 free mornings in 14 days), but a big home is priced as one visit no day can take: res_regular + res_move, 4 rooms / 3 baths → `/estimate` 15 h × 1, and `/availability?hours=15` answers `VALIDATION_ERROR` "Hours: Number must be less than or equal to 12" (`booking.maxVisitHours` is 10). Add Cleany cleaners (so the hours are split over a team), or keep `/estimate` within `maxVisitHours` (or answer "quotation"). |
| C143 | live server | **Clean-up:** close SR-1002 (QA support request "The app", still `open`) and accept CLN-40039's pending cancellation (Najma, QA test, "Booked by mistake", pending since 15 Nov). CS-2026-0148 and CLN-40016 are done, thank you. |

---

## 2. The server does something wrong (P2)

| # | Server | Endpoint | What happens → what's needed |
|---|---|---|---|
| P51 | partner | `POST /orders/{id}/assign`, Shop driver assign | **Not safe against simultaneous requests (15 Nov):** two parallel assigns of one employee to overlapping visits both succeeded (CLN-40014 + CLN-40018, Joy Mendoza, 22 Nov 13–15). The spec now says these run one at a time per company; not re-tested yet (needs parallel writes). |
| P52 | partner | repeated steps | A step already done answered 400 `WRONG_STEP` "…Refresh the page…". The spec now says it answers 200 with the order, and the wording is plain now; not re-tested yet (needs a write). |
| P36 | partner | `/orders/{id}/slots` | For a `quote_accepted` order (CLN-40010) the slots ignored the customer's day and time of day. The spec now describes the right days and window; no `quote_accepted` order on the live server to check. |

---

## 3. Missing or unclear fields

### Customer API (`app-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| C150 | `booking.cancelReason` | Right for requests answered since the fix (CLN-40016: "mistake"); still the company's words on the older ones (CLN-40014, 40017, 40018, 40019, 40036, 40037, 40042, 40043, 40047). Correct those too: the customer's reason in `cancelReason`, the note only in `cancellation.companyNote`. | P3 |
| C159 | `GET /bookings/{id}` `events` | Seed dates still disagree: CLN-40048 `completedAt` 8 Nov, `completed` event 4 Nov; CLN-40049 14 Nov vs 10 Nov (the timeline shows the event's date). Make `events[]` agree with the booking's own times. | P3 |
| C156 | live data | **Stale test data:** CLN-40058 is still `quote_sent` for a 15 Nov visit. Please close or move it. | P3 |
| C135 | seed `CLN-40011` | `instructions` still "Ask tQA test booking". | P3 |
| C151 | `GET /bookings/{id}/receipt` | Address fixed. Sidra's `company.address` reads "Al Sadd Street, Building 12, doha": capitalise "Doha". | P3 |
| C154 | `/catalog` types | `com_facade`, `com_hospital` and `deep_upholstery` have no `estimate` (priced by quotation) although their categories are `pricing: estimate`. Please confirm that's intended; the app shows "Price by quotation" for them. | P3 |
| C145 | `GET /shop/orders/{id}` `driver` | Send `driver {name, phone}` as soon as one is assigned (packed). Not checked yet: no order is packed or out for delivery (delivered orders do show `driver.name`). | P3 |
| C146 | `GET /shop/orders/{id}` late | `tracking.late` is now sent (`false` on all 14 orders) but isn't in the spec: document it with the new `eta`/`etaMin`. Not seen `true` yet (no order out for delivery). | P3 |
| C141 | `POST /shop/orders` | Remove only the ordered lines from the cart. Reported done; not checked (needs an order). | P3 |
| C128 | seed `CLN-40010` | Events showed the inspection before the site visit. CLN-40010 is no longer on the test account: tell us if it was fixed or removed. | P3 |

### Partner API (`partner-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| P57 | notices (seed) | 14 notices in 5 logins name one order but carry another order's `bookingId` (re-seeding reused the ids): E1004 "CLN-40008" → CLN-40058, "CLN-40010" (3 notices) → CLN-40059, "CLN-40033" → CLN-40057; E1001/E1002 "CLN-40001" → CLN-40052, "CLN-40002" → CLN-40055; ops@cleany.qa "CLN-40033" → CLN-40057, "CLN-40004" → CLN-40050; ops@sidra.qa "CLN-40025", "CLN-40005" → CLN-40049. Delete stale notices when re-seeding, or keep ids unique. | P3 |
| P60 | `/shop/orders/{id}/candidates` | Only `jobTitle` is sent: add `jobTitleAr`, as on `/orders/{id}/candidates` and `/team` (Arabic shows the English title in the driver picker). | P3 |
| P58 | validation messages (`VALIDATION_ERROR`) | English `message` is the raw validator text: "pageSize: Number must be less than or equal to 100" (Arabic is fine: "pageSize: يجب ألا يزيد على 100"). Plain words in English too ("Up to 100."), without the field name (the app shows it under the field from `field`). `GET /orders/{id}/visit-candidates` without `start` answers "Some information is missing or invalid." with no `field`. | P3 |
| P59 | `GET /orders` row schema | Rows send `cancelPending`, `paymentStatus`, `area`, `endAt` and `immediate`, which aren't in the row schema; `hours` and `total` are typed integer but 2.5 / 122.5 are sent. Add the fields and type them `number`. (The app reads them all.) | P3 |
| P62 | `GET /orders` rows | No reschedule data on list rows (CLN-40036: `rescheduled: 1` on the detail only): the card can't say "Moved by the customer". Add `rescheduled` (count) and `movedFrom` (the previous start or day) to the rows. | P3 |
| P61 | `quotes.final.declineReasonKey` | Sent as a key only (`price`, `time`, `other_co`, `not_needed`, `other`), and not in the spec. Send the name too (`declineReasonName {en, ar}`), as `cancellation.reasonName`, so a new reason shows in words without an app update. | P3 |
| P50 | Notice texts | New notices are 12-hour, thank you. Notices made before 16 Nov still read 24-hour in English ("CLN-40036, Thu 19 Nov, 12:00", "CLN-40010, Mon 16 Nov, 16:00") and have a leading zero in Arabic ("04:00 م"). Re-word or remove them. | P3 |
| P49 | `/staff/jobs/{id}/payment` | `AMOUNT_TOO_HIGH` is in the spec; not checked live yet (needs a payment). | P2 |
| P30 | `/final-quote` errors | The spec now promises `field` (`materials[1].price`) and Arabic; not checked live yet (needs a quotation). | P3 |
| P43 | Shop item photos | `items[].photo` is sent but `null` on every Shop order and delivery, because no product has a photo yet (C37). We'll check once products have photos. | P2 |

---

## 4. Cleany's team (dashboard content, no code)

These fields exist in the API but are empty on the live server, so the apps hide them.

| # | Needed |
|---|---|
| C157 | Every one of the 50 types has an empty `summary`, `description`, `included`, `excluded`, `photo: null` and `teamSize: null` on `/catalog`, so a service page shows only its name (see C109, C37). |
| C158 | **Owner action:** `GOOGLE_MAPS_KEY` ships inside the app. Restrict it in Google Cloud to the Android package `com.sayndtech.cleany` with the upload and Play signing SHA-1, and the iOS bundle id. |
| B1 | **Push (P1):** both apps register FCM tokens (customer `GET /devices` shows the device, `pushEnabled: true`) and the server creates every notice (`order_new`, `booking_confirmed`, `cancel_requested`…), but no FCM message is sent. Configure the server's FCM service account for Firebase project `cleany-ea0f7` (apps `com.sayndtech.cleany`, `com.sayndtech.cleanypartner`) and the iOS APNs key. |
| C109 | Each service's summary, what's included / not included, and team size |
| C37 | Photos: services (0 of 50), Shop products (0 of 18) and Shop categories (0 of 6). The 11 service categories have theirs, thank you. |
| C108 | A short line (and icon/photo) under each service family |
| C110 | The booking confirmation note ("the company confirms within…") |
| C116 | The area outlines (`bounds` / `boundary`) |
| C118 | Cleany's own company page: `about` (badges, languages and since are there now) |
| C18 | The partner companies' badges and languages |
| C53 | App minimum and latest versions, and the store links |
