# Cleany — what the mobile apps need from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 14 Nov 2026

This is everything the Cleany customer app and the Cleany Partner app still need from the APIs, after a full check of every screen against the live specs:

- Customer API: `https://app-api.cleany.qa/api/v1` (spec `/api/docs`, 94 endpoints)
- Partner API: `https://partner-api.cleany.qa/api/v1` (spec `/api/docs`)

Only open requests are listed. The numbers (C…, P…, B…) match our tracking file `api_rem.md`, so you can reply per item.

**Priority:** **P1** blocks a core flow or testing · **P2** a screen is degraded or hidden · **P3** nice to have, or a clarification.

---

> **Status, 15 Nov:** thank you for the reply and the guide. The apps are now built against your 14 Nov spec (both apps: sign-up with both contacts, every booking field, files, the new booking detail, addresses; employee sign-in by ID, `/staff` jobs, photos, partial cash, inspection with photos, quotation with `quoteRules`). **Neither server has it yet**: `app-api.cleany.qa` still has 94 endpoints (no `/profile/email/resend`, no `/bookings/{id}/files`), `partner-api.cleany.qa` still has `/orders/{id}/initial-quote`, and every test account answers `INVALID_CREDENTIALS` / `WRONG_EMPLOYEE_LOGIN`. **Please deploy step 1 and step 2 and seed the test accounts** so we can test live.

## 0. The complete flow

Three people take part:

- **Customer**, in the customer app.
- **Admin**, the company's owner or manager, in the partner app. The admin only handles orders: current orders, order history, total orders, accept, assign employees, the team list and notifications. No company registration, no wallet, no service editing.
- **Employee**, the company's team member, in the partner app. Signs in with email and password like the admin, and sees only their own jobs (active and past).

Payment is **cash**, collected by the employee when the job is done.

Endpoints marked **(new)** or **(change)** don't exist or don't work this way yet; the item number points to the request below.

### 0.1 Normal service (cleaning, or anything priced up front)

| # | Who | App | Action | Endpoint | Status after |
|---|---|---|---|---|---|
| 1 | Customer | Customer | Books: the 6-step form (customer, service, property and address, date and time of day, extras, review), cash | `POST /bookings` (**change**: the missing fields, C80–C82) | `received` |
| 2 | Admin | Partner | Sees the new order (push notice + Orders → New) | `GET /orders?tab=new`, `GET /notices` | — |
| 3 | Admin | Partner | **Accepts** it at an exact arrival time inside the customer's time of day | `POST /orders/{id}/accept` | `confirmed` |
| 4 | Admin | Partner | **Assigns** the employee(s) from the team list (who's free and trained) | `GET /orders/{id}/candidates`, `POST /orders/{id}/assign` | `assigned` |
| 5 | Customer | Customer | Told: time confirmed, team assigned | push | — |
| 6 | Employee | Partner | Sees the job under My jobs → Active | `GET /my/jobs` (**new**, P1) | — |
| 7 | Employee | Partner | **Start** at the address (no "on the way" or "arrived" steps) | `POST /orders/{id}/start` (**change**: from `assigned`, by the employee, P1) | `in_progress` |
| 8 | Employee | Partner | **End**, with up to 4 optional photos | `POST /orders/{id}/finish` (**change**: photos, P2) | `completed` |
| 9 | Employee | Partner | Enters the **cash collected** | `POST /orders/{id}/payment` `{method: "cash", amount}` (by the employee, P1) | paid |
| 10 | Customer | Customer | Asked to rate the visit; sees the receipt | `POST /bookings/{id}/review`, `GET /bookings/{id}/receipt` | — |
| 11 | Admin | Partner | The order is in the history; totals update | `GET /orders?tab=past` (**change**: totals, P3) | — |

### 0.2 Inspection service (maintenance, repairs, AC, plumbing… priced by quotation)

There is **no initial estimate** and **no step where the customer approves the visit**.

| # | Who | App | Action | Endpoint | Status after |
|---|---|---|---|---|---|
| 1 | Customer | Customer | Books an inspection service ("Free inspection, then a quotation"), with the details and photos | `POST /bookings` (**change**: C80–C82; photos C10) | `received` |
| 2 | Admin | Partner | Sees the new order | `GET /orders?tab=new` | — |
| 3 | Admin | Partner | **Assigns an employee** to visit, at a day and time | `POST /orders/{id}/site-visit` `{start, staffId}` (**change**: straight from `received`, P6) | `visit_scheduled` |
| 4 | Customer | Customer | Told the day, the time and who's coming | push | — |
| 5 | Employee | Partner | Sees the visit under My jobs → Active | `GET /my/jobs` (**new**, P1) | — |
| 6 | Employee | Partner | Visits and records the **inspection**: the issue found, notes | `POST /orders/{id}/inspection` (**change**: by the employee, P6) | `inspected` |
| 7 | Employee | Partner | Writes and submits the **quotation**: the work line by line, materials (qty × price), labour, duration. The server adds VAT and the total. | `POST /orders/{id}/final-quote` (**change**: by the employee, P6) | `quote_sent` |
| 8 | Customer | Customer | Sees the quotation (valid 3 days) and **accepts** or **rejects** it (with a reason) | `POST /bookings/{id}/quote/accept`, `/quote/decline` | `quote_accepted` / `quote_declined` |
| 9 | Admin, employee | Partner | Told the answer | push (P5) | — |
| 10 | — | — | **Rejected:** the request closes | — | `quote_declined` (past) |
| 11 | — | — | **Accepted:** it continues exactly like a normal service, from step 3 of 0.1: the admin accepts at a time and assigns (the employee who inspected is suggested), the employee does Start → End with photos → cash collected, the customer rates | as in 0.1 (**change**: `accept` from `quote_accepted`, P6) | `confirmed` → `assigned` → `in_progress` → `completed` |

### 0.3 Cleany Shop order (delivered by the team)

A customer's Cleany Shop order is handled in the partner app too. Payment is **cash** or **card** (card machine) on delivery; an order already paid online (when online payment exists, C6) is delivered with nothing to collect.

| # | Who | App | Action | Endpoint | Status after (customer API name) |
|---|---|---|---|---|---|
| 1 | Customer | Customer | Checks out: items, address, delivery day and time (or "with my next visit"), cash or card | `POST /shop/orders` | `placed` |
| 2 | Admin | Partner | Sees the new Shop order (push notice + Orders → Shop → New) | `GET /shop-orders?tab=new` (**new**, P18) | — |
| 3 | Admin | Partner | **Accepts** it, or **rejects** it with a reason (the customer is told; anything paid is refunded) | `POST /shop-orders/{id}/accept`, `/reject {reason?}` (**new**, P18) | `confirmed` / `cancelled` |
| 4 | Admin | Partner | **Assigns** an employee to deliver it | `GET /shop-orders/{id}/candidates`, `POST /shop-orders/{id}/assign {staffId}` (**new**, P18) | `confirmed` (assigned) |
| 5 | Employee | Partner | Sees the delivery under My jobs → Active | `GET /my/jobs` (**new**, P1) — Shop deliveries included | — |
| 6 | Employee | Partner | **Picked up** the items from the store | `POST /shop-orders/{id}/picked` (**new**, P18) | `packed` |
| 7 | Employee | Partner | **On the way** (the customer is told, and Track shows it) | `POST /shop-orders/{id}/on-the-way` (**new**, P18) | `out_for_delivery` |
| 8 | Employee | Partner | **Delivered**: up to 4 photos of the delivery, and the payment collected: **cash** (amount) or **card** (card machine) | `POST /shop-orders/{id}/delivered {photos[], payment {method: cash \| card, amount}}` (**new**, P18) | `delivered` |
| 9 | Customer | Customer | Sees "Delivered", the receipt and Buy again | `GET /shop/orders/{id}`, receipt (C95) | — |
| 10 | Admin | Partner | The order moves to Shop → History | `GET /shop-orders?tab=past` (**new**, P18) | — |

"With my next visit": the order is delivered by the team of the customer's next visit; it then appears on that visit's job for the assigned employee, who marks it delivered with the visit (please confirm how the backend links them).

### 0.4 Other paths

| Path | Who | Endpoint | Status after |
|---|---|---|---|
| Customer asks to cancel | Customer → Admin answers | `POST /bookings/{id}/cancel-request` → `POST /orders/{id}/cancellation` | `cancelled`, or back to where it was |
| Customer reschedules | Customer | `POST /bookings/{id}/reschedule` | the order's new time |
| The company can't do it (before it starts) | Admin | `POST /orders/{id}/unable` | `unable` |
| The quotation expires (3 days, no answer) | — | — | closed (please confirm the status name) |

### 0.5 Status names, one list for both apps

Please confirm this list (C4) and use the same names in both APIs:

`received` → (inspection: `visit_scheduled` → `inspected` → `quote_sent` → `quote_accepted` / `quote_declined`) → `confirmed` → `assigned` → `in_progress` → `completed`; or `cancelled`, `unable`.

| App tab | Statuses |
|---|---|
| Customer: Upcoming | `received`, `visit_scheduled`, `inspected`, `quote_sent`, `quote_accepted`, `confirmed`, `assigned` (a later day) |
| Customer: Active | `assigned` (today), `in_progress` |
| Customer: Past | `completed`, `cancelled`, `quote_declined`, `unable` |
| Admin: New | `received` |
| Admin: Current | `visit_scheduled`, `inspected`, `quote_sent`, `quote_accepted`, `confirmed`, `assigned`, `in_progress` |
| Admin: History | `completed`, `cancelled`, `quote_declined`, `unable` |
| Employee: Active | their own jobs in `visit_scheduled`, `assigned`, `in_progress` |
| Employee: Past | their own jobs in `inspected`/`quote_sent` (done visits), `completed` |
| Shop order (customer + partner) | `placed` → `confirmed` (accepted, assigned) → `packed` (picked up) → `out_for_delivery` → `delivered`; or `cancelled` (rejected or cancelled) |
| Admin: Shop New / Current / History | `placed` · `confirmed`, `packed`, `out_for_delivery` · `delivered`, `cancelled` |
| Employee: Shop delivery | Active while `confirmed` / `packed` / `out_for_delivery`; Past once `delivered` |

---

## 1. Most urgent (P1)

| # | Need | Details |
|---|---|---|
| C2 | **Customer test account** | One email + password, ideally with bookings in several statuses (upcoming, active, completed, cancelled, with a quotation). Every signed-in flow is only checked against the spec until then. |
| P4 | **Partner test accounts** | A company owner login, team members (with employee logins once P1 below exists) and orders in several statuses, including an inspection service. |
| C7 | **Sign-up with mobile and email (email confirmed later)** | The app's flow: Create account (name, mobile, email, password) → **mobile code** → account created → Home. The email is **not** a blocking step: (1) `POST /auth/register` accepts **both** `phone` and `email` (today "exactly one of"), checks both aren't in use, and sends the mobile code; (2) `POST /auth/register/verify` creates the account with the **mobile verified** and the **email stored unverified**, and sends a **confirmation email** (a link that verifies it, or a 6-digit code, or both); (3) `GET /profile` returns `email` with `emailVerified: false` until it's confirmed; (4) **`POST /profile/email/resend`** sends the confirmation again (the app's "Send email again" button in Profile); (5) `POST /profile/email/verify {code}` (or the link) marks it verified. Booking stays possible before the email is confirmed. |
| C80 | **`POST /bookings`: answers with no field** | The app collects these and they are lost today: `propertyType` (apartment, villa, office, commercial, other), `frequency` (once, daily, weekly, monthly), `equipment` (cleany, customer), `started`, `urgency`, `problemLocation`, `requiredServices[]`, `contract`, `facilityType`, `totalArea`, `floors`, `facilityUnits`, `units`, `taxNumber`, and the terms version accepted. Please add them and document the full body. |
| C81 | **Recurring bookings** | The form asks how often (weekly etc.) and shows "repeats weekly", but the API has no recurrence. How should repeats be created? |
| C82 | **Address on a booking** | `POST /bookings` `address` needs `lat`, `lng`, `buildingName` (separate from `building`), `floor`, `propertyType`. Today the saved pin is lost on the booking. |
| C85 | **Booking timeline** | `GET /bookings/{id}`: document `timeline[] {status, at, note}`, plus `createdAt`, `onWayAt`, `arrivedAt`, `startedAt`, `completedAt`, `rescheduled` (count), `confirmedWhen {date, window, alt}`. |
| C86 | **Booking price breakdown** | `GET /bookings/{id}`: `money {lines[{type, hours, rate, workers, amount}], services, materials, discount {kind, pct, amount}, vat, total}` and the `payment` method. Today only the total can be shown. |
| C87 | **Booking answers** | `GET /bookings/{id}`: return what was asked (`rooms`, `bathrooms`, `size`, `materials`, `equipment`, `frequency`, maintenance answers, `description`). |
| C4 | **Status lists** | All booking `status` values, and the `reason` values of `GET /bookings/{id}/policy`. |
| C6, C92 | **Online card payment** | A card gateway (hosted page + webhook) for a booking, a quotation, a payment link, a late fee and Shop orders (the API answers `ONLINE_PAYMENT_OFF` today). On the booking: `due {amount, reason: pay_link / late_fee / outstanding, expiresAt}`, so a customer can see what they owe even before card payment exists; then `POST /bookings/{id}/pay`. Also `payment: "pay_link"` on `POST /bookings`. |
| C1 | **Live availability** | On 14 Nov: Najma (open all week 08–20) is `full` in every window for 8 days; Cleany AC mornings are all `full`; Cleany evenings are closed; Sidra (`sat_thu`) shows Friday as a mix of `full` and `closed` (should be all `closed`); the same query gave different answers minutes apart. |
| P1 | **Employee sign-in (partner)** | See section 3. |
| P2 | **Job photos (partner)** | See section 3. |
| P6 | **Inspection flow (partner)** | See section 3. |
| P18 | **Cleany Shop orders (partner)** | See 0.3 and section 3: the partner API has no Shop endpoints. |
| P10 | **Partner order detail schema** | See section 3. |

---

## 2. Customer app (`app-api.cleany.qa`)

> **Done, customer, checked live 15 Nov (demo customer, read-only):** C130 `confirm_note`/`est_note` take `{company}` · C132 `statusLabel` on every Shop order ("On the way", "Cancelled") · C136 `POST /auth/change-password` (`CURRENT_PASSWORD_INCORRECT`, `WEAK_PASSWORD`; the app uses it) · C140 `limits.files: 4` · C142 cancelling a cancelled order answers `ALREADY_CANCELLED` (EN and AR message; the app words it) · P45 `values.shopPaymentMethods` (only cash `available`; the checkout follows it, `CARD_PAYMENT_OFF` worded) · P47 `money.services` + `money.materials` on the customer's booking (CLN-40036: 376 + 96 = 472; the app uses them). Not closed: C133 (see below), C141 (needs an order placed to check).

### 2.1 Sign-in, sign-up and codes

| # | Endpoint | Need | P |
|---|---|---|---|
| C134 | `POST /auth/forgot-password` | Answers `INVALID_CREDENTIALS` for a number with no account, so anyone can find out who has one. Please answer the same for every number ("if this number has an account, a code is on its way"). | P2 |
| C129 | `POST /auth/register` | Accepts a mobile like `+974 1xxxxxxx`. Please accept Qatar mobiles only (8 digits from 3, 5, 6 or 7), as the app now checks. | P2 |
| C49 | spec intro vs `/auth/forgot-password/verify` | The intro says codes last **1 minute**; forgot-password says **10 minutes**. Which is right for each code (sign-up, sign-in, reset, email/phone change)? | P2 |
| C51 | `/auth/login`, `/register/verify`, `/otp/verify` | `deviceName` is accepted but never returned anywhere (see C56). | P3 |

### 2.2 App start: version, maintenance, config

| # | Endpoint | Need | P |
|---|---|---|---|
| C52 | `GET /app/version` | A maintenance flag: `maintenance {on, message, until}`. | P2 |
| C53 | `GET /app/version` (live) | `minVersion`, `latestVersion`, `storeUrl` are all `null` for Android and iOS. Please set them. | P2 |
| C54, C13 | `GET /app/config` | A response schema (live keys: `categories[{key, visible}]`, `nextAvailable {enabled, when, who, everyDays, aheadDays}`, `shop {enabled, homeBanner}`). Add `nextAvailable.max` (how many times to show; the app uses 4), the default category/type for a new visitor, and the allowed `everyDays` / `aheadDays` values. | P3 |
| C36 | `/search/home` vs `/app/config` | Both return `shopOpen` and categories. Which is the source of truth? | P3 |
| C55 | headers | The app sends `X-Locale` and `Accept-Language`. Which one does the server read? | P3 |

### 2.3 Profile, devices, addresses

| # | Endpoint | Need | P |
|---|---|---|---|
| C56, C24 | `GET /devices` | It lists push registrations, not signed-in sessions. Needed: `GET /sessions` (`id, deviceName, platform, model, appVersion, lastSeenAt, current`), `DELETE /sessions/{id}`, and sign out all others. | P2 |
| C23 | `/profile` | `photo` on the profile, and an upload endpoint. | P3 |
| C47 | `POST /profile/email`, `/profile/phone` | The app doesn't let a verified email or mobile be changed (the member contacts support). Should the API refuse it too? | P3 |
| C43 | (new) `GET /areas` | The service areas: `key`, names (en/ar), zones, and a boundary (polygon or bounds) per area, plus a lat/lng → area lookup. Today the 12 areas and their outlines are built into the app. Also: `/companies?area=<unknown>` answers an empty success while `/companies/nearby` answers `AREA_NOT_FOUND`; please make them agree. | P2 |
| C8, C44, C45 | `POST`/`PATCH /addresses` | Document and keep `propertyType` (allowed values: the address offers `apartment`, `villa`, `office`; the booking form has 5) and `floor`. Is an old `townhouse` still accepted? Limits for `zone`, `street`, `building` (the app allows up to 6 digits each). Drop `mapUrl` from the example: the pin is `lat`/`lng`. | P2 |
| C46 | `/addresses` | Confirm that `isDefault: true` (on `PATCH` or a new address) clears the previous default. | P3 |
| C58 | `/addresses` | A `kind` (`home` / `work` / `other`) next to the free-text `label`; the full address in the `POST` reply (today only `{id, isDefault}`); list the errors (`VALIDATION_ERROR`, `AREA_NOT_FOUND`, pin outside an area). `accessNotes`: we keep access notes per booking — keep it, or drop it? | P3 |

### 2.4 Notifications, offers & news

| # | Endpoint | Need | P |
|---|---|---|---|
| C133 | quotation-request notices | **Answered 16 Nov; adopted in the app, not yet checked live.** **Company names done, thank you.** Times still have no AM/PM: CLN-40033 `booking_confirmed` (15 Nov 14:41) "Cleany arrives Tue 17 Nov, 12:00."; CLN-40036 "Sidra Cleaning Services arrives Thu 19 Nov, 12:00." Please write "12:00 PM" (and "12:00 م"). | P3 |
| C59, C20 | `GET /notifications` | A `group` on each item; the design's filters are `bookings`, `offers`, `support`, `shop` (the query enum has `messages`, not `offers`); unread count per group; the list of `kind` values. | P2 |
| C60, C20 | `GET /notifications` `data` | Document the keys used to open a screen, the same as the push payload: `bookingId`, `orderId`, `supportRequestId`, `updateId`, `ref`, `screen`. | P2 |
| C48 | `GET /notifications` | Add `pages`, like every other list. | P3 |
| C21, C61 | `/notifications/settings` | Channel switches (push / SMS / email); an `icon`/`group` per item; return the always-on types with `locked: true`. | P3 |
| C62, C14 | `GET /updates` | `photo` is null on every item (live); a `book` link kind ("Book now" in the design); a button `label`; `companyId` for an offer linked to a category; a `pinned` flag. | P2 |

### 2.5 Support, FAQ, support requests, legal

| # | Endpoint | Need | P |
|---|---|---|---|
| C117 | `GET /support` `contact` | The fields are there now, but `phone`, `whatsapp`, `address` and `hours` are null live, so Contact Support offers email only; `faqs` and `faqCategories` are empty. Please fill them in the dashboard. | P2 |
| C27 | `/legal/{kind}`, FAQ | Terms and privacy are still the placeholder text ("Replace this text…") in English and Arabic; there are no FAQs. **Needed before release.** | P1 (release) |
| C63 | `GET /support-requests` | Rows need `createdAt`, `updatedAt`, `lastMessage`. | P2 |
| C64, C11 | `GET /support-requests/{id}` | Document `id, type, description, contactPhone, createdAt, updatedAt, booking {id, ref, startAt, serviceName}, photos[{id, url}]`, the `from` values, the "status" message shape, an agent name, and a `resolution` (`reclean`, `refund`, …). | P2 |

### 2.6 Home, catalogue, companies, search

Served now and used by the app (15 Nov): `include=types,providers`, `families`, `featured`, window names, `booking.estimate`, `booking.policy`, the first booking's `categories`, each type's `summary` / `included` / `excluded` / `teamSize` / `defaultHours` / `estimate`, `record=false`, companies' rating, reviews, jobs, response time, badges, languages, listing, promo and cover position, Cleany's own company page, category `keywords` and `tips` (C9, C18, C19, C38–C42, C66–C75 closed).

| # | Endpoint | Need | P |
|---|---|---|---|
| C157 | `/catalog` types | Every one of the 50 types has an empty `summary`, `included`, `excluded`, `photo: null` and `teamSize: null` on `/catalog`, so a service page shows only its name (see C109, C37). | P3 |
| C37 | photos | `photo` is null for every form type and Cleany service (18/18 shop products, company logos and covers too). The app shows no picture rather than one of its own. Please upload them. | P2 |
| C108 | `/catalog` `families` | A line under each family's name (and an icon/photo) for the Categories page; today the group shows only its name. | P3 |
| C109 | `/catalog` types | `summary`, `included[]`, `excluded[]` are empty on every live type, and `teamSize` is null: the service pages show none. Please fill them in the dashboard. | P2 |
| C110 | `/catalog` `booking.policy.confirmationNote` | `null` live, so the "the company confirms within…" line is hidden. | P3 |
| C116 | `/areas` | Every area has `bounds` and `boundary` null, so the app still finds the area of a map pin with its own 12 boxes. Please fill them (or the app uses `/areas/lookup`). | P2 |
| C118 | `/companies/{id}` (Cleany) | Cleany's own company has no `partnerSince`, `badges` or `about`: its page shows none of them (the app's own "In-house team" text is gone). | P3 |
| C123 | (question) | Home's brand line ("Cleany Facility Services W.L.L. · Part of TAM Holding Group") and the welcome claims are app text today. Should the dashboard own them (`/app/config`)? | P3 |

### 2.7 Availability and estimate

| # | Endpoint | Need | P |
|---|---|---|---|
| C152 | `/availability` | **41 of the 50 types can never be booked for a date.** `GET /availability` answers `no_team` on every day of the next 31 for every company that offers them, even with a team of 1 (QA 16 Nov): res_postfinish, com_shop, com_restaurant, com_building, com_facade, com_hospital, deep_upholstery, off_regular, off_deep, fm_integrated, fm_soft, fm_hard, fm_pools, ac_gas, ac_install, ac_duct, el_power, el_lights, el_sockets, el_wiring, pl_heater, pl_fixtures, pl_pump, gr_carpentry, gr_painting, gr_aluminium, gr_floors, gr_ceilings, gr_civil, gr_appliance, gr_other, pc_general, pc_bedbugs, pc_rodents, pc_termites, pc_flying, ot_hospitality, ot_carwash, ot_babysitting, ot_parking, ot_other. Bookable today: res_regular, res_move (Sidra; Cleany only 1 worker, C153), deep_home (Najma, Sidra; Cleany 1 worker), deep_kitchen, deep_bath, ac_service, ac_repair, pl_leak, pl_block. Give Cleany (and the partners) staff with these skills, or hide the types. | P1 |
| C153 | `/estimate`, `/availability` | **Cleany has one skilled worker per cleaning type** (`maxWorkers: 1` in every Cleany `/estimate`), so long visits never fit a day: `res_postfinish` 8 h × 1 and `res_regular` + `res_move` 9.5 h × 1 are `full`/`no_team` every day. Add Cleany staff for cleaning (or allow a bigger team). The app now asks `/availability` with the estimate's own hours and team. | P1 |
| C154 | `/catalog` types | `com_facade`, `com_hospital` and `deep_upholstery` have no `estimate` (priced by quotation) although their categories are `pricing: estimate`. Please confirm that's intended; the app shows "Price by quotation" for them. | P3 |
| C137 | `/availability` plumbing | `pl_fixtures` (and the other plumbing types in C131) answer `no_team` in every window: they can't be booked. Train/assign a team or hide them. | P2 |
| C126 | `POST /estimate`, `/availability` | **Done, checked live 16 Nov:** workers 1 and `need.teamSize` 1 on `/estimate` and `/availability` (res_regular + res_move, Cleany); the app asks availability with the estimate's team and hours. For a short Cleany visit with several services, `autoWorkers` gives a team of 2, but Cleany has no team of 2: every time is `no_team`, so such a booking can't be made. Please size the team to who is available (or let one worker take it). | P1 |
| C127 | `/availability` `promo`, `POST /estimate`, `POST /bookings` | **Done, checked live 16 Nov:** `bookingType=immediate` on `/availability`: 0 promo windows (4 without it); the app sends it for Immediate. An Immediate booking was priced with the morning offer (115) but saved without it (125). The app no longer sends a date or window to `/estimate` for Immediate; please make the three agree on when the offer applies. | P2 |
| C76 | `GET /availability`, `POST /estimate` | Take the customer's `area` or `addressId`. Today the app can offer times for a company that doesn't serve the customer, and the booking fails only at the end (`AREA_NOT_SERVED`). | P2 |
| C77 | `GET /availability` | Take the form's answers (`rooms`, `bathrooms`, `size`, `workers`, `hours {}`) so the server works out hours and team. Document the default when `types` is missing. Use one name: `teamSize` here, `workers` in `/estimate`. Add `no_team` to `reason`. A per-window `promo` flag. | P2 |
| C78, C25 | `POST /estimate` | A body schema: `hours` (`{typeKey: h}`, range), `workers` (`"auto"` or 1..?), `materials` (`company` / `customer`), `size` unit. The `quote` reason values, `discount.kind` values, and the rate limit (the app calls it on each form change). | P2 |

### 2.8 Booking form and `POST /bookings`

| # | Endpoint | Need | P |
|---|---|---|---|
| C138 | `/booking/form` `fields.mobile.placeholder` | It's a real account's number (the test customer's). Please use a neutral example (the app now shows "8-digit mobile number" when it looks real). | P3 |
| C139 | `/booking/form` `text` | `confirm_note` and `est_note` now take `{company}` (C130, thanks): please document which placeholders each text takes (`company`, `h`, `n`, `rate`…). The app fills them and never shows braces. | P3 |
| C80–C82 | `POST /bookings` | See section 1. | P1 |
| C111 | `/booking/form` `options` | Suggestions for **access instructions** (step 3: "Call me on arrival", "Key with the concierge"…) and the cleaning **requests** (step 5): the app had them built in; with the API only the free text shows now. Please add them as option lists with names. | P3 |
| C125 | `/booking/form` attachments | **Photos only** (owner, 15 Nov): customers no longer send videos. Please rename the field "Photos or videos" to "Photos" (EN/AR) and accept only images on `POST /bookings/{id}/files` (drop `video_mb` / `video_types`). | P3 |
| C112 | `/booking/form` `common.location` | Please drop `map` ("Google Maps location", "Use my current location"): the owner removed it; the place is the address's pin (`lat`/`lng`), and `mapLink` isn't sent any more. | P3 |
| C113 | `/booking/form` `limits` | The lengths and maxima of `POST /bookings` and `POST /addresses` are only in the spec (size 100000, floors 300, units 1000, name 100, email 200, business 160, street 120, address zone 10 / street 60 / building 20…), so the app copies them. Please serve them per field. Also: the cancellation `note` has no limit in the spec (the app allows 300). | P3 |
| C124 | `/booking/form` steps | `workers` is in the extras step, after the schedule, so `/availability` is asked with the auto team. If the customer's own team size should decide the free times, please put `workers` before `schedule`. | P3 |
| C5, C83 | `POST /bookings` | Document every field, and these values: `contact.type` (individual / business), `contact.company`, `payment` (`cash`, `card_on_site`, `pay_link`, later `online`), `schedule.type`, `workers` (incl. `"auto"`), `wantsQuote`, `materials`. | P2 |
| C10 | (new) | Booking photos and videos: upload with a booking request. Limits: 6 files, 10 MB per image, 40 MB per video, 100 MB total, the file types. | P2 |
| C103 | `POST /bookings` `problemLocation` | The repair form lets the customer pick **several** places; the field takes one value, so the app sends the first and writes all of them in `description`. Please accept an array. | P2 |
| C104 | `POST /bookings` with `addressId` | The customer's notes for **this** visit (gate code, parking) have no field when a saved address is used, so they go in `instructions`. Please allow `address.notes` next to `addressId`. | P2 |
| C105 | `GET /bookings/{id}` | The spec's example doesn't list the keys of `booking.answers`, `booking.money` and `lines[]`. Please type them in full (the app reads camelCase). | P2 |

### 2.9 My bookings

| # | Endpoint | Need | P |
|---|---|---|---|
| C159 | `GET /bookings/{id}` `events` | Seed CLN-40024: the completed event's `createdAt` is 3 Nov but `completedAt` is 7 Nov, so the timeline shows "Completed 3 Nov". Make `events[]` agree with the booking's own times (the app dates each step from its event). | P3 |
| C156 | live data | **Stale test data:** CLN-40034 is `quote_sent` for a 14 Nov visit; CLN-40021, CLN-40022 and CLN-40027 are still `assigned` for 15 Nov (they show under Active); CLN-40026 is `in_progress` since 15 Nov 09:05. Please close or move them. | P3 |
| C143 | live data | **Answered 16 Nov; adopted in the app, not yet checked live.** **Clean-up:** void CS-2026-0148 (QA test, packed, on E1003's list for Sat 21 Nov, QAR 80: can't be cancelled or rejected) and accept or void CLN-40016's pending cancellation (Najma, QA test; no Najma admin login). Also close SR-1002 (QA support request "The app", please close it) and accept CLN-40039's pending cancellation (Najma, QA test, "Booked by mistake"). | P1 |
| C135 | seed `CLN-40011` | Its text reads "Ask tQA test booking". Please clean the seed. | P3 |
| C128 | seed `CLN-40010` | Its events show the inspection before the site visit. Please re-seed it in order. | P3 |
| C85–C87 | `GET /bookings/{id}` | See section 1. | P1 |
| C16, C84 | `GET /bookings` rows | `companyId` and company `{id, kind, name}` (today `company` is a name string), `types`, `hours`, `workers`, address summary, `reviewed`, `completedAt`, `endAt`, `arrivedAt`, `cancelRequest.status`, counts per tab. | P2 |
| C88 | `GET /bookings/{id}` | `team[] {id, name, photo, role, phone}`; `checklist[] {label, state: done / skipped, reason}`; `address.buildingName`, `address.floor`, `notes.parking`; `cancelRequest {id, reason, note, at, fee, refund, free, status}` and `cancel {reason, at, fee}`; `can.review` and `reviewUntil` (please confirm the window: the server says 30 days). | P2 |
| C17 | final quotation | Per-service prices, material names, `sentAt`, `basis` (after a site visit or after review), `declineReason`, `declinedAt`. | P2 |
| C106 | `quotes.final` | `parts`: a list or a number? And please send the quotation's `vat` (the app works it out as amount − net today). | P3 |
| C107 | `cancellation` | The company's answer to a cancellation request: a `decisionNote` (or similar) to show the customer why it was declined. | P3 |
| C89 | `GET /bookings/{id}/policy` | `cancel.refund`, `cancel.lateFeePct`, `reschedule.minHours`, `freeCancelHours` up front, and the `reason` values. | P2 |
| C90 | cancel / decline | Accept and document the cancellation `reason` values the app sends (`plans`, `mistake`, `time`, `price`, `other`); a `reasonKey` on quote and visit decline (`price`, `time`, `other_co`, `not_needed`). `POST …/visit/decline` replies `quote_declined` (should it be `visit_declined`?) and doesn't list `BOOKING_NOT_FOUND`. | P3 |
| C91 | `POST /bookings/{id}/review` | `review.status` values; comment limit (the app allows 600); `review.id` and `review.createdAt` on the booking. | P2 |
| C121 | `POST /bookings/{id}/review` `tags` | The app now sends the keys of `/app/config` `values.reviewTags` (`punctual`…): please confirm the POST takes them (the spec's example shows text). | P3 |
| C114 | `lines[].skipReason` | A key or free text? The app shows it as sent. If it's a key, please add the names to `/app/config` `values`. | P3 |

### 2.10 Payments and receipts

| # | Endpoint | Need | P |
|---|---|---|---|
| C6, C92 | payment | See section 1. | P1 |
| C35, C93 | `GET /payments` | The `status` values (the design uses `paid`, `refund_pending`, `refunded`, `partially_refunded`, `due`, `collected`, `outstanding`, `void`) and `kind` values (`charge`, `refund`, `fee`). Per row: a booking summary (`types`, `company`, `startAt`), `receiptNo` / `hasReceipt`, `refundOf`, `card {brand, last4}`, `txn`, `collectedBy`, `collectedAt`, `paidAt`. Are Shop payments in this list? | P2 |
| C119 | `GET /bookings/{id}/receipt` `company` | The receipt's footer now shows the receipt's own seller (name, address, phone) and nothing of the app's. Please make sure Cleany's own visits send Cleany's name, address and phone there too. | P3 |
| C120 | `/app/config` `values.paymentMethods` | `card_on_site` is `available: true` live, but the owner decided cash only, so the app follows its own switch. Please set the others to `available: false`; the app will then follow the server. | P3 |
| C94 | `GET /bookings/{id}/receipt` | `card`, `txn`, `collectedBy`, `refunds[]`, the visit `startAt` / `endAt`, the company's address, phone and VAT number. A signed link for `?format=html`, so a receipt can be opened or shared outside the app. | P3 |

### 2.11 Shop

| # | Endpoint | Need | P |
|---|---|---|---|
| C170 | (new) `GET /shop/stores`, `GET /shop/search`, `store` on every `/shop` call | **Several stores in the Shop tab, by branch** (design document 22 Nov). Full contract with JSON: `docs/backend-shop-stores.md`. In short: `GET /shop/stores?addressId=` (or `lat`,`lng`) → per brand, the branch covering the address: `{id (branch), brand {id,name}, name, branch, distanceKm, logo, banner, featured, tags, rating, eta {min,max}, deliveryFee, freeOver, minOrder, offer {type pct\|bogo\|text, value, label}, open, opensAt, closesAt}`; the branch id is `store` on every `/shop` call; `GET /shop` adds category `photo` and `sort=recommended\|price_asc\|price_desc\|name\|offers`; products `offer`, `bestSeller`, `wasPrice`; cart `store`, line and total `discount`, `feeBefore` (struck through when free), `minOrder`, `feeInfo {title, heading, text, url}`; 409 `CART_OTHER_STORE` + `replace: true`; 409 `CART_BRANCH_CHANGED` when the address leaves the branch's area; orders `delivery {type: asap}` and `store`; `GET /shop/search?q=&store=&category=` grouped by store. Partner API: each Shop order carries its branch; who fulfils which branch. Until `/shop/stores` lists 2+ the app stays one shop. | P2 |
| C171 | (new) `GET /shop/orders/{id}/track`; partner `POST /staff/deliveries/{id}/location` | **Live tracking of Shop orders** (map with courier and home, **only from `on_the_way`**; earlier stages show the normal order page, no poll). Contract: `docs/backend-shop-stores.md` §9. Customer: `{stage placed\|accepted\|packing\|picked_up\|on_the_way\|delivered\|cancelled, eta {min,max}, etaOriginal {min,max}, driver {name, phone, photo, vehicle, plate, location {lat,lng,heading,at}}, store {id,name,branch,logo,location}, destination {lat,lng,label,address}, polyline?}`; ETA computed on the backend with the Google Routes API, never in the app; 404 when there's no tracking (the app shows today's page). Partner: the courier's app posts `{lat,lng,heading,speed,accuracy,at}` every 5–10 s **only while `on_the_way`**; backend keeps the last point; 409 `DELIVERY_NOT_ACTIVE` otherwise. `polyline` and ETA: courier → customer only. | P2 |
| C155 | `GET /shop/orders/{id}` | Shop orders have no cancel/reject reason and no `rejected` status (statuses: placed, confirmed, packed, out_for_delivery, delivered, cancelled; CS-2026-0143…0149). Send `cancel {by, reason, at}` (as C144), or the reason on the `history` entry; the app reads either. | P3 |
| C141 | `POST /shop/orders` | Placing an order clears the **whole** cart, including items added while it was being placed. Remove only the lines that were ordered.  You say it's done; we couldn't check it without placing an order. | P2 |
| C144 | `GET /shop/orders/{id}` `cancel` | **Answered 16 Nov; adopted in the app, not yet checked live.** A rejected or cancelled order answers `cancel: null` to the customer, while the partner API has `cancel {by, reason}`. Send the customer `cancel {by, reason, at}` (the reason worded for the customer); the order page shows "Reason: …" when it's there. | P2 |
| C147 | `GET /support` FAQ | **Done, checked live 16 Nov:** "How do I pay?" says cash only (EN and AR). "How do I pay?" says "in cash or by card": payment is cash only for now. Please change the answer (EN/AR). | P2 |
| C148 | `/booking/form` `options.pricing[0].subtitle` | **Done, checked live 16 Nov:** `{company}` in `options` (pricing subtitle, provider/materials `cleany`, workers `auto`); the app fills it. "Cleany confirms the arrival time; …" shows for every company. Use `{company}` as in `confirm_note`. | P3 |
| C149 | `POST /bookings/{id}/reschedule` | Rescheduling an **assigned** booking (CLN-40036, 15 Nov) set it back to `received` and removed the team. Is that intended? If so, please say so in the spec; the customer is told the company confirms the new time. | P3 |
| C150 | `booking.cancelReason` | **Answered 16 Nov; adopted in the app, not yet checked live.** After the company answers a cancellation, `cancelReason` holds the company's note (CLN-40036: "QA final test clean-up: cancelled as asked.") instead of the customer's reason (`plans`). Keep the customer's reason; the note is in `cancellation.companyNote`. | P3 |
| C151 | `GET /bookings/{id}/receipt` address | **Answered 16 Nov; adopted in the app, not yet checked live.** The address reads "Lusail, Qatar, Lusail" (the area twice). Send each part once. | P3 |
| C145 | `GET /shop/orders/{id}` `driver` | **Answered 16 Nov; adopted in the app, not yet checked live.** `driver` stays `null` until the order is out for delivery. Send `driver {name, phone}` as soon as one is assigned (packed), so the page can say who brings it; the app shows "{name} is on the way · about {etaMin} min" while out and "Delivered by {name}". | P3 |
| C146 | `GET /shop/orders/{id}` late | **Answered 16 Nov; adopted in the app, not yet checked live.** No late state: when the delivery window has passed and it isn't delivered, `status` and `tracking` don't change (`etaMin` stays as it was). Add a late flag (e.g. `tracking.late: true` or `phase: late`) with a new `eta`/`etaMin`; today the app works out "Running late" from the window end on its own. | P3 |
| C95 | (new) | Shop order receipt: `GET /shop/orders/{id}/receipt`. | P2 |
| C96 | `GET /shop/orders/{id}` | `payment {amount, cardBrand, cardLast4, txn, paidAt, refundedAt, receiptNo}` and its `status` values; `history[] {status, at, by}`, including a moved delivery. | P2 |
| C32 | `GET /shop/orders` | Rows need their items (or a summary). | P2 |
| C33 | products | `photo` (null on all 18 live), `rating`, a "used by our team" flag, stock count (`stock.left` is null when in stock), the shop category on order items. | P2 |
| C31 | `/shop/delivery` | The `visit` option needs `endAt` and the address. Document `why` (`friday`, `closed`, `past`, `full`). | P3 |
| C97 | `GET /shop` | Per category: `photo` (null on all 6); the app now uses each category's own `tint`. | P3 |
| C122 | `/shop/delivery` | When orders close before each delivery time ("two hours before" is app text today): a `cutoffMinutes` or `closesAt` per window. | P3 |
| C98 | Shop misc | `GET /shop/cart` without `X-Device-Id` answers `CART_NEEDS_DEVICE` (documented only on POST); is `reason` required on `POST /shop/orders/{id}/cancel`; the `skipped` shape of buy-again; driver position or a map link on `/track`; error codes for `/shop/quote`, buy-again, `PRODUCT_NOT_FOUND`, `SHOP_ORDER_NOT_FOUND`. | P3 |

### 2.12 The spec in general

| # | Need | P |
|---|---|---|
| C30, C99 | Real schemas instead of `{type: object}` with an example only: almost every new POST/PATCH body (cart, `/shop/quote`, orders, addresses, review, support messages) and 38 GET responses. | P2 |
| C99 | Mark Bearer on the booking routes that need it (`/bookings/{id}`, `/policy`, `/receipt`, `/visit/*`, `/quote/*`, `/reschedule`, `/cancel-request`, `/review`): the spec shows no security there. | P3 |
| B2 | A list of error `code` values per endpoint (the apps translate each into English and Arabic). | P2 |
| C100 | `GET /catalog` `booking.vatRate` | Document the unit: a fraction (`0.05`) or a percent (`5`)? The app reads ≤ 1 as a fraction. | P3 |
| C101 | `GET /catalog` `booking.leadMinutes`, `booking.daysAhead` | Mark them required in the schema; without them the app can't tell how soon or how far ahead a visit can be booked. | P3 |
| C102 | `GET /shop/orders/{id}` `delivery` | The delivery window's `from` / `to` on the order itself (today the app looks the times up in `/shop/delivery`). | P3 |

---

## 3. Partner app (`partner-api.cleany.qa`)

> **Done, partner, checked live 15 Nov (ops@cleany.qa, E1003, E1004; read-only):** P26 `jobTitleAr` · P38 `employeeId` on `/orders/{id}/candidates` · P39 `GET /team?q&page&pageSize` · P44 `company.shop` on `GET /me` · P47 `money.services` + `money.materials` · P48 `lines[].done` after completion. Adopted from the spec, not yet seen live: P40, P42, P49, P51, P52.

The partner app only handles orders. It does **not** register companies, has **no wallet** and doesn't create or edit services. Two roles:

- **Admin** (owner or manager): current orders, order history, total orders, accept or reject an order, assign employees, notifications — for service bookings and for **Cleany Shop orders** (0.3).
- **Admin** also sees the team list and picks employees when assigning.
- **Employee:** signs in with email and password (like the admin); their own assigned jobs (active and past); **Start** and **End** a job (no "on the way" / "arrived" steps); up to 4 optional photos at the end; the cash collected; notifications.

**Inspection services** (decided 14 Nov), with **no initial estimate and no "approve the site visit" step**:

1. The admin receives the order and assigns an employee to visit.
2. The employee visits, adds the inspection details (the issue found, notes) and the quotation (work, materials qty × price, labour, duration).
3. The customer accepts or rejects it in the customer app. Rejected: the request closes.
4. Accepted: it continues exactly like any other service (the admin accepts and assigns, the employee does Start → End with photos → cash).

Already in the API and used: `GET /orders?tab=`, `GET /orders/{id}`, `/accept`, `/candidates`, `/assign`, `/site-visit`, `/inspection`, `/final-quote`, `/start`, `/finish`, `/payment` (`{method: "cash", amount}`), `GET /team`, `GET /notices`, `POST /notices/read-all`. Not used: `/initial-quote`, `/on-the-way`, `/arrived`.

| # | Need | P |
|---|---|---|
| P1 | **Employee sign-in.** The API says team members have no login. Needed: an employee login with **email and password**, the same as the admin's (`POST /auth/login` with a `role: employee`, or a separate route), forgot / change password, "my jobs" (active / past), one job, and the job actions limited to the employee's own jobs: `start`, `finish`, `payment` (cash amount), `inspection`, `final-quote`. The app doesn't use `on-the-way` or `arrived`: please let `start` work from `assigned` directly. | P1 |
| P2 | **Photos when finishing.** `POST /orders/{id}/finish` takes no body. Needed: up to **4 optional photos** after the work (on `finish`, or a separate upload), their size and type limits, and the photos on the order (for the admin and the customer). | P1 |
| P6 | **Inspection without the initial estimate.** Today the API expects `initial-quote` → the customer approves the visit → `site-visit` → `inspection` → `final-quote`. We don't use the initial estimate or the customer's visit approval: please let the admin assign the visiting employee straight from `received` (e.g. `site-visit` or `assign` allowed from `received` for inspection services), let that **employee** send `inspection` and `final-quote` for their own job, and after `quote_accepted` let the order go on like any other (accept at a time → assign → start → finish → payment). Document the statuses for this path. | P1 |
| P7 | **Inspection photos.** `POST /orders/{id}/inspection` takes `issue` and `findings` only. Needed: up to 4 photos, shown to the admin and the customer with the quotation. | P2 |
| P8 | **Reject reason.** `POST /orders/{id}/unable` should accept an optional `reason` (up to 300 characters) and show it to the customer. | P3 |
| P9 | **Cash different from the total.** `POST /orders/{id}/payment` `{method: "cash", amount}`: what happens when the amount collected differs from the order total (less or more)? Is it allowed, and how is it recorded for the customer and the company? | P2 |
| P18 | **Cleany Shop orders in the partner API.** The partner API has no Shop endpoints. Needed, for the admin: `GET /shop-orders?tab=new\|current\|past` with counts, `GET /shop-orders/{id}` (customer, phone, address, items with photos and quantities, total, payment method, delivery day and window or "with next visit", timeline), `POST /shop-orders/{id}/accept`, `/reject {reason?}`, `GET /shop-orders/{id}/candidates`, `POST /shop-orders/{id}/assign {staffId}`; for the employee (with the employee login, P1): the delivery in `GET /my/jobs`, `POST /shop-orders/{id}/picked`, `/on-the-way`, `/delivered {photos[] (0–4), payment {method: cash\|card, amount}}`. The customer API's statuses (`placed → packed → out_for_delivery → delivered`, `cancelled`) and `/shop/orders/{id}/track` (driver name, ETA) should follow these steps. | P1 |
| P3 | **Order totals** for the admin: `GET /orders` returns `counts` per tab; also needed `counts.total`, `counts.completed` and `counts.waiting` for Home. | P2 |
| P10 | **Order detail schema.** `GET /orders/{id}` has no documented response. Needed: customer name and phone; address (area name EN/AR, zone, street, building, unit); notes (access, parking, special); supplies; alternative day; site visit `{startAt, endAt, staff {id, name}}`; inspection; final quote `{…, subtotal, vat, total, validUntil, status}`; payments; timeline entries; the format of `can`. | P1 |
| P11 | **Customer's time of day on orders.** `timeWindow {key, from, to}` on order rows and detail (the app shows only the window's name today). | P2 |
| P12 | **Free times to offer when accepting.** e.g. `GET /orders/{id}/slots?day=` → `[{start, free}]` (or confirm `/team/free` is the way). Today the admin picks a time and the server rejects it after (`TIME_OUTSIDE_WINDOW`, `NO_TEAM_FREE`). | P2 |
| P13 | **Site-visit times.** Free site-visit times (e.g. `GET /orders/{id}/visit-slots`) and the visit length in the order detail. | P2 |
| P14 | **Quotation settings before sending.** `vatRate` and `validDays` (on `/me` or a settings endpoint), so the employee's quotation preview shows VAT, total and validity before submit. | P2 |
| P15 | **Inspection statuses per tab.** Confirm which `GET /orders?tab=` returns `visit_scheduled`, `inspected`, `quote_sent`, `quote_accepted` (the app treats `quote_accepted` as New, waiting to be booked). | P2 |
| P16 | **Team load.** `jobsToday` per member on `GET /team` (or document `/schedule`). | P3 |
| P17 | **When Start opens.** `startOpensAt` on the order, so the employee sees when Start becomes available. | P3 |
| P4 | **Test accounts:** see section 1. | P1 |
| P5 | **Notifications:** the notice kinds for admins and employees (new order, assigned, cancellation request, quotation accepted / declined…) and their `data` keys, to open the right screen. | P2 |
| P19 | **Field limits in the spec.** No `maxLength` / `minimum` / `maximum` today; the app uses what the live server refused (14 Nov): issue ≤ 1000, findings ≤ 4000, work 1–30 lines of ≤ 300, material name ≤ 120, qty 1–10,000, price and labour 0–1,000,000, duration 1–365 hours or days, unable reason ≤ 500, new password 8–200 with a letter and a number, request ≤ ~12 MB. Put them in the schema (or `GET /limits`), with the employee ID format. | P2 |
| P20 | **Required dates.** `createdAt` on every order and job row, `doneAt` on done jobs, `preferredDate` on orders. | P3 |
| P21 | **Icon, currency, time zone.** A service `icon` key on `/services` and orders; confirm money is always QAR and times Qatar time (or send `currency` and the company's time zone). | P3 |
| P22 | **How far ahead to accept** when `/orders/{id}/slots` lists no days (the app's date picker stops at 365 days). | P3 |
| P23 | **Cash owed on My jobs rows.** A job ended with cash still owed moves to `tab=past` with no money on the row; the app reads each done job's detail to show "Still to collect". Confirm it belongs in Past, and add `balance` to the `/staff/jobs` rows. | P2 |
| P24 | **Password rule on the server.** `PUT /staff/me/password` (and `POST /me/password`) accept `abcdefgh`: enforce 8–200 with a letter and a number, answer `WEAK_PASSWORD`. | P2 |
| P25 | **Whole numbers.** `/final-quote` accepts decimals for `qty` and `duration.value`: should they be whole numbers? (The app sends whole numbers.) | P3 |
| P27 | **Notices for removed features.** Admins get notices about wallet transfers and the 15 % order fee; the app has neither: don't send them to partner logins. | P3 |
| P28 | **`login.employeeId` on `/team`**: document it (the app reads it there). | P3 |
| P40 | `/shop/orders/{id}/candidates` | Add `employeeId` to each member, so the driver search can match IDs (today name, job title, phone). | P3 |
| P41 | `/staff/deliveries/{id}/delivered` | No cash amount: `collected` is all or nothing (the app asks "collected QAR X? yes / no"). Confirm; if part payments must be allowed, take `amount`. | P2 |
| P42 | `/shop/orders*`, `/staff/deliveries/*` | Document `delivery.visit` (with-visit orders): the app reads `{bookingId, ref, start}`. | P3 |
| P43 | Shop item photos | Live orders CS-2026-0141…0144 have `items[].photo: null`. Send each item's product image URL (`photo {small, medium, large}`) on `GET /shop/orders/{id}` and `GET /staff/deliveries/{id}` items (and the visit job's `shopOrders[]` if possible): the admin's order detail and the driver's delivery page show it as a thumbnail, full size on tap. A public CDN URL, or an API file URL the signed-in token can read. | P2 |
| P46 | `/staff/jobs` delivery rows | Add `customer.phone` and `delivery.type` to the rows (the row needs a detail call to call the customer). | P3 |
| P49 | `/staff/jobs/{id}/payment` | Overpayment is accepted with no cap (CLN-40001 balance −18): cap the amount at the balance (`AMOUNT_TOO_HIGH`) or document an adjust / refund path. | P2 |
| P50 | Notice texts | **Still 24-hour (15 Nov):** E1003's `job_assigned` "CLN-40021, Sun 15 Nov, 15:45: you're on the team.", E1004's "CLN-40033, Tue 17 Nov, 12:00: …" (no AM/PM); Arabic mixes "15/11 15:45" and "الأحد، 15 نوفمبر، 09:00 ص". One 12-hour format per language with the day name, as the delivery notices ("Sun 15 Nov, 10 AM–2 PM"). | P3 |
| P51 | `POST /orders/{id}/assign` (and the Shop driver assign) | **Not safe against simultaneous requests:** two parallel assigns of the same employee to overlapping visits both succeed (CLN-40014 + CLN-40018, Joy Mendoza, 22 Nov 13:00–15:00); one after the other is refused with `MEMBER_NOT_FREE`. Make the free check and the write one atomic step (a lock or transaction per staff member, or an exclusion constraint). The Shop driver assign is last-write-wins and the other admin's answer is stale. | P1 |
| P52 | repeated steps (`accept`, `picked-up`…) | Repeating a step already done answers 400 `WRONG_STEP` "…Refresh the page…". When the state asked for already holds (a retry after a lost answer), answer 200 with the order; "Refresh the page" is web wording. | P2 |
| P53 | `/shop/orders/{id}/candidates` | Carry each member's employee code (`employeeId`, as P40): the app now joins it from `GET /team` (`login.employeeId`) by id, one extra call per picker; same for `/orders/{id}/candidates` and `/visit-candidates` (P38). | P3 |
| P54 | Shop: delivered, not paid | After `/delivered {collected: false}` (CS-2026-0144) the order stays `delivered` with `payment.status: due` and there is no way to record the cash later. Add a collect-later step (e.g. `POST /staff/deliveries/{id}/payment {method: cash}` for the driver and/or the admin) and `can.collect`; the app shows "Not paid · QAR X due" meanwhile. | P2 |
| P55 | `/notices`, `/staff/notices` | Mark ONE notice read: `POST /notices/{id}/read` and `POST /staff/notices/{id}/read` (today only read-all). A tapped push opens its page; the app can't mark just that notice read without clearing the others. Send the notice's `id` in the push `data` (`noticeId`) too. | P2 |
| P29 | **`can.scheduleVisit` after booking** stays `true` on `visit_scheduled`: set it false (or document it as "change the visit"); and give `/orders` rows the visit time (`visitAt`), today the app uses `startAt`. | P3 |
| P30 | **Validation messages** on `/final-quote` should name the material row (`materials[1].price`) and come in Arabic with `Accept-Language: ar`. | P3 |
| P31 | **Max quotation total.** `/final-quote` took a total of 1,000,000,000: set and document a maximum. The app shows the total large on a confirmation sheet before sending. | P2 |
| P32 | **`can.start` before `startOpensAt`** is true; it should be false until then. | P2 |
| P33 | **Quotation sums.** `quotes.final` amount 357 vs lines 340 with `vatRate` 0: send `subtotal`, `vat`, `vatRate` and `total` that agree. | P2 |
| P34 | **Re-seed the demo data:** received orders (cleaning and a quotation service), a `visit_scheduled` order, a job startable today, unread notices for admins and employees. | P2 |
| P35 | **`GET /me` has two language fields:** keep one (`user.lang`). | P3 |
| P36 | **Slots for a booked quotation.** `/orders/{id}/slots` for a `quote_accepted` order (CLN-40010) ignores the customer's preferred day and time of day (no today, `window: null`): offer their day and window, as for a new order. | P2 |
| P37 | **Immediate orders' slots.** An `immediate` order is offered times outside its morning window: confirm intended and document it. | P3 |


### 3.1 Partner screens and the data each one sends and shows

| Role | Screen | Sends | Shows |
|---|---|---|---|
| Admin | Home | — | totals: total, new, current, completed; "N orders waiting for you"; today's orders |
| Admin | Orders | — | New / Current / History, with a "next step" tag on cards that need the admin |
| Admin | Accept order | `start` (exact arrival time, 30-minute steps inside the customer's time of day) | the customer's day and time of day (morning 08–12, afternoon 12–16, evening 16–20), free trained team per slot, visit length |
| Admin | Reject order | `reason` (optional, up to 300 characters) → `POST /orders/{id}/unable` | the order ref, "can't be undone" |
| Admin | Assign (normal, or after an accepted quotation) | `staffIds` (exactly the team size) | each candidate: role, free / busy / not trained; the employee who inspected is preselected |
| Admin | Schedule site visit (inspection) | `start`, `staffId` (45-minute visit) | days, times inside the customer's time of day, each employee free / busy / not trained |
| Admin | Order detail | — | customer, address, services, team, cancellation request, inspection card, quotation card, end-of-job card (photos, cash), job log |
| Admin | Team (read only) | — | name, role, email, shift, day off, trained services |
| Employee | My jobs | — | Active / Past, own jobs only |
| Employee | Job | Start | customer, address, time, services, team; Start opens 1 hour before the arrival time |
| Employee | End job | `photos` (0–4, optional), cash `amount` (> 0, prefilled with the order total, editable) | the order total, a warning when the cash differs |
| Employee | Inspection + quotation | `issue` (required, up to 200), `notes` (up to 1000), `photos` (0–4); `work[]` (at least one line), `materials[] {name, qty ≥ 1, unitPrice}`, `labour` (QAR), `duration` (whole hours 1–24) | live preview: materials, labour, subtotal, VAT, total, valid 3 days; then "Waiting for the customer" |
| Both | Quotation card | — | sent date, work lines, materials, labour, subtotal, VAT, total, hours, status (waiting until / accepted on / declined on) |
| Both | Past job | — | completed at, cash collected, photos |
| Both | Notifications | read-all | the notices |
| Both | Profile | language | name, email, company, sign out |
| Admin | Shop orders (New / Current / History) | — | customer, items count, total, payment method, delivery day and window |
| Admin | Shop order detail | accept; reject `reason`; assign `staffId` | customer and phone, address, items (photo, name, qty, price), total, payment method, delivery window, timeline |
| Employee | Shop delivery | Picked up, On the way, Delivered | customer and phone, address, items checklist, total to collect, payment method |
| Employee | Delivered | `photos` (0–4), payment `method` (cash or card) and `amount` | the total to collect |

---

## 4. Both apps

| # | Need | P |
|---|---|---|
| B1 | **Push:** both apps register FCM tokens (customer `GET /devices` shows the device, `pushEnabled: true`) and the server creates every notice (`order_new`, `booking_confirmed`, `cancel_requested`…), but no FCM message is sent. Configure the server's FCM service account for Firebase project `cleany-ea0f7` (apps `com.sayndtech.cleany`, `com.sayndtech.cleanypartner`) and the iOS APNs key. | P1 |
| B2 | Error codes per endpoint (see 2.12). | P2 |
| B3 | Confirm the reply for maintenance mode and `APP_UPDATE_REQUIRED` on any call. | P2 |
| B6 | **`jobTitleAr` empty for Grace Wanjiru** (with P26): the app shows the English title in Arabic; fill it for every member. | P3 |

---

## 5. Decided (no action)

- **Account deletion:** `DELETE /profile` deletes straight away, as it does now. No grace period.
- **Address location:** the map pin is `lat` / `lng`; `mapUrl` isn't used.

| C160 | `booking.policy.siteVisitFee` | The site visit before a quotation is free (backend, 18 Nov), but no field says so. Send `siteVisitFee` (0 = free) in `/catalog` `booking.policy` and on quotation bookings, so the app can show "Free inspection". | P3 |
