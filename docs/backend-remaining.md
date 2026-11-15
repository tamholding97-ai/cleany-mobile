# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 15 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.


> **Done and checked live (15 Nov):** C27 Terms and Privacy v2 · C117 support contact and 15 FAQs · C134 forgot password no longer reveals accounts · P34 demo data re-seeded · C120 cash only · C129 sign-up mobile prefix. · **Customer, checked live 15 Nov:** C130 `{company}` in the form's notes · C132 Shop `statusLabel` · C136 `POST /auth/change-password` · C140 `limits.files: 4` · C142 `ALREADY_CANCELLED` · P45 `values.shopPaymentMethods` (cash only) · P47 `money.services` + `money.materials` on bookings. · **Partner, checked live 15 Nov (ops@cleany.qa, E1003, E1004; read-only):** P26 `jobTitleAr` on `/team`, `/orders/{id}` `team`, candidates and `/staff/me` · P38 `employeeId` on `/orders/{id}/candidates` · P39 `GET /team?q&page&pageSize` (`total`, `pages`) · P44 `company.shop` on `GET /me` · P47 `money.services` + `money.materials` add up to `subtotal` (CLN-40011: 100 + 25 = 125) · P48 `lines[].done: true` after completion (CLN-40011, CLN-40024). The app uses them all (the `/team` lookup for employee IDs and the Shop probe stay only as fallbacks). In the spec, adopted, not yet seen live (needs a write or data we don't have): P40 shop candidates' `employeeId`, P42 `delivery.visit {id, ref, status, startAt}`, P49 `AMOUNT_TOO_HIGH`, P51/P52 repeated steps answer 200. Thank you!

---

## 1. Blocking our testing (P1)

| # | Server | Needed |
|---|---|---|
| C143 | live server | **Clean-up:** CS-2026-0148 (QA test, packed, on E1003's list for Sat 21 Nov, QAR 80) can't be cancelled or rejected: please void it. CLN-40016 (Najma, QA test) has a pending cancellation and no Najma admin login: please accept or void it. |

---

## 2. The server does something wrong (P2)

| # | Server | Endpoint | What happens → what's needed |
|---|---|---|---|
| P51 | partner | `POST /orders/{id}/assign`, Shop driver assign | **P1: not safe against simultaneous requests.** Two parallel assigns of one employee to overlapping visits both succeed (CLN-40014 + CLN-40018, Joy Mendoza, 22 Nov 13–15); one after the other is refused (`MEMBER_NOT_FREE`). Make the check + write atomic (lock/transaction per staff member or an exclusion constraint). Driver assign: last write wins, the other answer is stale. |
| P52 | partner | repeated steps | A step already done (accept, picked-up) answers 400 `WRONG_STEP` "…Refresh the page…"; answer 200 with the order when the state already holds; no web wording. |
| P53 | partner | `/shop/orders/{id}/candidates` | Carry each member's employee code (`employeeId`, as P40): the app now joins it from `GET /team` (`login.employeeId`) by id, one extra call per picker; same for `/orders/{id}/candidates` and `/visit-candidates` (P38). |
| P54 | partner | Shop: delivered, not paid | After `/delivered {collected: false}` (CS-2026-0144) the order stays `delivered` with `payment.status: due` and there is no way to record the cash later. Add a collect-later step (e.g. `POST /staff/deliveries/{id}/payment {method: cash}` for the driver and/or the admin) and `can.collect`; the app shows "Not paid · QAR X due" meanwhile. |
| P55 | partner | `/notices`, `/staff/notices` | Mark ONE notice read: `POST /notices/{id}/read` and `POST /staff/notices/{id}/read` (today only read-all); send the notice `id` in the push `data` (`noticeId`), so a tapped push marks only its notice read. |
| C141 | customer | `POST /shop/orders` | Clears the whole cart, also items added during placement: remove only the ordered lines. Reported done; not checked yet (needs an order). |
| C137 | customer | plumbing availability | `pl_fixtures` (and C131's types) `no_team` in every window. |
| C133 | customer | quotation-request notices | Company names done. Times still without AM/PM: "Cleany arrives Tue 17 Nov, 12:00." (CLN-40033, 15 Nov 14:41). Write "12:00 PM" / "12:00 م". |
| C135 | customer | seed `CLN-40011` | Text "Ask tQA test booking". |
| C126 | customer | `POST /estimate`, `/availability` | Short Cleany visits with several services get a team of 2 (`autoWorkers`), but Cleany has no team of 2: every time is `no_team`, so such a booking can't be made. |
| C127 | customer | morning offer | An Immediate booking was priced 115 with the morning offer (`/estimate`, `/availability` `promo`) and saved 125 by `POST /bookings`. Make them agree on when it applies (the app sends no date/window to `/estimate` for Immediate now). |
| C128 | customer | seed `CLN-40010` | Events show the inspection before the site visit. |
| P24 | partner | `PUT /staff/me/password`, `POST /me/password` | Accepts `abcdefgh`. Enforce 8–200 with a letter and a number, answer `WEAK_PASSWORD`. |
| P32 | partner | order `can.start` | `true` before `startOpensAt` (CLN-40001). Should be `false` until then. |
| P33, C106 | both | `quotes.final` | CLN-40008: amount 357 but lines 340 with `vatRate` 0. Please send `subtotal`, `vat`, `vatRate`, `total` that agree, and say whether `parts` is a list or a number. |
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
| C138 | `/booking/form` mobile placeholder | A real account's number; use a neutral example. | P3 |
| C139 | `/booking/form` texts | Document the placeholders (`{company}` in `confirm_note`, `est_note`; `h`, `n`, `rate`…). | P3 |
| C144 | `GET /shop/orders/{id}` `cancel` | A rejected or cancelled order answers `cancel: null` to the customer, while the partner API has `cancel {by, reason}`. Send the customer `cancel {by, reason, at}` (the reason worded for the customer); the order page shows "Reason: …" when it's there. | P2 |
| C147 | `GET /support` FAQ | "How do I pay?" says "in cash or by card": payment is cash only for now. Please change the answer (EN/AR). | P2 |
| C148 | `/booking/form` `options.pricing[0].subtitle` | "Cleany confirms the arrival time; …" shows for every company. Use `{company}` as in `confirm_note`. | P3 |
| C149 | `POST /bookings/{id}/reschedule` | Rescheduling an **assigned** booking (CLN-40036, 15 Nov) set it back to `received` and removed the team. Is that intended? If so, please say so in the spec; the customer is told the company confirms the new time. | P3 |
| C150 | `booking.cancelReason` | After the company answers a cancellation, `cancelReason` holds the company's note (CLN-40036: "QA final test clean-up: cancelled as asked.") instead of the customer's reason (`plans`). Keep the customer's reason; the note is in `cancellation.companyNote`. | P3 |
| C151 | `GET /bookings/{id}/receipt` address | The address reads "Lusail, Qatar, Lusail" (the area twice). Send each part once. | P3 |
| C145 | `GET /shop/orders/{id}` `driver` | `driver` stays `null` until the order is out for delivery. Send `driver {name, phone}` as soon as one is assigned (packed), so the page can say who brings it; the app shows "{name} is on the way · about {etaMin} min" while out and "Delivered by {name}". | P3 |
| C146 | `GET /shop/orders/{id}` late | No late state: when the delivery window has passed and it isn't delivered, `status` and `tracking` don't change (`etaMin` stays as it was). Add a late flag (e.g. `tracking.late: true` or `phase: late`) with a new `eta`/`etaMin`; today the app works out "Running late" from the window end on its own. | P3 |
| C103 | `POST /bookings` `problemLocation` | The repair form picks **several** places; please accept an array (today we send the first and list all in `description`). | P2 |
| C104 | `POST /bookings` with `addressId` | Allow `address.notes` (gate code, parking for this visit) next to `addressId`; today they go in `instructions`. | P2 |
| C105 | `GET /bookings/{id}` | Type the keys of `booking.answers`, `booking.money` and `lines[]` in the spec. | P2 |
| C113 | `/booking/form` `limits` | Serve each field's length/maximum (size 100000, floors 300, name 100, email 200, address zone 10 / street 60 / building 20…). Also a limit for the cancellation `note`. | P3 |
| C124 | `/booking/form` steps | `workers` comes after the schedule, so availability is checked with the automatic team size. If the customer's own team size should decide the free times, put `workers` before `schedule`. | P3 |
| C111 | `/booking/form` `options` | Suggestion lists for **access instructions** ("Call me on arrival", "Key with the concierge"…) and cleaning **requests**. Without them only the free text shows. | P3 |
| C125 | `/booking/form` attachments | **Photos only** (owner, 15 Nov): customers no longer send videos. Please rename the field "Photos or videos" to "Photos" (EN/AR) and accept only images on `POST /bookings/{id}/files` (drop `video_mb` / `video_types`). | P3 |
| C112 | `/booking/form` `common.location` | Drop `map` (Google Maps link / current location): the place is the address's pin now. | P3 |
| C107 | `cancellation` | The company's note when it declines a cancellation request, to show the customer. | P3 |
| C114 | `lines[].skipReason` | A key or free text? If a key, add the names to `/app/config` `values`. | P3 |
| C121 | `POST /bookings/{id}/review` `tags` | We send the keys from `values.reviewTags` (`punctual`…); please confirm (the spec's example shows text). | P3 |
| C122 | `/shop/delivery` | When orders close before each delivery time: `cutoffMinutes` or `closesAt` per window. | P3 |
| C100 | `/catalog` `booking.vatRate` | Document the unit (fraction or percent). | P3 |
| C101 | `/catalog` `booking.leadMinutes`, `daysAhead` | Mark them required. | P3 |
| C102 | `GET /shop/orders/{id}` | The delivery window's `from` / `to` on the order itself. | P3 |

### Partner API (`partner-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| P19 | the spec | **Field limits** are missing (no `maxLength` / `minimum` / `maximum`). The app uses what the live server refused: issue ≤ 1000, findings ≤ 4000, work 1–30 lines of ≤ 300, material name ≤ 120, qty 1–10,000, price and labour 0–1,000,000, duration 1–365, reason ≤ 500, password 8–200. Please put them in the schema, with the employee ID format. | P2 |
| P23 | `/staff/jobs` | A job ended with cash still owed moves to `past` with no money on the row. Confirm it belongs in Past, and add `balance` to the rows. | P2 |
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

---

## 4. Cleany's team (dashboard content, no code)

These fields exist in the API but are empty on the live server, so the apps hide them.

| # | Needed |
|---|---|
| C131 | **Train Cleany's team for every plumbing service it lists:** Taps/sinks, Water heater and Water pump have no trained Cleany team, so every day shows "No team" and they can't be booked. Either assign trained staff or hide these services. |
| B1 | Firebase apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner`, the iOS APNs key, and the service account on the server (push notifications) |
| B6 | **Partner, with P26:** `jobTitleAr` is empty for Grace Wanjiru on `/team`, candidates and `/staff/me`: the app shows the English title in Arabic. Fill `jobTitleAr` for every member. |
| C109 | Each service's summary, what's included / not included, and team size |
| C37 | Photos: services, Shop products and categories |
| C108 | A short line (and icon/photo) under each service family |
| C110 | The booking confirmation note ("the company confirms within…") |
| C116 | The area outlines (`bounds` / `boundary`) |
| C118 | Cleany's own company page: since when, badges, about |
| C119 | Receipts for Cleany's own visits: Cleany's name, address and phone as seller |
| C18 | The partner companies' badges and languages |
| C53 | App minimum and latest versions, and the store links |
| C123 | Question: should Home's brand line and the welcome texts come from the dashboard (`/app/config`)? |
