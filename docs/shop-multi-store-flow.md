# Shop: several shops — the customer flow

The Shop tab holds several shops (Cleany, Lulu, Al Meera…). This is the flow the app implements; the backend contract is `docs/backend-shop-stores.md` (C170).

## The rules

1. **One shop or none listed** (`GET /shop/stores` missing, empty or one shop): the Shop is the single Cleany shop exactly as before. No list, no shop header, no `store` sent.
2. **Two or more shops:** the Shop tab opens on the shop list.
3. **One shop per basket.** Adding from another shop asks first; nothing is cleared without the customer saying so.
4. **A closed shop can be browsed and its basket filled;** ordering waits until it opens ("Opens 8:00 AM").
5. **Minimum order:** below the shop's minimum, the basket says how much more is needed and checkout stays off.
6. Nothing is invented: what a shop doesn't send (logo, cover, rating, time, fee, minimum) isn't shown. A missing logo shows the shop's initial; a missing cover shows the Cleany placeholder.

## Map

```mermaid
flowchart TD
  Entry[Shop tab] --> Stores{GET /shop/stores}
  Stores -- "404 / 0 / 1 shop" --> One[One shop, as before]
  Stores -- "2+ shops" --> List[Shop list]
  Stores -- offline --> Offline[Offline state + Retry]
  List --> Search[Search: shops + products]
  List --> Store[Shop page]
  Search --> Store
  Search -->|product| StoreP[Shop page under the product] --> Product
  Store --> Product[Product]
  Store -->|search in shop| Search
  Product -->|add| Add{Basket from another shop?}
  Store -->|"+ on a card"| Add
  Add -- no --> Basket[Basket bar: logo, name, total]
  Add -- yes --> Sheet[Start a new basket?]
  Sheet -- Keep my basket --> Store
  Sheet -- Clear basket and add --> Basket
  Basket --> Cart[Cart: from {shop}]
  Cart -->|"below minimum / closed"| Blocked[Note; checkout off]
  Cart -->|signed out| Gate[Sign-in gate, then back to checkout]
  Cart --> Checkout[Checkout: from {shop}] --> Placed[Order placed] --> Track[Tracker + order page show the shop]
  Track -->|Order again| Add
```

## Steps

### 1. Entry
- **Shop tab.** Loads `GET /shop/stores` (skeleton meanwhile: the list's shape in sample mode, the shop's against the API, since one shop is today's answer).
  - Offline: "No connection" with Retry.
  - Any other failure of the list: the one shop, as before.
- Home's Shop entries open the Shop tab.

### 2. Shop list
Top to bottom:
1. Title "Shops", the line under it, the basket button.
2. Search bar "Search shops and products" → **Search** (step 7).
3. Filter chips: "All" + every tag the shops send. A chip filters the list; tapping it again clears it. No match: "No shops match — Try another filter."
4. **Featured** (only with no filter): open shops that send an offer (`promo`), as wide covers with the logo, name, ★ rating and time.
5. "All shops · N shops": a card per shop, open shops first:
   cover · logo over its lower edge · name · tagline · ★ rating (count) · "25–35 min" · "Delivery QAR 12" or "Free delivery" · "Min. order QAR 40" · "Free delivery over QAR 100" · offer ribbon.
   A closed shop is greyed with "Closed · Opens 8:00 AM" (or "Tomorrow 8:00 AM").
6. "Your orders": the latest two, each with its shop.
7. The **basket bar** floats above the tab bar (and above the live-order tracker) while the basket has items: the basket's shop logo and name, "3 items" or "Add QAR 18 more to order", the subtotal → Cart.

Pull to refresh reads the shops, the basket and the orders again. Empty list: "No shops yet".

### 3. Shop page
- Cover (collapsing under the bar), logo overlapping the card, name, tagline, info row (rating, time, fee, minimum), "Free delivery over …".
- Closed: a note "{shop} is closed now. You can browse and fill your basket; ordering opens at 8:00 AM."
- "Search in {shop}" → Search limited to this shop.
- Category tabs: they stay under the bar once scrolled to it; a tab scrolls to its category, and the tab follows the scroll.
- Best sellers, then each category's products (the existing product cards, with "−20%" and the old price struck through when the shop sends `wasPrice`).
- The basket bar at the bottom.
- Back returns to the list (or to Search, if opened from there).

### 4. Product
As today. Opened from a shop page or from Search; from Search the shop page is put under it, so Back lands in that shop.

### 5. Adding to the basket and the conflict
- Basket empty or from the same shop: added, toast "Added …".
- Basket from another shop: the server answers `CART_OTHER_STORE` (sample: the same). A sheet:
  - **Start a new basket?**
  - "Your basket has items from {shop}. Adding this item will clear it." + "A basket holds items from one shop at a time."
  - **Clear basket and add** (primary) → the cart is emptied and the item added (`replace: true`).
  - **Keep my basket** → nothing changes.
- Order again ("Buy again") of an order from another shop: the same sheet ("Ordering this again will clear it.", "Clear basket and reorder").

### 6. Cart and checkout
- Cart: "From {shop}" with its logo under the title; lines; the free-delivery progress bar ("QAR X more for free delivery"); the minimum-order note "Add QAR X more to order"; the closed note. Checkout is off while below the minimum, while the shop is closed, or while a line is short of stock.
- Signed-out guest: the basket works (by device); Checkout opens the sign-in gate and comes back to checkout after signing in. If the member's own basket was from another shop, the guest's basket (the newest) is kept.
- Checkout: "From {shop}" above the items; delivery, payment (cash only for now) and total as today; the delivery times and quote are the basket's shop's.

### 7. Search
- From the list: across all shops. From a shop: that shop only.
- Before 2 letters: recent searches (on this device, per member; "Clear" empties them). One letter: "Type at least 2 letters."
- Typing waits 300 ms, then: shimmer → **Shops** (logo, name, rating, time, fee) then **Products** (picture, name, size, price, its shop).
- No results: "No results for "…"" and the shops' tags as suggestions.
- Offline: the error with Retry.
- Against an API without `/shop/search`: today's search over the open shop's loaded catalogue.

### 8. Orders and tracking
- Every order row, the order page header and the live-order tracker above the tab bar show the shop's name (when the order carries one).
- Pushes and banners as today.

### 9. Links
- `/shop/store/{id}` opens that shop; an unknown shop says so with a button back to the shops.
- `/shop/product/{id}` opens the product; Back returns to the Shop.

### 10. One-shop fallback
With one shop (today's API): the Shop tab is today's page — title "Cleany Shop", search, categories, best sellers, products — with no list, no shop header, no basket bar and no `store` in any request. The conflict sheet still shows if the server ever answers `CART_OTHER_STORE`.
