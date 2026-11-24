# Cleany customer app: QA of the new multi-store Shop

**Branch:** `shop` (from `8757e1b`), local commits only, nothing pushed.
**Build:** `SAMPLE_DATA=true` (temporary, `assets/env/default.env`, reverted). A debug arm64 APK ran too slowly on the emulator (screens lagged several seconds behind input), so the device pass used a **profile** arm64 APK (same code, same env, debug-signed).
**Device:** Android emulator `Medium_Phone` (arm64, 1080×2400, 420 dpi, Android 17), demo customer +974 5512 3456 (sample account).
**Host:** 8 GB Mac, about 13 GB free disk (no disk action needed). Late in the run the host stalled badly (memory pressure from the emulator plus Gradle/Kotlin daemons; after a while every adb action took about 15 minutes even with the daemons stopped and `caffeinate` on). On-device testing was stopped there, so several items are **BLOCKED (host)**, not failed.
**Screenshots:** `/private/tmp/claude-501/-Users-mac-StudioProjects-cleany-mobile/a5b5ca65-f393-4ccb-b00c-0bf9774e0a9e/scratchpad/qa_shop/`

## Verdict

**The Shop flow works end to end in sample mode** (shop page → store → category → cart → checkout → order → tracking → delivered). Two app bugs were found and fixed, and two owner change requests were built. The live map stays blank in debug/profile builds because the Maps key doesn't list the debug SHA-1 (a config item, see below). Arabic/RTL, small screen, offline and the whole API-mode pass (B) could not be run on the device because of the host stalls.

**Counts:** 21 PASS · 0 FAIL open (2 found, both fixed) · 9 BLOCKED (7 host, 2 config) · 2 change requests done.

## A. Sample mode (`SAMPLE_DATA=true`)

| # | Item | Result | Evidence |
|---|---|---|---|
| 1a | Shop page: Deliver to "Home · The Pearl", cart button, search pill, Big brands near you + See all | PASS | `10_shop_page.png` |
| 1b | Filters Offers / Free delivery / Under 30 mins, several at once with AND (Offers → 3 open; Offers + Free → Lulu only) | PASS | `11b_filters.png` |
| 1c | All stores with "6 open now", one-line ETA + fee, offer badges (20% OFF, Buy 1 Get 1, 10% OFF) | PASS | `10_shop_page.png` |
| 1d | Closed store last, greyed, "Closed" badge, "Opens tomorrow at 7:00 AM" | PASS | `12_closed_store.png` |
| 1e | Deliver to: change address → list updates | BLOCKED (host) | — |
| 2 | Store page: banner, back, search (in-store), info card (25–35 min · Free · QAR 30), categories, Best sellers | PASS | `20_store_page.png`, `11c_store_page.png` |
| 3a | Category page: sort sheet; each order really sorts (low→high 17.50…24.00, high→low 45.00…, A–Z, offers first) | PASS | `31_sort.png`…`35_sort_offers.png` |
| 3b | Offer tags, + → − qty +, cart bar "N items · View cart · total" (2 × Ariel 15% + 2 × Downy B1G1 = QAR 88.90, correct) | PASS | `36_added.png`, `37_qty.png` |
| 4a | Cart: struck old prices, discount −30.10, delivery fee struck QAR 9.00 → Free, total | PASS | `40_cart.png` |
| 4b | Min order: "Add QAR 19.50 more to order" in the cart bar and the cart, Checkout off; at QAR 41 it turns on | PASS | `43_minorder_bar.png`, `44_cart_min.png`, `46_cart_ok.png` |
| 4c | Fee (?) sheet: Got it closes; Read about fees opens cleany.qa/fees in the browser | PASS | `41_fee_sheet.png`, `45_read_about_fees_browser.png` |
| 4d | Qty to 0 removes (bin icon at qty 1 seen) | PASS (bin shown; removal covered by tests) | `44_cart_min.png` |
| 5 | Checkout: address card + Change (Home/Work/Add a new address), arrival "35–45 mins", **Cash only** (no card), summary, Place order | PASS | `50_checkout.png`, `51_change_addr.png`, `54_checkout_lulu.png` |
| 6a | Basket conflict: + from Carrefour with a Lulu basket → "Start a new basket?" with Clear basket and add / Keep my basket; Keep kept Lulu | PASS | `60_basket_conflict.png` |
| 6b | Address change to an area the basket's branch doesn't cover → sheet | BLOCKED (host). Monoprix → Work (Lusail) correctly showed no sheet (Monoprix has one branch, it still delivers); Lulu (the brand with a Lusail branch) was not tried in time | `52_checkout_work_address.png` |
| 7 | Search across stores: "ariel" → "Searching all stores", "Found in 4 stores near you", rows per store with View store, × clear | PASS | `70_search_all.png` |
| 8–10 | In-store search ("Searching only in Lulu Hypermarket" seen), in-category search, empty results | Partly PASS (in-store line seen); the rest BLOCKED (host) | — |
| 11a | Order placed page, order in "Your orders" with its store | PASS (after fix 1) | `81_shop_orders_list.png` |
| 11b | Live tracking sheet: "#CS-… · Heading to you", Estimated → **Updated arrival** with **Originally** struck, 4 steps, courier with **Call only** (no chat), Deliver to, store row, Total + items, then Delivered page with timeline and Buy again | PASS | `80_track.png`, `90_on_the_way_live_page.png`, `85_track_t5.png` |
| 11c | Real Google map, markers, scooter moving, bubble text | **BLOCKED (config)**: logcat `Authorization failure … Ensure that the following Android Key exists: SHA1: AC:CE:2E:F0:5B:6E:12:8E:0F:1F:29:DD:07:C2:CF:6A:85:CB:C6:4F`. The key in the manifest only lists the release SHA-1s, so debug/profile builds get a blank map (no tiles, no markers). Keys not changed. Add that debug SHA-1 to the key (or use a separate debug key) to test the map on emulators; the release build should be checked once on a device. | `80_track.png` |
| 12 | Arabic (RTL), 360 dp + font 1.3, offline, pull-to-refresh on device | BLOCKED (host). The new category scroll is RTL-tested in widget tests. | — |

## B. API mode (`SAMPLE_DATA=false`, read-only)

| Item | Result |
|---|---|
| Single shop as before (no /shop/stores), browsing, cart reading, existing Shop order page with no map, Home, booking entry, Bookings, Profile, Places search on the map | **BLOCKED (host)**: no build could be run after the stalls. Covered only by the existing tests (`shop_stores_test.dart`: one shop or none → today's single shop; `live_tracking_test.dart`: no /track (404) → today's page). The Places API (New) search will hit the same debug-SHA-1 limit as the map in debug builds. |

## Bugs fixed (commits on `shop`)

| Commit | Bug | Test |
|---|---|---|
| `07995fc` | **Order placed** always said "CLEANY SHOP" above the title, even for a Lulu or Monoprix order (`42_order_placed_old_eyebrow.png`, `53_placed.png`). It now shows the order's store. | — (one-line display fix) |
| `73f7306` | **Order timeline**: "Order placed" showed the delivery window ("Today, 5:47–5:57 AM") instead of when the order was placed, whenever the history has no `placed` step (always in the sample; in the API when `times.placed` is missing). Now it uses `placedAt`. | `live_tracking_test.dart` (placed and confirmed both 4:00 PM) |

Not a bug: the first run seemed to place an order from "Read about fees". Tried again: that button opens the browser. The order came from taps queued while the slow emulator lagged.

## Owner change requests

| Commit | Change | Test / screenshot |
|---|---|---|
| `b322fc9` | **Store categories:** up to 6 stay a static 4-column grid; more than 6 become a horizontally scrolling grid of 2 rows, about 3.4 columns visible so the next column peeks, with a slim track under it (paper3 track, gold thumb sized to the visible part, follows the scroll, starts at the right in Arabic). | `store_category_grid_test.dart` (≤6 grid; >6 scroll + indicator + peek + thumb moves + tap; RTL). `21_store_cats_scroll.png`, `22_store_cats_scrolled.png` |
| `ee8e331` | **Live map only from `on_the_way`.** Before that (placed/accepted/packing/picked up) the order page is today's page with steps, no map, no "Heading to store". From `on_the_way` until delivered: the live page, courier → home, "Heading to you · Arrives in N min"; the store leg and store marker are removed. `/track` is polled every 10 s only while `on_the_way`; earlier it is read only with the order's own refresh (30 s Shop poll), pushes and coming back. Sample demo: ASAP orders pack at 8 s, go on the way at 18 s, deliver at 90 s. Docs: `backend-shop-stores.md` §9, `shop-multi-store-flow.md`, `backend.md` C171 (and `../backend.md`): map and poll start at `on_the_way`; partner location only while `on_the_way` (409 `DELIVERY_NOT_ACTIVE` otherwise); `polyline` and ETA courier → customer only. | `live_tracking_test.dart` (stage → UI: no map before on_the_way even with a position; packing → today's page; on_the_way → live page + poll; delivered → poll stops). Device: `86_track_before_on_the_way.png` (new build, Packed: today's page, no map). The on_the_way live page `90_on_the_way_live_page.png` is from the build before this change (same sheet, map blank for the SHA-1 reason); the new build's on_the_way state couldn't be captured before the host stalled. |

## Design notes

Fixed: the two bugs above; the >6 categories layout.

Subjective / for the owner:
1. The store page skeleton while loading is the product-grid skeleton; a banner + info card + category skeleton would match the page better.
2. On the category page, a product with a store offer ("15% OFF") shows only the full price; the discounted price appears only in the cart bar and cart. Showing the price after the offer (or "from QAR 35.70") on the card would avoid surprise.
3. In the tracking demo, the arrival on Order placed ("1:26–1:36") and the first tracking estimate differ when the page is opened later (demo timing only).
4. The fee sheet stays open after "Read about fees" (fine; could close itself).
5. With the scrolling categories grid, every label keeps two lines so the rows line up; one-line names leave a little extra gap.
6. The unused string `trkHeadingStore` is still in the ARB files (harmless; can go in a clean-up).

## Open items

- Maps key: add the debug SHA-1 `AC:CE:2E:F0:5B:6E:12:8E:0F:1F:29:DD:07:C2:CF:6A:85:CB:C6:4F` (or a separate debug key) to test the map and Places on emulators; check the map once on a release build.
- Re-run on a host with more free memory (or a physical device): 1e, 6b, 8–10, 12 (Arabic, 360 dp + 1.3, offline, pull-to-refresh) and all of B (API mode).
- Backend: order status `out` and a `shop_out` push when the courier sets the delivery on its way, so the map opens straight away.

## Housekeeping

- `flutter analyze`: 0 errors, 0 warnings (218 infos, Flutter 3.50 deprecations).
- `flutter test -j 2`: **744 tests, all pass**. A first run on the stalled host had 4 timing-dependent failures outside the Shop (sample auth lock, booking flow, catalog navigation, Shop-tab config). Run alone, then as a full run, they all pass.
- `SAMPLE_DATA=false` in all four env files; the env was never committed with `true`.
- Emulator shut down; no animation, density or font settings were changed.
- Disk: about 13 GB free at the start, so no builds were moved and no `flutter clean` was run.
