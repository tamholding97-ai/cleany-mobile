# Cleany — remaining backend API work

What the mobile apps need that the APIs don't provide yet. The list was made by comparing the apps (built from the approved design, prototype v1.7) with:

- Customer API: `https://app-api.cleany.qa/api/docs` (Cleany Mobile API 1.0.0)
- Partner API: `https://partner-api.cleany.qa/api/docs` (Cleany Companies API 1.0.0)

Checked on 11 Nov 2026 against the live specs (`/api/openapi.json`); the customer section was updated on 12 Nov after the Swagger update, and on 14 Nov (section 1.7).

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
| C7 | **Sign-up contacts** (P1) | `POST /auth/register` should accept both email and mobile (the form asks for both). | Open (still "exactly one of"). |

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

### 1.5 Behaviour to confirm (unchanged)

| # | Topic | Question |
|---|---|---|
| C26 | Account deletion | `DELETE /profile` deletes straight away; the design had a 30-day grace period. Which is right (legal check)? |
| C27 | Live content | Terms and privacy texts are still placeholders; the FAQs are empty. |
| C29 | Two-factor | Decided 14 Nov: not used in the customer app (the 2FA endpoints can stay for other clients). |

---

## 2. Partner app (`partner-api.cleany.qa`)

These are the gaps known so far from the spec. The partner app's API integration starts after the customer app, and this section will be completed then.

| # | Area | What the app needs | Why |
|---|---|---|---|
| P1 | **Team-member logins** (P1, decision needed) | The API says team members have *no login* ("the office gives them work"). If employees should run their own jobs on their phones (on the way, arrived, start, checklist, finish, payment), the API needs: a team-member sign-in (employee ID or mobile + password/OTP), "my jobs" for a date range, one job, the same job actions as `/orders/{id}/...` limited to the member's own jobs, an issue report to the supervisor, and push notices for assigned / removed / cancelled jobs. | Without it, the employee view in the Partner app can only run on sample data. The company's owner/manager runs each visit instead. |
| P2 | **Packages vs category wallets** (P1, clarify) | The design has Basic / Premium / Enterprise packages (30 days). The API has a main wallet plus one wallet per category, with each order's fee taken from it, and no package endpoints. Please confirm the category-wallet model replaces packages. | The app's Wallet screens follow whichever model is confirmed. |
| P3 | **Online / card top-ups** (P2) | Card or online payment to add funds to the wallet (only bank transfer exists). | "Add funds" is bank transfer only. |
| P4 | **Test accounts** (P1) | A company owner login with active services, team members and orders in several statuses; plus an application in progress. | Needed to test the partner flows live. |
| P5 | **Push notifications** (P2) | The list of notice kinds sent to companies (new order, cancellation request, low wallet …), with their `data` keys for opening the right screen. | Deep links from notices. |

---

## 3. Both apps

| # | Topic | What's needed |
|---|---|---|
| B1 | Push | Firebase projects/apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner` (Android + iOS APNs key). The device-register endpoints exist; push can't be tested until the apps are registered. |
| B2 | Errors | A list of error `code` values per endpoint (the apps translate them into English and Arabic messages). |
| B3 | Maintenance / forced update | Confirm the response for maintenance mode and `APP_UPDATE_REQUIRED` on any call (the customer app checks `/app/version` at start). |
