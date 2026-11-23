# Shop: several stores — the customer flow

This is the flow the app implements, following the owner's design document "Cleaning Items Shop – App Screens & User Flow" (22 Nov 2026) for structure and content, in Cleany's own design (colours, type, cards, sheets, icons, motion, the Cleany image placeholder). The backend contract is `docs/backend-shop-stores.md` (C170).

## Rules

1. **One store or none listed** (`GET /shop/stores` missing, empty or one store): the Shop is today's single Cleany shop. No store screens, no `store` sent.
2. **Two or more:** the screens below.
3. **The customer never picks a branch.** For the delivery address the server sends, per brand, the branch that delivers there (open, fastest). Prices, stock, offers, time and fee are that branch's.
4. **One branch per basket.** Adding from another asks first; nothing is cleared without a yes.
5. **Closed stores** stay listed (last, greyed, "Closed", "Opens tomorrow at 7:00 AM"); they can be browsed and filled, not ordered from.
6. **Minimum order:** below it the cart bar and the cart say "Add QAR X more to order" and checkout stays off.
7. **Cash only** for now (card hidden until the gateway).
8. Nothing invented: what the server doesn't send isn't shown. No logo → the store's initials on gold; no banner or photo → the Cleany placeholder; no `feeInfo` → no (?).

## Map

```mermaid
flowchart LR
  Tab[Shop tab] --> S{GET /shop/stores?addressId}
  S -- "404 / 0 / 1" --> One[Today's single shop]
  S -- offline --> Off[No connection + Retry]
  S -- "2+" --> P1[1 Shop page]
  P1 -->|Deliver to| Addr[Address sheet] -->|branch still covers| P1
  Addr -->|basket branch doesn't cover| Branch[Switch branch? clear cart] --> P1
  P1 -->|search| Q7[7/8 Search all stores]
  P1 --> P2[2 Store page]
  Q7 --> P2
  P2 -->|search icon| Q9[9 Search in store]
  P2 --> P3[3 Category page]
  P3 -->|search icon| Q10[10 Search in category]
  P2 & P3 & Q7 & Q9 & Q10 -->|"+"| Add{Basket from another store?}
  Add -- no --> Bar[Cart bar: N items · View cart · total]
  Add -- yes --> NB[Start a new basket?] -->|Clear basket and add| Bar
  Bar --> P4[4 Cart] -->|?| P5[5 Delivery fee sheet]
  P4 --> P6[6 Checkout] -->|?| P5
  P6 --> Placed[Order placed] --> Track[Tracker and order page show the store] -->|on_the_way| Live[Live map: courier → home]
```

## Screens

### 1. Shop page
Top to bottom:
1. **Deliver to** "Home · Al Sadd ⌄" and the cart button. Tapping opens the saved addresses (and "Add a new address"); a new address reloads the stores for it (see Branch change).
2. **Search** "Search detergents, brands, stores…" → screen 7/8.
3. **Big brands near you** (`featured`, open): wide cards — banner, logo over its edge, name, "branch · time · fee", offer badge. "See all" scrolls to All stores.
4. **Filters**: Offers · Free delivery · Under 30 mins. Several can be on; a store must match all.
5. **All stores** with "N open now" (open stores matching the filters): a row per store — picture/logo, name, "branch · distance", time and fee on one line, the offer badge. Closed stores last, greyed, a dark "Closed" badge instead of the offer, and "Opens tomorrow at 7:00 AM" instead of time and fee. No match: "No shops match — Try another filter".
6. Your orders (latest two, with their store), the cart bar, the live-order tracker.

Pull to refresh reloads stores, basket and orders. Skeleton while loading; offline → "No connection" + Retry.

### 2. Store page
- Banner (collapsing under the bar) with back (start) and search (end, this store only).
- Info card over the banner: logo, name, "Al Gharrafa branch · serving your area" (closed: "Closed · Opens tomorrow at 7:00 AM"), tiles **Delivery time · Delivery fee · Min. order**.
- **Shop by categories**: 4 to a row, the category's photo (or the drawn still life) and its name → screen 3.
- **Best sellers near you**: a row of product cards (offer tag, +) and See all.
- No favourites. Cart bar at the bottom.

### 3. Category page
- Bar: back, the category name, "Lulu Hypermarket · Al Gharrafa", search (this category only).
- **Sort by** ⇅ → sheet: Recommended, Price: low to high, Price: high to low, Name: A–Z, Offers first.
- Products two to a row: picture, offer tag ("15% OFF", "Buy 1 Get 1") or "Best seller", price, name, size; + turns into − qty +.
- Cart bar "N items · View cart · QAR total".

### 4. Cart
- Bar: "Cart" and "Store · Branch".
- Items: picture, name, size, price after the offer with the regular one struck through, − qty + (the − on 1 is a bin: 0 removes).
- Notes when needed: "Add QAR X more to order", the store's closed note.
- **Payment summary**: Cart total; Discount (green, only with an offer); Delivery fee with (?) — "Free" with the usual fee struck through when free; Total amount.
- "Checkout · QAR total" (off below the minimum, while closed or short of stock). A guest goes through the sign-in gate and comes back.

### 5. Delivery fee sheet
From the (?): the server's title, a drawn delivery bike, the heading and text, "Read about fees" (only with a page URL) and "Got it".

### 6. Checkout
1. Address card: a drawn map with the pin, "Deliver to · Home", the address, the flat/building line, **Change** (the address sheet; a branch change asks first).
2. Delivery: "Arriving in 20–40 mins" (the store's time).
3. Pay with: **Cash** "Pay the rider on delivery" (card hidden until the gateway).
4. Payment summary as in the cart.
5. Fixed "Place order · QAR total" (loader while placing; a failure is a toast and a line on the page). Then Order placed.

### 7–10. Search
Every results screen: the query in the box with ×, and a line under it: "Searching all stores" / "Searching only in Lulu Hypermarket" / "Searching only in Laundry". Before two letters: recent searches (this device, per member; Clear). Waits 300 ms after typing; skeleton; offline error + Retry; no result: "No results for "…"" with the stores' tags as suggestions.
- **7 — a store's name, from the Shop page:** "Store" with its row, "Items from <store>" (See all → the store), "Other marts near you".
- **8 — a product, from the Shop page:** "Found in N stores near you"; per store: logo, name, time, fee, **View store**, and a row of its matching items.
- **9 — from a store:** that store's matching products, two to a row.
- **10 — from a category:** that category's matching products, two to a row.
A product opened from 7/8 opens inside its store (the store page under it). Against an API without `/shop/search`: the open store's catalogue is searched as today.

## Basket conflict
Adding (or "Order again") from another branch: sheet **Start a new basket?** — "Your basket has items from {store}. Adding this item will clear it." · "A basket holds items from one shop at a time." · **Clear basket and add** / **Keep my basket**. API: 409 `CART_OTHER_STORE`, then `replace: true`.

## Branch change
Changing the address (Shop page or checkout): the app reads the stores for the new address. If the basket's branch isn't among them, a sheet in the same style asks **Switch to the {branch} branch?** — "{store} {old branch} doesn't deliver to this address. Your cart will be cleared and you'll shop from the {branch} branch." · **Clear cart and switch** / **Keep current address**. Keep: nothing changes. No branch of that brand: "Change the delivery address?" with the same choice.

## Orders and tracking
Order rows, the order page and the live-order tracker show the store.

## Links
`/shop/store/{id}` opens a store (one that doesn't deliver to the address says so, with a way back). `/shop/product/{id}` opens the product.

## Live tracking (C171)
**The map starts only once the courier has set the delivery on its way** (`stage: on_the_way`, owner 24 Nov). Before that (placed, accepted, packing, picked up) the order page is today's page with its steps, refreshed like any order (the Shop's 30 s order refresh, pushes, coming back); `/track` is read then only when the order itself is refreshed, never polled. From `on_the_way` until delivered, with the courier's position (`GET /shop/orders/{id}/track`, read every 10 s while the page is open and the app is on screen; at once on a push or on coming back; stopped when delivered):
- **Map** over the top half: home and the courier (a drawn scooter turned to its heading, gliding between reads) with a bubble "Heading to you · Arrives in 13 min", the route courier → customer (the server's polyline, else a dashed line to the home). No store leg, no "Heading to store". Back (top start), Recenter (bottom end). The camera keeps the courier and the home in view and follows until the customer moves the map.
- **Sheet** (drag up): "#CS-2026-0160 · Heading to you"; "Estimated arrival 5:18–5:28 PM", or "Updated arrival 5:14–5:24 PM" with "Originally 5:18–5:28 PM" struck under it; four steps Accepted → Packing → On the way → Delivered (the current part fills as it goes); the courier (photo or initials, name, "Motorcycle · 33103", **Call** only, no chat); "Deliver to Home" and the address (no edit); the store (→ its page); Total with the payment, the first three items "2 × …", "N more items", **Order summary** (today's order page); Cancel (when allowed) and Help.
- Before `on_the_way`, without a courier position (or no `/track`): today's order page. After delivery: today's page ("Delivered …", delivery photos, rating, Order again).
