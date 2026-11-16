# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 16 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.


> **Done and checked live (15 Nov):** P34 demo data re-seeded · P45 `values.shopPaymentMethods` (cash only) · P47 `money.services` + `money.materials` on bookings. · **Partner, checked live 15 Nov (ops@cleany.qa, E1003, E1004; read-only):** P26 `jobTitleAr` on `/team`, `/orders/{id}` `team`, candidates and `/staff/me` · P38 `employeeId` on `/orders/{id}/candidates` · P39 `GET /team?q&page&pageSize` (`total`, `pages`) · P44 `company.shop` on `GET /me` · P47 `money.services` + `money.materials` add up to `subtotal` (CLN-40011: 100 + 25 = 125) · P48 `lines[].done: true` after completion (CLN-40011, CLN-40024). The app uses them all (the `/team` lookup for employee IDs and the Shop probe stay only as fallbacks). **Partner, 16 Nov (QA part A):** P19 field limits now in the spec on every body (the app follows them; still open: the employee ID format) · P23 `money` on `/staff/jobs` rows. In the spec, adopted, not yet seen live (needs a write or data we don't have): P40 shop candidates' `employeeId`, P42 `delivery.visit {id, ref, status, startAt}`, P49 `AMOUNT_TOO_HIGH`, P51/P52 repeated steps answer 200. Thank you!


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

## Start here: the most important items

We re-checked these on the live servers on 16 November. Full details for each number are in the sections below.

| | # | What to do | Why it matters |
|---|---|---|---|
| 🔴 | **B1** | **Push notifications are not sent.** Both apps register their device with Firebase project `cleany-ea0f7` (apps `com.sayndtech.cleany` and `com.sayndtech.cleanypartner`); the customer's device shows `pushEnabled: true` on `GET /devices`, and the server creates every notice, but no FCM message is sent. Add the Firebase service account (Project settings → Service accounts → Generate new private key) to the server and send FCM for every notice; upload the iOS APNs key (.p8) in Firebase → Cloud Messaging. | Neither app receives push notifications |
| 🔴 | **C152** | 38 of the 50 types answer `no_team` on every day for every company (list in C152). | Most services can never be booked |
| 🟠 | **C153** | Cleany has one skilled worker per cleaning type (`maxWorkers: 1`): a big home is priced as one visit longer than `/availability` accepts. | Big Cleany cleanings can't be booked |
| 🟠 | **P50** | Partner notice texts use 24-hour times ("Tue 17 Nov, 12:00"); please use 12-hour with AM/PM ("12:00 PM") in English and Arabic. | Times read wrong in notifications |
| 🟠 | **C143** | Clean up test leftovers: close SR-1002 (QA support request) and CLN-40039 (Najma, pending cancellation). | Test data in the live system |
| 🟠 | **P54** | No way to record cash later for a delivered Shop order that wasn't paid; add a collect step and `can.collect`. | The driver can't record the payment afterwards |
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
| P51 | partner | `POST /orders/{id}/assign`, Shop driver assign | **P1: not safe against simultaneous requests.** Two parallel assigns of one employee to overlapping visits both succeed (CLN-40014 + CLN-40018, Joy Mendoza, 22 Nov 13–15); one after the other is refused (`MEMBER_NOT_FREE`). Make the check + write atomic (lock/transaction per staff member or an exclusion constraint). Driver assign: last write wins, the other answer is stale. |
| P52 | partner | repeated steps | A step already done (accept, picked-up) answers 400 `WRONG_STEP` "…Refresh the page…"; answer 200 with the order when the state already holds; no web wording. |
| P53 | partner | `/shop/orders/{id}/candidates` | Carry each member's employee code (`employeeId`, as P40): the app now joins it from `GET /team` (`login.employeeId`) by id, one extra call per picker; same for `/orders/{id}/candidates` and `/visit-candidates` (P38). |
| P54 | partner | Shop: delivered, not paid | After `/delivered {collected: false}` (CS-2026-0144) the order stays `delivered` with `payment.status: due` and there is no way to record the cash later. Add a collect-later step (e.g. `POST /staff/deliveries/{id}/payment {method: cash}` for the driver and/or the admin) and `can.collect`; the app shows "Not paid · QAR X due" meanwhile. |
| P55 | partner | `/notices`, `/staff/notices` | Mark ONE notice read: `POST /notices/{id}/read` and `POST /staff/notices/{id}/read` (today only read-all); send the notice `id` in the push `data` (`noticeId`), so a tapped push marks only its notice read. |
| P56 | partner | `GET /orders/{id}` `cancellation.reason` | Sent as a key (`plans`, `mistake`, `time`, `price`, `other`): send `reasonName {en, ar}` too, so a new reason shows in words without an app update. |
| P24 | partner | `PUT /staff/me/password`, `POST /me/password` | Accepts `abcdefgh`. Enforce 8–200 with a letter and a number, answer `WEAK_PASSWORD`. |
| P32 | partner | order `can.start` | `true` before `startOpensAt` (CLN-40001). Should be `false` until then. |
| P33 | partner | `quotes.final` | CLN-40008: amount 357 but lines 340 with `vatRate` 0. Please send `subtotal`, `vat`, `vatRate`, `total` that agree, and say whether `parts` is a list or a number. |
| P29 | partner | order `can.scheduleVisit` | Stays `true` after the visit is booked; set it `false` on `visit_scheduled`. Also give `/orders` rows the visit time (`visitAt`). |
| P27 | partner | notices | Admins get notices about wallet transfers and the 15 % order fee. The app has neither: please don't send them to partner logins. |
| P35 | partner | `GET /me` | Two language fields; keep one (`user.lang`). |
| P31 | partner | `/final-quote` | Took a total of QAR 1,000,000,000. Please set and document a maximum. |
| P36 | partner | `/orders/{id}/slots` | For a `quote_accepted` order (CLN-40010) the slots ignore the customer's preferred day and time of day (no today, `window: null`). Offer the customer's day and window, as for a new order. |
| P37 | partner | `/orders/{id}/slots` | An `immediate` order is offered times outside its morning window: confirm intended (immediate = any time today?) and document it. |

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
| P30 | `/final-quote` errors | Name the material row (`materials[1].price`) and answer in Arabic with `Accept-Language: ar`. | P3 |
| P25 | `/final-quote` | Decimals are accepted for `qty` and `duration.value`: should they be whole numbers? | P3 |
| P20 | orders, jobs | Always send `createdAt`, `doneAt` (done jobs), `preferredDate` (orders). | P3 |
| P21 | `/services`, orders | A service `icon` key; confirm money is always QAR and times are Qatar time. | P3 |
| P22 | `/orders/{id}/slots` | How far ahead an order can be accepted when no days are listed. | P3 |
| P28 | `/team` | Document `login.employeeId`. | P3 |
| P40 | `/shop/orders/{id}/candidates` | Add `employeeId` to each member, so the driver search can match IDs (today name, job title, phone). | P3 |
| P41 | `/staff/deliveries/{id}/delivered` | No cash amount: `collected` is all or nothing (the app asks "collected QAR X? yes / no"). Confirm; if part payments must be allowed, take `amount`. | P2 |
| P42 | `/shop/orders*`, `/staff/deliveries/*` | Document `delivery.visit` (with-visit orders): the app reads `{bookingId, ref, start}`. | P3 |
| P43 | Shop item photos | Live orders CS-2026-0141…0144 have `items[].photo: null`. Send each item's product image URL (`photo {small, medium, large}`) on `GET /shop/orders/{id}` and `GET /staff/deliveries/{id}` items (and the visit job's `shopOrders[]` if possible): the admin's order detail and the driver's delivery page show it as a thumbnail, full size on tap. A public CDN URL, or an API file URL the signed-in token can read. | P2 |
| P46 | `/staff/jobs` delivery rows | Add `customer.phone` and `delivery.type` to the rows (the row needs a detail call to call the customer). | P3 |
| P49 | `/staff/jobs/{id}/payment` | Overpayment is accepted with no cap (CLN-40001 balance −18): cap the amount at the balance (`AMOUNT_TOO_HIGH`) or document an adjust / refund path. | P2 |
| P50 | Notice texts | **Still 24-hour, 15 Nov:** `GET /staff/notices` (E1003, `Accept-Language: en`) `job_assigned` "CLN-40021, Sun 15 Nov, 15:45: you're on the team."; E1004 "CLN-40033, Tue 17 Nov, 12:00: …" (no AM/PM); `ar` mixes formats: "CLN-40021، 15/11 15:45: …" and "CLN-40011، الأحد، 15 نوفمبر، 09:00 ص: …". Use one 12-hour format per language ("3:45 PM", "3:45 م") with the day name, as the delivery notices already do ("Sun 15 Nov, 10 AM–2 PM"). | P3 |
| P57 | notices (seed) | Two Cleany notices point at the wrong order: `quote_declined` "CLN-40008" and `quote_accepted` "CLN-40010" carry `bookingId`s (…8203-000000000008 / …0010) that now belong to CLN-40034 (quote_sent) and CLN-40035 (received): re-seeding reused the ids. Delete stale notices when re-seeding, or keep ids unique. | P3 |
| P58 | validation messages (`VALIDATION_ERROR`) | English `message` is the raw validator text: "reason: String must contain at most 500 character(s)" (Arabic is fine: "reason: 500 حرفًا على الأكثر"). Plain words in English too ("Up to 500 characters."), without the field name (the app shows it under the field from `field`). | P3 |
| P59 | `GET /orders` row schema | Rows send `cancelPending`, `paymentStatus`, `area`, `endAt` and `immediate`, which aren't in the row schema; `hours` and `total` are typed integer but 2.5 / 122.5 are sent. Add the fields and type them `number`. (The app reads them all.) | P3 |
| P60 | `/shop/orders/{id}/candidates` | Only `jobTitle` is sent: add `jobTitleAr`, as on `/orders/{id}/candidates` and `/team` (Arabic shows the English title in the driver picker). | P3 |
| P61 | `quotes.final.declineReasonKey` | Sent as a key only (`price`, `time`, `other_co`, `not_needed`, `other`); the app words it with its own labels. Send the name too (`declineReasonName {en, ar}`), as P56 for cancellation reasons, so a new reason shows in words without an app update. | P3 |
| P62 | `GET /orders` rows | No reschedule data on list rows (CLN-40036): the order page shows "Moved by the customer from …" from the detail, but the card can't. Add `rescheduled` (count) and `movedFrom` (the previous start or day) to the rows. | P3 |

---

## 4. Cleany's team (dashboard content, no code)

These fields exist in the API but are empty on the live server, so the apps hide them.

| # | Needed |
|---|---|
| C157 | Every one of the 50 types has an empty `summary`, `description`, `included`, `excluded`, `photo: null` and `teamSize: null` on `/catalog`, so a service page shows only its name (see C109, C37). |
| C158 | **Owner action:** `GOOGLE_MAPS_KEY` ships inside the app. Restrict it in Google Cloud to the Android package `com.sayndtech.cleany` with the upload and Play signing SHA-1, and the iOS bundle id. |
| B1 | **Push (P1):** both apps register FCM tokens (customer `GET /devices` shows the device, `pushEnabled: true`) and the server creates every notice (`order_new`, `booking_confirmed`, `cancel_requested`…), but no FCM message is sent. Configure the server's FCM service account for Firebase project `cleany-ea0f7` (apps `com.sayndtech.cleany`, `com.sayndtech.cleanypartner`) and the iOS APNs key. |
| B6 | **Partner, with P26:** `jobTitleAr` is empty for Grace Wanjiru on `/team`, candidates and `/staff/me`: the app shows the English title in Arabic. Fill `jobTitleAr` for every member. |
| C109 | Each service's summary, what's included / not included, and team size |
| C37 | Photos: services (0 of 50), Shop products (0 of 18) and Shop categories (0 of 6). The 11 service categories have theirs, thank you. |
| C108 | A short line (and icon/photo) under each service family |
| C110 | The booking confirmation note ("the company confirms within…") |
| C116 | The area outlines (`bounds` / `boundary`) |
| C118 | Cleany's own company page: `about` (badges, languages and since are there now) |
| C18 | The partner companies' badges and languages |
| C53 | App minimum and latest versions, and the store links |
