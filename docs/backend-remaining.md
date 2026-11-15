# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 15 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.

---

## 1. Blocking our testing (P1)

| # | Server | Needed |
|---|---|---|
| P34 | partner | **Re-seed the demo data.** Our test run used it up: no order is waiting (`received`), none has a site visit booked, no job can start today, all notices are read. Please add, for Sidra and for Cleany: a `received` cleaning order, a `received` quotation service (plumbing/AC), a `visit_scheduled` order, one job per employee (E1001–E1004) that can start today, and some unread notices for admins and employees. |

---

## 2. The server does something wrong (P2)

| # | Server | Endpoint | What happens → what's needed |
|---|---|---|---|
| C134 | customer | `POST /auth/forgot-password` | `INVALID_CREDENTIALS` for unknown numbers lets anyone find out who has an account. Answer the same for every number. |
| C136 | customer | `POST /profile/password` | `ROUTE_NOT_FOUND` though documented. |
| C133 | customer | quotation-request notices | "Cleany will confirm your arrival time" for every company; 24-hour times. Name the company; times like "2:00 PM". |
| C135 | customer | seed `CLN-40011` | Text "Ask tQA test booking". |
| C126 | customer | `POST /estimate`, `/availability` | Short Cleany visits with several services get a team of 2 (`autoWorkers`), but Cleany has no team of 2: every time is `no_team`, so such a booking can't be made. |
| C127 | customer | morning offer | An Immediate booking was priced 115 with the morning offer (`/estimate`, `/availability` `promo`) and saved 125 by `POST /bookings`. Make them agree on when it applies (the app sends no date/window to `/estimate` for Immediate now). |
| C128 | customer | seed `CLN-40010` | Events show the inspection before the site visit. |
| C129 | customer | `POST /auth/register` | Accepts `+974 1xxxxxxx`; accept Qatar mobiles only (3, 5, 6 or 7). |
| P24 | partner | `PUT /staff/me/password`, `POST /me/password` | Accepts `abcdefgh`. Enforce 8–200 with a letter and a number, answer `WEAK_PASSWORD`. |
| P32 | partner | order `can.start` | `true` before `startOpensAt` (CLN-40001). Should be `false` until then. |
| P33, C106 | both | `quotes.final` | CLN-40008: amount 357 but lines 340 with `vatRate` 0. Please send `subtotal`, `vat`, `vatRate`, `total` that agree, and say whether `parts` is a list or a number. |
| P29 | partner | order `can.scheduleVisit` | Stays `true` after the visit is booked; set it `false` on `visit_scheduled`. Also give `/orders` rows the visit time (`visitAt`). |
| P27 | partner | notices | Admins get notices about wallet transfers and the 15 % order fee. The app has neither: please don't send them to partner logins. |
| P35 | partner | `GET /me` | Two language fields; keep one (`user.lang`). |
| C120 | customer | `/app/config` `values.paymentMethods` | `card_on_site` is `available: true`; set everything except cash to `false` (cash only for now). |
| P31 | partner | `/final-quote` | Took a total of QAR 1,000,000,000. Please set and document a maximum. |
| P36 | partner | `/orders/{id}/slots` | For a `quote_accepted` order (CLN-40010) the slots ignore the customer's preferred day and time of day (no today, `window: null`). Offer the customer's day and window, as for a new order. |
| P37 | partner | `/orders/{id}/slots` | An `immediate` order is offered times outside its morning window: confirm intended (immediate = any time today?) and document it. |

---

## 3. Missing or unclear fields

### Customer API (`app-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| C132 | Shop order `status` | `placed` (the first status) isn't documented. Document the full list; send `statusLabel` for any new one. | P2 |
| C130 | `/booking/form` `text.confirm_note` | Says "Cleany confirms…" for every company; add a `{company}` placeholder. | P3 |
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
| P26 | `/team`, `/staff/me` | Arabic: `jobTitleAr`, and the admin's `nameAr`. | P3 |
| P20 | orders, jobs | Always send `createdAt`, `doneAt` (done jobs), `preferredDate` (orders). | P3 |
| P21 | `/services`, orders | A service `icon` key; confirm money is always QAR and times are Qatar time. | P3 |
| P22 | `/orders/{id}/slots` | How far ahead an order can be accepted when no days are listed. | P3 |
| P28 | `/team` | Document `login.employeeId`. | P3 |
| P38 | `/orders/{id}/candidates` | Add `employeeId` to each candidate so the admin's employee search can match IDs (today only name and job title). | P3 |
| P39 | `/team` | Add `q` (search) and paging for companies with many employees. | P3 |
| P40 | `/shop/orders/{id}/candidates` | Add `employeeId` to each member, so the driver search can match IDs (today name, job title, phone). | P3 |
| P41 | `/staff/deliveries/{id}/delivered` | No cash amount: `collected` is all or nothing (the app asks "collected QAR X? yes / no"). Confirm; if part payments must be allowed, take `amount`. | P2 |
| P42 | `/shop/orders*`, `/staff/deliveries/*` | Document `delivery.visit` (with-visit orders): the app reads `{bookingId, ref, start}`. | P3 |
| P43 | Shop products | Live orders CS-2026-0141…0144 have `items[].photo: null`: add the product photos. | P3 |
| P44 | `GET /me` | A flag that the company runs Cleany Shop (e.g. `company.shop: true`); today the app probes `GET /shop/orders` and hides the Shop on `CLEANY_ONLY`. | P3 |
| P45 | Shop payment | Cash only for now, but CS-2026-0141 has `payment.method: card_on_delivery`: stop offering card on delivery at checkout until the gateway (the app always records cash). | P2 |
| P46 | `/staff/jobs` delivery rows | Add `customer.phone` and `delivery.type` to the rows (the row needs a detail call to call the customer). | P3 |

---

## 4. Cleany's team (dashboard content, no code)

These fields exist in the API but are empty on the live server, so the apps hide them.

| # | Needed |
|---|---|
| C27 | **Terms of use and Privacy policy** final texts in English and Arabic — **needed before release**. Today `/legal/terms` shows placeholder text in the app. |
| C131 | **Train Cleany's team for every plumbing service it lists:** Taps/sinks, Water heater and Water pump have no trained Cleany team, so every day shows "No team" and they can't be booked. Either assign trained staff or hide these services. |
| B1 | Firebase apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner`, the iOS APNs key, and the service account on the server (push notifications) |
| C117 | Contact Support's phone, WhatsApp, address and hours; the FAQs and their categories |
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
