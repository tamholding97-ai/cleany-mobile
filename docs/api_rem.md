# Cleany — remaining backend API work

What the mobile apps need that the APIs don't provide yet. The list was made by comparing the apps (built from the approved design, prototype v1.7) with:

- Customer API: `https://app-api.cleany.qa/api/docs` (Cleany Mobile API 1.0.0)
- Partner API: `https://partner-api.cleany.qa/api/docs` (Cleany Companies API 1.0.0)

Checked on 11 Nov 2026 against the live specs (`/api/openapi.json`); the customer section was updated on 12 Nov after the Swagger update, and on 14 Nov (sections 1.7–1.9, a full audit of every screen).

**Priority:** P1 = blocks a core flow (booking, payment, running a job) · P2 = a screen is hidden or degraded · P3 = nice to have or needs clarifying.

---

## 1. Customer app (`app-api.cleany.qa`)

Updated 12 Nov 2026 after the Swagger update (56 → 94 endpoints). The app is connected to every endpoint, including the new Shop, addresses, app config, reviews, payments and receipts, search, support requests and offers & news.

### 1.1 Resolved by the 12 Nov update

| # | Item | Note |
|---|---|---|
| C1 | Live availability | Free times from 14 Nov (mornings and afternoons). Evenings are still all closed: please check. |
| C11 | Support requests | Done. The shape of a "status" message in the conversation isn't documented. |
| C12 | Cleany Shop | Done (see the open questions in 1.4). |
| C13 | App config | Done. Not specified: the pop-up's "max times" field and the allowed `everyDays` / `aheadDays` values. |
| C14 | Offers & news | Done. Which items are pinned isn't indicated. |
| C15 | Search | Done (recent, popular, trending, suggest). |
| C28 | Partners live | Sidra and Najma are live. |

### 1.2 Still blocking, or needed before QA

| # | Area | What the app needs | Status |
|---|---|---|---|
| C2 | **Test account** (P1) | One customer test account (email + password), ideally with bookings in several statuses. | Open. Every signed-in flow (bookings, cart, orders, addresses, reviews, support requests) is only checked against the schema. |
| C3 | **Booking detail** (P1) | Document the full `GET /bookings/{id}` response: services/lines, hours, workers/team, start/end, address, contact, price breakdown, payment, timeline. | Open (only `review` and `can.review` were added). |
| C4 | **Booking statuses** (P1) | The list of booking `status` values and of the `reason` values in `/bookings/{id}/policy`. | Open. |
| C5 | **`POST /bookings` schema** (P1) | A documented body: maintenance/facility answers, building name, floor, tax number; `workers: "auto"`, `wantsQuote`, allowed `materials` values. | Partly: `addressId` is now accepted; the rest is undocumented. |
| C6 | **Online card payment** (P1) | A card gateway (hosted page + webhook) for paying a booking, a quotation, a payment link, a late fee, and Shop orders. | Partly: `/payments` and receipts exist; the spec still answers `ONLINE_PAYMENT_OFF`. Online payment stays hidden. |
| C7 | **Sign-up contacts** (P1) | Register with mobile **and** email; account created at the mobile code with the email stored unverified; a confirmation email sent automatically; `emailVerified: false` on `GET /profile`; `POST /profile/email/resend`; verify by code or link. | Open (still "exactly one of"). Decided 15 Nov: the email isn't a blocking sign-up step. |

### 1.3 Still missing

| # | Area | What the app needs |
|---|---|---|
| C8 | Saved addresses (partly) | The map pin is in (`lat`, `lng`; the app picks it on a Google Map and doesn't use `mapUrl`). Still no documented `propertyType` or `floor`: the app sends both; please confirm they're kept. |
| C9 | Reviews (partly) | `rating`, `reviewsCount` and `jobsDone` on `GET /companies` (the app makes one extra call per company today); reviews for Cleany's own team; the list of review tags. |
| C10 | Booking attachments | Upload photos/videos with a booking request (up to 6 files). Still no endpoint; the field is hidden. |
| C16 | `GET /bookings` rows | `companyId`, company `kind`, `types`, `hours`, `workers`, address summary. |
| C17 | Final quotation | Per-service prices and the date it was sent (only `work` and `duration` today). |
| C18 | Companies (partly) | Languages, response time, badges, promotions, package level; `logo` is null live. |
| C19 | Service descriptions | What's included / not included per Cleany service (`""` today). |
| C20 | Notifications (partly) | The `kind` values and `data` keys (a `group` filter was added). |
| C21 | Notification settings | Channel switches (push / SMS / email). |
| C22 | `GET /support` | Phone / WhatsApp, address, opening hours; FAQ categories. Live: 0 FAQs. |
| C23 | Profile photo | A photo field and upload. |
| C24 | Devices | Device name/model; sign out one device. |
| C25 | Estimate | The `discount.kind` values. |

### 1.4 New questions from the 12 Nov update

| # | Topic | Question |
|---|---|---|
| C30 | Request bodies | Almost every new POST/PATCH body is `{type: object}` with an example only (cart, quote, orders, addresses, review, support messages). Please add schemas, `/shop/quote` especially. |
| C31 | `/shop/delivery` | The `visit` option has only `bookingId`, `ref`, `startAt`: please add the end time and the address. |
| C32 | Shop order list | Rows have no items; the app reads each order's detail. Please include the items (or a summary). |
| C33 | Products | No rating, no "used by our team" flag, no stock count unless low; categories and products have no photos live. Order items don't keep the product's shop category. |
| C34 | Support request types | No "late arrival" or "quality" type (the design has them); the app sends those as `booking`. |
| C35 | Payments | The list of payment `status` and `kind` values (the example only shows `succeeded` and `charge`). |
| C36 | Overlap | `/search/home` returns `shopOpen` and categories, which overlap with `/app/config`. Which one is the source of truth? |

### 1.6 Content still built into the app (no API field) — found 12 Nov in the data audit

The app uses the API for every value the API sends (names, photos, icons, prices, materials rate, company logo/cover/hours/areas, shop data, FAQ, legal). These are still the app's own text or images, because the API has no field for them:

| # | Where | What the API should add |
|---|---|---|
| C37 | Photos | `photo` is null for every service, every shop product, and every company logo and cover; form types have no `photo` field. The app falls back to its own pictures. Please upload photos (and add `photo` to types). |
| C38 | Cleany's own company | Cleany only appears inside `/catalog/{key}.providers`: no `about`, cover, logo, badges, areas or languages. `/companies/{id}` answers `COMPANY_NOT_FOUND` for Cleany. |
| C39 | "Good to know" sheet | The tips and rules (reschedule until 24 h before, late-cancellation %, the per-category tip such as "tell us about pets and fragile items") are app text. Please add them per category, or general booking-policy fields (`rescheduleMinHours`, `lateCancelFeePct`) to `/catalog`. |
| C40 | Service detail | No service summary or "included / not included" lists (`description` is `""` for every type). |
| C41 | Booking form | No names for the time-of-day windows (only `k`, `from`, `to`), no category groups ("Cleaning" / "Maintenance") with their subtitles. |
| C42 | Companies | No jobs count, response time or languages (those stat cells are hidden). |


### 1.7 Found 13–14 Nov (addresses, profile, paging)

| # | Topic | What the app needs |
|---|---|---|
| C43 | **Service areas** (P2) | No endpoint lists the areas. The app has its own 12 areas (names in English and Arabic, zone numbers) and rough map outlines to pick the area from the address pin. Please add `GET /areas`: `key`, names (en/ar), zones, and a boundary (polygon or bounds) per area, so new areas don't need an app update. |
| C44 | Property types | The allowed `propertyType` values aren't listed. The app offers `apartment`, `villa` and `office` (townhouse was removed: please confirm the server maps an old `townhouse` to `villa` or still accepts it). |
| C45 | Address numbers | The app takes zone, street and building as digits only, up to 6 each. Please document the server's limits (and whether `zone` must be 1–98). |
| C46 | Default address | Please confirm that `PATCH /addresses/{id}` with `isDefault: true`, or a new address sent with `isDefault: true`, clears the previous default on the server. |
| C47 | Verified contacts | The app no longer lets a verified email or mobile be changed (the member contacts support). Should `POST /profile/email` and `POST /profile/phone` also refuse a change to a verified contact? |
| C48 | `GET /notifications` paging | The reply has `items`, `total`, `page`, `pageSize` but no `pages`, unlike the other lists. Please add `pages` (the app works it out from `total` meanwhile). |

### 1.8 Full audit, 14 Nov (every screen, start to end)

Checked against the spec (identical to the live `/api/openapi.json`) and live public GETs. Signed-in replies couldn't be checked live (no test account, C2). Items already listed above are not repeated; additions to them are in 1.9.

#### Auth

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C49 | `/forgot-password/verify` vs the spec intro | Contradiction: the intro says codes are valid **1 minute** (`expiresInSeconds: 60`), `forgot-password/verify` says **10 minutes**. Which is right for each code (sign-up, sign-in, reset, email/phone change)? | — | P2 |
| C51 | `/auth/login`, `/register/verify`, `/otp/verify` | `deviceName` is accepted but never returned anywhere (see C24). | `deviceName` | P3 |

#### App config, version, maintenance

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C52 | `GET /app/version` (or `/app/config`) | No maintenance flag: the app can't tell at start that maintenance is on, or until when. | `maintenance {on, message, until}` | P2 |
| C53 | `GET /app/version` live | `minVersion`, `latestVersion` and `storeUrl` are `null` on Android and iOS: forced/optional update can't work and has no store link. | set the values | P2 |
| C54 | `GET /app/config` | Response has no schema. Live keys: `categories[{key,visible}]`, `nextAvailable{enabled,when,who,everyDays,aheadDays}`, `shop{enabled,homeBanner}`. Also missing: `nextAvailable.max` (app uses 4) and a default category/type for a new visitor (app uses `residential_cleaning` / `res_regular`). | `nextAvailable.max`, `defaultCategory`, `defaultType` | P3 |
| C55 | headers | The app sends `X-Locale` as well as `Accept-Language`: which one does the server read? | — | P3 |

#### Profile, devices, legal

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C56 | `GET /devices` | Lists push registrations, not signed-in sessions, so it's empty until push works for the new package. Need a sessions list and sign-out per session / all others. | `GET /sessions` → `id, deviceName, platform, model, appVersion, lastSeenAt, current`; `DELETE /sessions/{id}`; `POST /sessions/sign-out-others` | P2 |
| C57 | `GET /legal/{kind}` | A public web URL for the privacy policy (the stores need one) and a "what changed" summary when the member is asked to accept again. `LEGAL_NOT_FOUND` comes as HTTP 200 and isn't listed as an error. | `url`, `changes` | P3 |
| C58 | `/addresses` | `accessNotes` exists in the spec; the app keeps access notes per booking instead. Decide one place. `label` is free text: please add `kind` (`home`/`work`/`other`) next to `label` (the app guesses the kind from the English label). `POST` replies only `{id, isDefault}`, so the app reloads the list. Errors not listed: `VALIDATION_ERROR`, `AREA_NOT_FOUND`, pin outside an area. The example still has `mapUrl` (the app doesn't send it). | `kind`; the full address in the reply | P3 |

#### Notifications, offers & news

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C59 | `GET /notifications` | Items have no `group`; the query enum is `bookings, shop, support, messages` but the design's filter chips are `bookings, offers, support, shop`. No unread count per group. | `group` on items; `unreadByGroup`; align `messages`/`offers` | P2 |
| C60 | `GET /notifications` `data` | Keys to open the right screen aren't documented; the app only reads `bookingId`/`ref`, so shop and support notifications open nothing. Same keys as the push payload please. | `bookingId, orderId, supportRequestId, updateId, ref, screen` | P2 |
| C61 | `/notifications/settings` | Each item needs an `icon`/`group`; always-on types (booking updates) aren't returned, so the design's locked row can't be shown. | `icon`, `group`, `locked` | P3 |
| C62 | `GET /updates` live | `photo` is null on every item. No `book` link kind (the design has "Book now"), no button `label`, no company on an offer linked to a category. | `photo`, link kind `book`, `cta.label`, `companyId` | P2 |

#### Support, FAQ, support requests

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C63 | `GET /support-requests` | Rows have only `id, ref, type, status, booking, hasReply`: no dates or preview (the list shows 1 Jan 1970 when `createdAt` is missing). | `createdAt, updatedAt, lastMessage` | P2 |
| C64 | `GET /support-requests/{id}` | The example has only `ref, status, messages`. Need `id, type, description, contactPhone, createdAt, updatedAt, booking {id, ref, startAt, serviceName}, photos[{id,url}]`, the `from` values, an agent name, and a resolution (`reclean`/`refund`/…). | as listed | P2 |
| C65 | support types and limits | No list of request types with en/ar names and icons (the app has 6 built in; `app` and `account` exist on the API but aren't in the form). Status enum: the app also accepts `reviewing, in_progress, closed` — which are real? `description` and reply `body` limits; photos on a reply; photos are Bearer-only (no signed/thumbnail URL). `POST /feedback` `message` limits (the app uses 10–1000). | `GET /support/types`; limits | P3 |

#### Home, catalogue, companies, search

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C66 | (none) | Home's featured services slides come from the app's own list. | `GET /home/featured` or a `featured` flag on types | P2 |
| C67 | `/catalog` or `/profile` | First-booking offer: whether this member still qualifies (the card shows when they have no bookings; `pct` falls back to 15; the button always opens residential cleaning). | `firstBookingEligible`, `firstBooking.pct`, `firstBooking.category` | P3 |
| C68 | `/catalog` | Labels for `family` (`cleaning`, `maintenance`, `repair`, `facility`, `other`): the key is sent, the name isn't. | `families[{key, name}]` | P2 |
| C69 | `/catalog/{key}` | Estimate inputs per type are built into the app (`rate`, `min_h`, `base`, `room`, `bath`, `sqm`, `auto_workers`, `round_to`): they set the interim price, the hours/team sent to `/availability`, and whether a type is quote-only. | per-type pricing inputs | P2 |
| C70 | `/catalog` | Cleany's hourly services come from a built-in list (`regular`, `move`, `postfinish`, `deep`, `office`): a new Cleany hourly type never shows as a service card. Quoted-service tiles (AC, plumbing, painting) and "extra services" are built in too. | a `services` list per category | P2 |
| C71 | `/catalog` | `maxTeamSize`: the app says 3, the form offers 1–5. Booking confirmation note ("Cleany confirms the exact arrival time…") is app text. | `maxTeamSize`, `confirmNote` | P2 |
| C72 | `/catalog/{key}`, `/companies/{id}` | Opening these adds them to "recently viewed"; the app pre-loads all 11 categories and every company at start, so recently viewed becomes everything. Need `record=false` (as `/search` has) or a bulk read. | `record=false` | P2 |
| C73 | `/catalog` | Start-up needs 1 + 11 + 2×companies calls. Please allow `include=types,providers` on `/catalog`, and add `about`, `website`, `materialsPerHour`, `rating`, `reviewsCount` to `/companies` rows. | `include=` | P2 |
| C74 | `/companies` | `featured` flag, listing `level`, `coverPosition`; partner provider rows in `/catalog/{key}` have no `areas`, so the app can't hide partners that don't serve the customer. `/companies?area=<unknown>` answers an empty success, `/companies/nearby` answers `AREA_NOT_FOUND`: make them agree. Reviews: `items[].id`. | `featured`, `level`, `coverPosition`, `areas`, `id` | P2 |
| C75 | `/catalog`, search | No search keywords/synonyms per category, and names come in one language only (the app's search can't match the other language). `/search/suggest`, `/trending`, `/recently-viewed` exist but the app doesn't call them yet (app-side). | `keywords[]`, `nameAr` | P3 |

#### Availability and estimate

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C76 | `GET /availability` | Doesn't take the customer's area or address, so the app can offer times for a company that doesn't serve them; the booking then fails at the end with `AREA_NOT_SERVED`. Same for `POST /estimate`. | `area` or `addressId` | P2 |
| C77 | `GET /availability` | Should take the form's answers (`rooms`, `bathrooms`, `size`, `workers`, `hours{}`) so the server works out hours and team itself (today the app sends its own estimate). `types` is optional live but the default isn't documented. `teamSize` here vs `workers` in `/estimate`: please use one name. Add `no_team` to `reason` (today "no trained team" and "booked" both read `full`). A per-window `promo` flag instead of the app applying `discounts.morning` itself. | as listed | P2 |
| C78 | `POST /estimate` | Body has no schema: `hours` shape (`{typeKey: h}`, range), `workers` (`"auto"` or 1..?), `materials` (`company`/`customer`), `size` unit; `quote` reason values; rate limit (the app calls it on each form change, cached). | schema | P2 |

#### Booking form and `POST /bookings`

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C79 | (none) | **The booking form itself** (steps, fields per family, required rules, option lists in en/ar, limits) is built into the app, though the server already has it ("shared by cleany.qa/book, the dashboard and the app"). A new category the app doesn't know can't be booked. | `GET /booking/form` (or `/catalog.form`) | P2 |
| C80 | `POST /bookings` | **Answers the API has no field for, so they're lost today:** `propertyType` (apartment, villa, office, commercial, other), `frequency` (once/daily/weekly/monthly), `equipment` (cleany/customer), `started`, `urgency`, `problemLocation`, `requiredServices[]`, `contract`, `facilityType`, `totalArea`, `floors`, `facilityUnits`, `units`, `taxNumber`, and the terms version accepted. | as listed | **P1** |
| C81 | `POST /bookings` | **Recurring bookings:** the form asks how often (weekly etc.) and shows "repeats weekly", but the API has no recurrence. | `frequency` + how repeats are created | **P1** |
| C82 | `POST /bookings` `address` | No `lat`, `lng`, `buildingName` (separate from `building`), `floor`, `propertyType`: the saved address's pin is lost on the booking. | as listed | **P1** |
| C83 | `POST /bookings` | Undocumented values: `contact.type` (individual/business), `contact.company`, `payment` (`cash`, `card_on_site`, `pay_link`, later `online`), `schedule.type`, `workers`, `materials`. Attachment limits for C10: 6 files, 10 MB image, 40 MB video, 100 MB total, file types. | enums | P2 |

#### My bookings (list and detail)

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C84 | `GET /bookings` rows | Missing: `reviewed` (the Rate button shows on every completed booking), `completedAt`, `cancelRequest.status`, `arrivedAt`, `endAt` (the app adds the hours to the start), counts per tab (3 calls today for the badges). `company` is a name string, not `{id, kind, name}`. | as listed | P2 |
| C85 | `GET /bookings/{id}` | **Timeline**: the field name and shape (`timeline[] {status, at, note}`) aren't documented; the app builds one entry from the status. Also `onWayAt`, `arrivedAt`, `startedAt`, `completedAt`, `createdAt`, `rescheduled` (count), `confirmedWhen {date, window, alt}`. | as listed | **P1** |
| C86 | `GET /bookings/{id}` | **Price breakdown**: `money {lines[{type, hours, rate, workers, amount}], services, materials, discount{kind, pct, amount}, vat, total}` — today only the total shows. `payment` (method) field name. | as listed | **P1** |
| C87 | `GET /bookings/{id}` | **The form's answers** aren't returned (`rooms`, `bathrooms`, `size`, `materials`, `equipment`, `frequency`, maintenance answers, `description`), so the detail can't show what was asked, and "repeats …" can't show. | `answers {…}` | **P1** |
| C88 | `GET /bookings/{id}` | `team[] {id, name, photo, role, phone}` (only names today); `checklist[] {label, state: done/skipped, reason}` (always empty); `address.buildingName`, `address.floor`, `notes.parking`; `cancelRequest {id, reason, note, at, fee, refund, free, status}` and `cancel {reason, at, fee}` (the cancellation card never shows); `can.review` + `reviewUntil` (server 30 days vs app 21). | as listed | P2 |

#### Booking actions, rating

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C89 | `GET /bookings/{id}/policy` | `cancel.refund`, `cancel.lateFeePct`, `reschedule.minHours`, `freeCancelHours` given up front (the 50 % / 24 h text is app constants); `reason` values (matched by substring today). | as listed | P2 |
| C90 | cancel / decline | `POST /cancel-request` `reason` values the app sends: `plans`, `mistake`, `time`, `price`, `other` — please accept and document them. Quote/visit decline: a `reasonKey` (`price`, `time`, `other_co`, `not_needed`) next to the free text. `quotes.final.declineReason`, `declinedAt`, `basis` (site visit or review). `visit/decline` replies `quote_declined` (not `visit_declined`) and doesn't list `BOOKING_NOT_FOUND`. | as listed | P3 |
| C91 | `POST /bookings/{id}/review` | `tags`: the spec example sends text ("On time"), the app sends ids (`punctual`, `thorough`, `friendly`, `respectful`, `value`, `missed`, `late`…). Pick ids and give their labels. `review.status` values, comment limit (app 600), `review.id`, `review.createdAt`. | as listed | P2 |

#### Payments and receipts

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C92 | (none) / `GET /bookings/{id}` | **Money owed**: `due {amount, reason: pay_link/late_fee/outstanding, expiresAt}` on the booking (a customer can't see a late fee even before card payment exists), and `POST /bookings/{id}/pay` once the gateway exists (C6). | as listed | P1 (with C6) |
| C93 | `GET /payments` rows | Booking summary per row (`categoryKey`/`types`, `company`, `startAt`) — rows whose booking isn't loaded are dropped; `receiptNo`/`hasReceipt` (one receipt call per row today); `refundOf`; `card {brand, last4}`, `txn`, `collectedBy`, `collectedAt`, `paidAt`. Are Shop payments in this list? | as listed | P2 |
| C94 | `GET /bookings/{id}/receipt` | `card`, `txn`, `collectedBy`, `refunds[]`, visit `startAt`/`endAt`, company address/phone/VAT number (Cleany's address is app text). `?format=html` needs Bearer, so it can't be opened or shared: add a signed link. | as listed | P3 |

#### Shop

| # | Endpoint | Gap | Fields / params | P |
|---|---|---|---|---|
| C95 | (none) | Shop order receipt. | `GET /shop/orders/{id}/receipt` | P2 |
| C96 | `GET /shop/orders/{id}` | `payment {amount, cardBrand, cardLast4, txn, paidAt, refundedAt, receiptNo}` (the spec has only `method`, `status`); `payment.status` values (`due`, `collected`, `paid`, `refunded`, `void`); `history[] {status, at, by}` incl. a moved delivery. | as listed | P2 |
| C97 | `GET /shop` | Category `icon`, `tint`, `photo`, `order` (a new category key gets a grey tint); names in both languages. `pageSize > 100` returns `VALIDATION_ERROR` but still sends data. `/shop/categories` doesn't exist (fine if intended). | as listed | P3 |
| C98 | Shop misc | `GET /shop/cart` without `X-Device-Id` answers `CART_NEEDS_DEVICE` ("Sign in to use the cart.") and `freeOver: 0`, documented only on POST. `/shop/delivery` `why` values (`friday`, `closed`, `past`, `full`). `/shop/orders/{id}/cancel`: is `reason` required? `buy-again` `skipped` shape. `/track`: driver position or map link. Error codes for `/shop/quote`, buy-again, `PRODUCT_NOT_FOUND`, `SHOP_ORDER_NOT_FOUND`. | as listed | P3 |

#### Across the spec

| # | Gap | P |
|---|---|---|
| C99 | 38 GET responses are `data: {type: object}` with only an example (extends C30 from request bodies to responses). Several booking routes (`/bookings/{id}`, `/policy`, `/receipt`, `/visit/*`, `/quote/*`, `/reschedule`, `/cancel-request`, `/review`) have no `security` in the spec but need Bearer. A 401 reply has no `data` key; a 200 failure has `data: null`. | P2 |
| C100 | `GET /catalog` `booking.vatRate`: unit not documented (fraction or percent). | P3 |
| C101 | `GET /catalog` `booking.leadMinutes` / `daysAhead`: not marked required. | P3 |
| C102 | `GET /shop/orders/{id}`: no delivery window `from`/`to` on the order. | P3 |
| C103 | `POST /bookings` `problemLocation`: accept several places (array). | P2 |
| C104 | `POST /bookings`: `address.notes` allowed with `addressId`. | P2 |
| C105 | `GET /bookings/{id}`: type `answers`, `money`, `lines[]` in full. | P2 |
| C106 | `quotes.final`: `parts` shape; send `vat`. | P3 |
| C107 | `cancellation`: the company's decision note. | P3 |

### 1.9 Additions to earlier items (found in the 14 Nov audit)

| # | Addition |
|---|---|
| C1 | Not just evenings: live on 14 Nov, Najma (all week 08–20) is `full` in every window for 8 days; Cleany AC mornings are all `full`; Sidra (`sat_thu`) shows Friday as `full`/`closed` mixed (should be all `closed`); the same query gave different answers minutes apart. |
| C3 | See C85–C88 for the exact detail fields. |
| C4 | Also the policy `reason` values (C89), and `visit_declined` vs `quote_declined`. |
| C5 | See C80–C83: the exact missing fields. The app also doesn't send `addressId` yet (app-side, being fixed). |
| C6 | Also the `due` object and `POST /bookings/{id}/pay` (C92), and `payment: "pay_link"` on `POST /bookings`. |
| C7 | Risk today: the mobile is added after the account exists, so a mobile already in use only shows up after an email-only account was created. |
| C8 | `mapUrl` is still in the example; `accessNotes` unused (C58). |
| C9 | Two extra calls per company today (C73). Review tags: ids or text (C91). |
| C10 | Limits in C83. |
| C11 | More than the status message: see C63–C64. |
| C13 | No response schema; the app accepts only `everyDays` ∈ {1,3,7}, `aheadDays` ∈ {3,7,14}; max 4 built in (C54). |
| C14 | Live photos null; no `book` link kind; no CTA label (C62). |
| C16 | See C84. |
| C18 | Also `featured`, `level`, `coverPosition`, provider `areas` (C74). |
| C20 | See C59–C60. |
| C22 | Live `contact.email` is now `support@cleany.qa`; phone, WhatsApp, address, hours and FAQ categories still missing; `faqs: []`. |
| C24 | See C56 (sessions, not push devices). |
| C25 | Also the `quote` reason values (C78). |
| C27 | Still placeholders on 14 Nov. |
| C30 | Responses too (C99). |
| C33 | Live: all 18 products `photo: null`; `stock.left` is `null` when in stock. |
| C35 | Values the design uses: `status` `paid`, `refund_pending`, `refunded`, `partially_refunded`, `due`, `collected`, `outstanding`, `void`; `kind` `charge`, `refund`, `fee`. |
| C37 | Category photos are live now for all 11 categories; still null for services, types, products and companies. |
| C39 | Also `freeCancelHours` (24), `maxTeamSize`, site-visit length (2 h) (C71, C89). |
| C41 | `family` now exists on categories, but with no labels (C68); the Home group titles are still app text. |
| C43 | Also a lat/lng → area lookup on the server. |
| C44 | The booking form has 5 property types (adds `commercial`, `other`) vs the address's 3, and `POST /bookings` has no `propertyType` (C80). |

### 1.5 Behaviour to confirm (unchanged)

| # | Topic | Question |
|---|---|---|
| C26 | Account deletion | Decided 14 Nov: `DELETE /profile` deletes the account straight away, as it does now. No grace period. |
| C27 | Live content | Terms and privacy texts are still placeholders; the FAQs are empty. |

---

## 2. Partner app (`partner-api.cleany.qa`)

**Scope (decided 14 Nov):** the partner app does **not** register companies, has **no wallet** and doesn't create or edit services. It has two roles:
- **Admin** (owner/manager): current orders, order history, total orders, accept an order, assign employees, notifications.
- **Admin** also sees the team list and picks employees when assigning.
- **Employee**: signs in with email and password (like the admin); their own assigned jobs (active and past); Start and End only (no on-the-way / arrived); up to 4 optional photos at the end; cash collected; notifications. For inspection services: visit, inspect, write and submit the quotation; the customer accepts or rejects it in the customer app; then the job runs as usual.

| # | Area | What the app needs | Why |
|---|---|---|---|
| P1 | **Employee sign-in** (P1) | The API says team members have *no login* ("the office gives them work"). Needed: an employee login with email and password (like the admin), "my jobs" (active / past), one job, and the job actions limited to the employee's own jobs: `start`, `finish`, `payment` (cash amount), `inspection`, `final-quote`. No `on-the-way` / `arrived`: `start` should work from `assigned`. Push notices for assigned / removed / cancelled jobs. | The whole employee side depends on it. |
| P2 | **Photos when finishing** (P1) | `POST /orders/{id}/finish` takes no body. Needed: up to 4 optional photos after the work, with limits, returned on the order. | The employee submits pictures at the end of a job. |
| P6 | **Inspection without the initial estimate** (P1) | No `initial-quote` and no customer visit approval. The admin assigns the visiting employee straight from `received`; the employee sends `inspection` and `final-quote` for their own job; the customer accepts or rejects; accepted → the normal flow (accept, assign, start, finish, payment). | Decided 14 Nov. |
| P7 | Inspection photos (P2) | Up to 4 photos on `POST /orders/{id}/inspection`, shown with the quotation. | Employee inspection form. |
| P8 | Reject reason (P3) | Optional `reason` on `/unable`, shown to the customer. | Admin reject. |
| P9 | Cash amount (P2) | Rules when the cash collected differs from the order total. | Employee end job. |
| P18 | **Cleany Shop orders** (P1) | No Shop endpoints in the partner API. Admin: list/detail/accept/reject/assign; employee: picked, on the way, delivered with photos and cash/card. | Shop delivery flow in the partner app (decided 15 Nov). |
| P3 | **Order totals** (P2) | Counts for the admin's dashboard: total orders and per tab (`new`, `upcoming`, `active`, `past`), from `GET /orders` or a summary endpoint. | "Total number of orders". |
| P10 | Order detail schema (P1) | Document `GET /orders/{id}` (customer, address, notes, visit, inspection, quote totals, payments, timeline, `can`). | Admin order page reads guessed names today. |
| P11 | Time of day on orders (P2) | `timeWindow {key, from, to}`. | Accept sheet. |
| P12 | Free times to accept (P2) | `GET /orders/{id}/slots?day=`. | Accept sheet. |
| P13 | Site-visit times (P2) | `GET /orders/{id}/visit-slots`, visit length. | Site-visit sheet. |
| P14 | Quotation settings (P2) | `vatRate`, `validDays`. | Employee quotation preview. |
| P15 | Inspection statuses per tab (P2) | Which tab returns each inspection status. | Admin tabs. |
| P16 | Team load (P3) | `jobsToday` on `/team`. | Team list. |
| P17 | Start window (P3) | `startOpensAt` on the order. | Employee job. |
| P4 | **Test accounts** (P1) | A company owner login, team members (with employee logins once P1 exists), and orders in several statuses, including an inspection service. | Needed to test the partner flows live. |
| P5 | **Push notifications** (P2) | The list of notice kinds for admins and employees (new order, assigned, cancellation request, quotation accepted/declined…), with their `data` keys for opening the right screen. | Notifications screen and deep links. |

Not used by the partner app (scope): `/apply/*`, `/wallets*`, `/services*` (create/edit), `/profile*`, `/agreement*`, `/application`, `/timeline`, `/users` invitations.

---

## 3. Both apps

| # | Topic | What's needed |
|---|---|---|
| B1 | Push | Firebase projects/apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner` (Android + iOS APNs key). The device-register endpoints exist; push can't be tested until the apps are registered. |
| B2 | Errors | A list of error `code` values per endpoint (the apps translate them into English and Arabic messages). |
| B3 | Maintenance / forced update | Confirm the response for maintenance mode and `APP_UPDATE_REQUIRED` on any call (the customer app checks `/app/version` at start). |
