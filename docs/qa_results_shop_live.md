# Shop live check: customer app against the live Cleany Mart API (24 Nov 2026)

Branch `shop` (local), release build (`flutter build apk --release -t lib/main_prod.dart`, upload key, so the map renders), emulator-5556, test customer +974 5512 3456. The partner side was driven through the partner API (ops@cleany.qa, driver E1003 Ana Reyes). Live writes: `docs/e2e-writes.md` (24 Nov section).

`flutter analyze`: 0 errors, 0 warnings. `flutter test -j 2`: 762 passed.

## Results

| # | Check | Result |
|---|---|---|
| 1 | `/shop/mart`: today only Cleany's shop (`featured: cleany`, `stores: []`), so the Shop tab opens the one shop directly | PASS |
| 1 | Catalogue: categories, Best sellers, a category page | FAIL → FIXED: every category answered "This address doesn't exist." (the read sent `addressId` without the token) |
| 1 | Search ("mop", "dish"): categories and products | PASS |
| 1 | Sort sheet | Not shown with one shop: the sort sheet lives on the many-shops category page (`StoreCategoryPage`). The server's orders checked by API: `featured`, `best_sellers`, `price_asc`, `price_desc`, `name`, `newest` each give a different order (`bestsellers` is rejected, and the app doesn't send it) |
| 1 | Cart, free-delivery bar, checkout: windows from `/shop/delivery` (now delivery `offered: false` today, so not shown), addresses, **Cash on delivery only** | PASS |
| 2 | Order CS-2026-0163 placed (QAR 22), "Order placed" page, Track order | PASS |
| 2 | Accepted → Packed (driver Ana Reyes shown) → On the way: the page follows each step | PASS (polling: `GET /shop/live` answers `LIVE_OFF`, "Live updates aren't on yet", so the app falls back to `/track` and the order list) |
| 2 | On the way, no position yet: "Ana Reyes is on the way · about 60 min" with the steps | PASS (estimate fallback) |
| 2 | On the way with positions (4 sent with `POST /staff/position` as E1003): the page switches to the live Google map: home pin, rider marker, "Heading to you · Arrives in 9 min", "Estimated arrival 3:18 PM", courier + Call; the rider moves and the ETA updates (5 min, 3:14 PM) | PASS |
| 2 | Delivered (delivery photo + cash): "Delivered today, 3:12 PM", delivery photo, "Paid in cash on delivery", Buy again, Return items; the push "Delivered" | PASS |
| 3 | Return items: reasons from `/shop/returns/reasons` (4, with `photoRequired`), "Choose at least one item." and "Add at least one photo." enforced, photo from the gallery, sent: RT-2026-0001 page (money back QAR 22 incl. delivery fee, photo, updates) | PASS; FAIL → FIXED: "Add at least one photo." stayed after the photo was added |
| 3 | After the return: the order page still offered "Return items" (the server says `canAsk: false`, "A return of this order is already under way.") | FAIL → FIXED: the app re-read an order's details only when its status changed |
| 3 | My returns list and detail; Cancel return (confirm sheet) → "Return cancelled", updates list | PASS |
| 4 | Arabic: Shop page, empty cart, profile, the live order page (RTL map card, steps, courier) | PASS; FAIL → FIXED: "يصل خلال 5 دقيقة" (now plural: 5 دقائق) |
| 4 | Offline on the live order page: the map and card stay as they were, no crash, no error; back online it updates by itself | PASS (no "offline" hint shown; acceptable) |

## Fixes (local commits on `shop`)

| Commit | Fix |
|---|---|
| `ac3cec2` | Shop reads that name the customer's saved address (`addressId`) go signed in; a guest's stay public |
| `dc341f3` | Arabic "arrives in N minutes" plural on the live map |
| `05913ed` | An order is read again when its list row moves without its status (return, payment, step, driver, `can`) |
| `37f0a21` | Return form: an error goes once it's fixed |

The owner's `5db8b19` (no route line on the live map) is in the last build; the map was not re-checked on it (needs another order on its way).

## Server notes

- `GET /shop/live` → `LIVE_OFF` for the customer: Socket.IO isn't on yet on the App API; tracking works by polling.
- `GET /shop?category=…&addressId=…` without a token answers `success: false` "This address doesn't exist." (fine for a guest; the app now sends the token).
- Return money back includes the delivery fee (QAR 22 for a QAR 12 item): the server's choice.

## Partner API: driver location and live (from `https://partner-api.cleany.qa/api/openapi.json`)

- `POST /staff/position` (team member): `lat`, `lng` (required), `heading`, `speedKmh`, `accuracyM`, `at` (up to an hour old, for offline ones). About every `every` s (5) from picked up until delivered, also from the background; one per 2 s kept (`kept: false` otherwise); answers `tracking`, `every`, `orders[{id, ref, km, etaMin}]`; `tracking: false` → stop. Verified live: it drives the customer's live map.
- `GET /staff/live` (team member): a Socket.IO ticket (`io(url, {path, auth: {ticket}})`, socket.io-client 4, connect within 2 min, new ticket per reconnection). Event `order {id, ref, status, at}`. `LIVE_OFF` when not set up.
- `GET /shop/live` (shop company: owner, manager, branch manager, orders): ticket; events `order {id, ref, status, at}` and `position {staffId, lat, lng, heading, speedKmh, at, orders[{id, km, etaMin, eta}]}`; branch-limited logins hear their branches only.
- Also new for drivers: `POST /staff/availability {available}`, `POST /staff/deliveries/{id}/arrived`, `/photo` (multipart, 1–4, `lat`/`lng`; needed before delivered), `/failed {reason}`; `POST /shop/orders/{id}/ready`; returns pickup (`/shop/returns/*`, `GET /staff/returns`).
- The partner app (`cleany-partner` main) sends no position and has no Socket.IO yet.
