# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 17 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.

## Customer app: still not fixed (checked live, 17 Nov)

We checked every customer item again on the live customer API on 16 November (afternoon, test customer, read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟡 | **B1** | Push is configured (FCM for `cleany-ea0f7`, iOS APNs key uploaded; the device registers with `pushEnabled: true`). | Nothing for now: we are testing on real phones and will report what we see. |
| 🟡 | **C150** | Almost fixed: the older bookings are corrected. One left: CLN-40080 `cancelReason` = "Cancelled at the customer's request" (the company's words). | Put the customer's own reason on CLN-40080. |
| 🟡 | **C135** | Not fixed: CLN-40011 `instructions` = "Ask tQA test booking". | Fix the seed text. |
| 🟡 | **C154** | No answer yet: com_facade, com_hospital and deep_upholstery still have no `estimate` while their categories are `pricing: estimate`. | Confirm they're priced by quotation on purpose. |
| 🟡 | **C141** | Can't check without placing an order. | Nothing for now. |
| 🟡 | **C109, C157** | 0 of 50 services have a `summary`, `description`, `included`, `excluded` or `teamSize`. | Dashboard content (Cleany's team). |
| 🟡 | **C37** | Partly: all 11 categories now have a photo. Still `photo: null` on 50 of 50 services, 18 of 18 Shop products and 6 of 6 Shop categories. | Dashboard content (Cleany's team). |
| 🟡 | **C116** | 0 of 12 areas have an outline (`/areas`: `bounds`, `boundary`, `center` all null). | Dashboard content (Cleany's team). |
| 🟡 | **C108, C110** | `/catalog` `families` have no subtitle or photo; `booking.policy.confirmationNote` is null. | Dashboard content (Cleany's team). |
| 🟡 | **C118** | Partly: Cleany's page now has badges (verified, insured), languages and `partnerSince`; `about` is empty. | Fill "about" (Cleany's team). |
| 🟡 | **C18** | Sidra and Najma: only the "verified" badge, `languages: []`. | Dashboard content (Cleany's team). |
| 🟡 | **C53** | `GET /app/version`: `minVersion`, `latestVersion` and `storeUrl` are null. | Set them once the apps are in the stores. |
| 🟡 | **C158** | Owner action (Google Cloud), not visible from the API. | Restrict the Maps key. |

## Partner app: still not fixed (checked live, 17 Nov)

We checked every partner item again on the live partner API on 16 November (afternoon; ops@sidra.qa, desk@sidra.qa, ops@cleany.qa, E1001–E1004; read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟡 | **P58** | Almost fixed: `field` is now sent and the text is plain. The English `message` still starts with the field name: "pageSize: Up to 100." | Drop the field name from `message` ("Up to 100."). |
| 🟡 | **B1** | Push is configured; the spec says every notice is pushed within a minute with `noticeId`. | Nothing for now: we are testing on real phones (admin and team logins) and will report. |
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
| 🟡 | **C109, C116, C37, C108, C110, C118** | Dashboard content for Cleany's team: service summaries and what's included, area outlines, photos (services, products, Shop categories), family subtitles, the confirmation note, Cleany's "about". | Until filled, those parts of the apps stay hidden |
| 🟡 | the rest | Smaller items: documentation, wording, seed data, Arabic names (sections 2–4). | Polish and clarity |

---

## 1. Blocking our testing (P1)

| # | Server | Needed |
|---|---|---|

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
| C150 | `booking.cancelReason` | One booking left: CLN-40080 still has the company's words in `cancelReason`. | P3 |
| C135 | seed `CLN-40011` | `instructions` still "Ask tQA test booking". | P3 |
| C154 | `/catalog` types | `com_facade`, `com_hospital` and `deep_upholstery` have no `estimate` (priced by quotation) although their categories are `pricing: estimate`. Please confirm that's intended; the app shows "Price by quotation" for them. | P3 |
| C141 | `POST /shop/orders` | Remove only the ordered lines from the cart. Reported done; not checked (needs an order). | P3 |

### Partner API (`partner-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| P58 | validation messages (`VALIDATION_ERROR`) | `field` is sent now; the English `message` still starts with the field name ("pageSize: Up to 100."). | P3 |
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
| C109 | Each service's summary, what's included / not included, and team size |
| C37 | Photos: services (0 of 50), Shop products (0 of 18) and Shop categories (0 of 6). The 11 service categories have theirs, thank you. |
| C108 | A short line (and icon/photo) under each service family |
| C110 | The booking confirmation note ("the company confirms within…") |
| C116 | The area outlines (`bounds` / `boundary`) |
| C118 | Cleany's own company page: `about` (badges, languages and since are there now) |
| C18 | The partner companies' badges and languages |
| C53 | App minimum and latest versions, and the store links |
