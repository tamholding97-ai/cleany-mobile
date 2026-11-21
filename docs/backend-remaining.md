# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 17 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.

## Customer app: still not fixed (checked live, 20 Nov)

We checked every customer item again on the live customer API on 17 November (test customer, read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟡 | **C161** | No company has a logo: `/companies` and `categories[].providers[].company` send `logo: null` for Cleany, Sidra and Najma (the app shows initials). | Upload each company's logo (Cleany's team / partners). |
| 🟡 | **C162** | No category has `tips` (0 of 11): the "Good to know" list on a category page stays empty. | Add 2–4 short tips per category, EN + AR (Cleany's team). |
| 🟡 | **C163** | Shop: 0 of 18 products have a `description`, and 0 of 6 Shop categories have a photo (the app draws a neutral illustration until photos come, see C37). | Product descriptions and Shop category photos, EN + AR (Cleany's team). |
| 🟡 | **C169** | `/booking/form`: `total_area` (facility management, "Total facility area") is `required: true`. Owner wants it optional. | Set `required: false` for `total_area`, and accept a booking / `/estimate` without it. |
| 🟡 | **C109, C157** | 0 of 50 services have a `summary`, `description`, `included`, `excluded` or `teamSize`. | Dashboard content (Cleany's team). |
| 🟡 | **C37** | Partly: all 11 categories now have a photo. Still `photo: null` on 50 of 50 services, 18 of 18 Shop products and 6 of 6 Shop categories. | Dashboard content (Cleany's team). |
| 🟡 | **C116** | 0 of 12 areas have an outline (`/areas`: `bounds`, `boundary`, `center` all null). | Dashboard content (Cleany's team). |
| 🟡 | **C108, C110** | `/catalog` `families` have no subtitle or photo; `booking.policy.confirmationNote` is null. | Dashboard content (Cleany's team). |
| 🟡 | **C118** | Partly: Cleany's page now has badges (verified, insured), languages and `partnerSince`; `about` is empty. | Fill "about" (Cleany's team). |
| 🟡 | **C18** | Sidra and Najma: only the "verified" badge, `languages: []`. | Dashboard content (Cleany's team). |
| 🟡 | **C158** | Owner action (Google Cloud), not visible from the API. | Restrict the Maps key. |

## Partner app: still not fixed (checked live, 20 Nov)

We checked every partner item again on the live partner API on 17 November ( ops@sidra.qa, desk@sidra.qa, ops@cleany.qa, E1001–E1004; read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟡 | **P30** | Checked 20 Nov (`POST /staff/jobs/{id}/final-quote`, a material price −5, a qty 0): `field` is right (`materials[1].price`, `materials[0].qty`) and Arabic comes, but the message has lost its number: "At least ." / "يجب ألا يقل عن ". | Put the limit in the message ("At least 0.01." / "يجب ألا يقل عن 0.01"), EN and AR. |
| 🟡 | **P36** | Can't check: no order is `quote_accepted` on the live server (CLN-40058 is `quote_sent`). The spec now describes the right days and window. | Nothing; we'll test it on the next accepted quotation. |
| 🟡 | **P43** | Can't check: `items[].photo` is sent but `null` on every Shop order and delivery, because none of the 18 products has a photo (C37). | Add product photos (Cleany's team); we'll check after. |
| 🔴 | **P53** | The driver and inspector pickers list staff named "Sample: …" with no login (seed data on the live partner server, 20 Nov). | Delete the sample staff from every company, so admins can only pick real people. |

## Start here: the most important items

We re-checked these on the live servers on 17 November. Full details for each number are in the sections below.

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

**Checked and closed 20 Nov:** P51 (parallel assigns of one member to overlapping visits: one 200, the other `MEMBER_NOT_FREE`), P52 (repeated accept/assign answer 200 with the order), P49 (`AMOUNT_TOO_HIGH` EN/AR, nothing recorded), C141 (an item added while an order is placed stays in the cart). Thank you.

| # | Server | Endpoint | What happens → what's needed |
|---|---|---|---|
| P36 | partner | `/orders/{id}/slots` | For a `quote_accepted` order (CLN-40010) the slots ignored the customer's day and time of day. The spec now describes the right days and window; no `quote_accepted` order on the live server to check. |

---

## 3. Missing or unclear fields

### Partner API (`partner-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
| P30 | `/final-quote` errors | `field` and Arabic are there (20 Nov); the min/max messages miss their number ("At least ."). | P3 |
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
