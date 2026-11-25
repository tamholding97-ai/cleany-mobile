# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 17 November 2026

Thank you — the new code is live on both servers and the test accounts work. Both apps now run fully on your APIs (no built-in data), and we have tested them end to end on release builds. This is everything still open, in order. Numbers match our full list (`backend.md`), so you can reply per item.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

**Priority:** **P1** blocks testing · **P2** wrong or missing on a screen · **P3** small, or a question.

## Customer app: still not fixed (checked live, 20 Nov)

We checked every customer item again on the live customer API on 17 November (test customer, read-only). Only the items below are still open; everything else is done, thank you.

| | # | Checked live | What's needed |
|---|---|---|---|
| 🟡 | **C172** | Still open 25 Nov (CS-2026-0166 `/track`: no `destination`, `store`/branch location). Checked 24 Nov: `GET /shop/orders/{id}/track` sends the driver's `live.position` but no point for the **destination** (only `mapUrl`, a link) and none for the **serving branch**. The app reads the home from `mapUrl` and can't show the store on the map. | Add `destination {lat, lng}` (the address pin) and `branch {id, name, location {lat, lng}}` to `/track` (and the order). |
| 🟡 | **C173** | Still open 25 Nov (no `etaOriginal`/promised arrival on `/track`). `/track` has `live.eta` (one instant) or `tracking.eta`, but not the arrival **promised** at acceptance, so the app can't say "Updated arrival … · Originally …". | Send the first promise as instants (e.g. `etaOriginal {min, max}`, or `delivery.eta` as `{from, to}` instants) next to the live one. |
| 🟡 | **C175** | Live 24 Nov: `/shop/mart` lists only Cleany's shop (`stores: []`, `brands: []`), so the app still shows the one Cleany shop. Cleany's shop has no `logo`/`cover` either. | Onboard the partner shops (with logos, covers, branches and areas) — dashboard content. |
| 🟡 | **C161** | No company has a logo: `/companies` and `categories[].providers[].company` send `logo: null` for Cleany, Sidra and Najma (the app shows initials). | Upload each company's logo (Cleany's team / partners). |
| 🟡 | **C162** | No category has `tips` (0 of 11): the "Good to know" list on a category page stays empty. | Add 2–4 short tips per category, EN + AR (Cleany's team). |
| 🟡 | **C163** | Shop: 0 of 18 products have a `description`, and 0 of 6 Shop categories have a photo (the app draws a neutral illustration until photos come, see C37). | Product descriptions and Shop category photos, EN + AR (Cleany's team). |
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
| 🟡 | **P36** | Can't check: no order is `quote_accepted` on the live server (CLN-40058 is `quote_sent`). The spec now describes the right days and window. | Nothing; we'll test it on the next accepted quotation. |
| 🟡 | **P43** | Can't check: `items[].photo` is sent but `null` on every Shop order and delivery, because none of the 18 products has a photo (C37). | Add product photos (Cleany's team); we'll check after. |
| ⏳ | **P53** | The driver and inspector pickers list "Sample: …" staff (seed data). Backend, 21 Nov: they keep most services bookable until Cleany's real team is entered. | Remove them at go-live. |
| 🟡 | **P56** | **Fixed 25 Nov evening:** `GET /staff/live`, the partner `GET /shop/live` and the customer's `GET /shop/live` now answer a ticket (`url`, `path: /socket.io`, `ticket`). Still to check: `order`/`position` events arriving in the apps (the driver's page didn't update by itself after the shop's decision; a 10-minute-late push came instead). | Confirm events are emitted on every step (incl. a shop's decision) and on each position. |
| 🔴 | **P61** | Owner, 25 Nov: the delivery photo is **always** required — a driver can never deliver without one. The partner app no longer offers "Can't take the photo" or the shop's approve/refuse, and its Delivered button stays off until a photo is uploaded for the attempt. | Disable the no-photo exception server-side: `POST /staff/deliveries/{id}/no-photo` and `POST /shop/orders/{id}/no-photo` should refuse, and `POST /staff/deliveries/{id}/delivered` must require a photo for every attempt (no approved exception, no visit-team skip unless the owner says otherwise). |
| 🟡 | **P57** | No driver set up (still so 25 Nov: `isDriver: false`, so no driver photo can be set for E1003/E1004): `GET /staff/me` → `driver: null` for E1003/E1004 (Cleany's team), so the app shows no "Taking deliveries" switch and `/shop/orders/{id}/candidates` can't put available drivers first. | Mark Cleany's delivery staff as drivers (`PATCH /team/{id}/driver`, dashboard). |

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

**Closed 25 Nov (after delivery 8):** C174 (`driver.photo {url, updatedAt}` on orders and `/track`, private, `GET /shop/orders/{id}/driver-photo`; the app shows it; `driver.vehicle` still not sent and `plate` null, as no driver is set up, P57), P58 (answered: positions stay live while under way; the partner app re-sends the last place while standing still), P59 (answered: the delivery photo is camera only; the app opens the camera only, and "can't take the photo" goes to the shop).

**Checked and closed 20 Nov:** P51 (parallel assigns of one member to overlapping visits: one 200, the other `MEMBER_NOT_FREE`), P52 (repeated accept/assign answer 200 with the order), P49 (`AMOUNT_TOO_HIGH` EN/AR, nothing recorded), C141 (an item added while an order is placed stays in the cart). Thank you.

| # | Server | Endpoint | What happens → what's needed |
|---|---|---|---|
| P36 | partner | `/orders/{id}/slots` | For a `quote_accepted` order (CLN-40010) the slots ignored the customer's day and time of day. The spec now describes the right days and window; no `quote_accepted` order on the live server to check. |

---

## 3. Missing or unclear fields

### Partner API (`partner-api.cleany.qa`)

| # | Endpoint | Needed | P |
|---|---|---|---|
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
