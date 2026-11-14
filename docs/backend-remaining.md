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
| P24 | partner | `PUT /staff/me/password`, `POST /me/password` | Accepts `abcdefgh`. Enforce 8–200 with a letter and a number, answer `WEAK_PASSWORD`. |
| P32 | partner | order `can.start` | `true` before `startOpensAt` (CLN-40001). Should be `false` until then. |
| P33, C106 | both | `quotes.final` | CLN-40008: amount 357 but lines 340 with `vatRate` 0. Please send `subtotal`, `vat`, `vatRate`, `total` that agree, and say whether `parts` is a list or a number. |
| P29 | partner | order `can.scheduleVisit` | Stays `true` after the visit is booked; set it `false` on `visit_scheduled`. Also give `/orders` rows the visit time (`visitAt`). |
| P27 | partner | notices | Admins get notices about wallet transfers and the 15 % order fee. The app has neither: please don't send them to partner logins. |
| P35 | partner | `GET /me` | Two language fields; keep one (`user.lang`). |
| C120 | customer | `/app/config` `values.paymentMethods` | `card_on_site` is `available: true`; set everything except cash to `false` (cash only for now). |
| P31 | partner | `/final-quote` | Took a total of QAR 1,000,000,000. Please set and document a maximum. |

---

## 3. Missing or unclear fields

### Customer API (`app-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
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

---

## 4. Cleany's team (dashboard content, no code)

These fields exist in the API but are empty on the live server, so the apps hide them.

| # | Needed |
|---|---|
| C27 | **Terms of use and Privacy policy** final texts in English and Arabic — **needed before release** |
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
