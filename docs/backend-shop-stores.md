# Cleany Shop: stores and branches (C170)

**For:** the backend team · **From:** the mobile team · **Date:** 22 November 2026

The Shop tab becomes several stores in one place (Lulu, Carrefour, Al Meera, Monoprix, CleanPro Supplies, Family Food Centre, Cleany…), as in the Shop design document ("Cleaning Items Shop – App Screens & User Flow", 22 Nov). The customer never picks a branch: for the delivery address, the server returns the branch of each brand that delivers there. The basket holds items from **one branch at a time**.

The customer app is ready and works against today's API: while `GET /shop/stores` doesn't exist (or lists one store), the app keeps today's single Cleany shop and sends no `store` anywhere. As soon as it lists two or more, the new screens appear and every call below carries the branch.

Everything here is a proposal: if you prefer other names, tell us and we'll follow the spec.

## General rules

- Base: `https://app-api.cleany.qa/api/v1`. Same envelope as today: `{success, status, message, data}`; lists `{items, total, page, pageSize, pages}`.
- **Language:** names, branch names, tags, offer labels, fee texts and messages in the request's `Accept-Language` (`en` / `ar`).
- **`store` is the branch id** everywhere (`"lulu-gharrafa"`). Product ids stay unique across all branches.
- **Images** (`logo`, `banner`, category `photo`, product `photo`): `{small, medium, large}` URLs, as today's photos, or `null` (the app shows a neutral placeholder). Suggested: logo square 96 / 192 / 384 px; banner 3:1, 480 / 960 / 1440 px wide; category photo square 160 / 320 / 640 px. WebP.
- **Times:** ISO 8601 instants; the app shows them in Qatar time. **Money:** QAR numbers.
- Anything not sent isn't shown; please don't send placeholder values.

## 1. `GET /shop/stores` — the branches for the delivery address (new, public)

```http
GET /shop/stores?addressId=a_123
GET /shop/stores?lat=25.2867&lng=51.5011        (a guest's GPS pin)
GET /shop/stores                                 (no address: your default branches)
```

For that point: per brand, the branch whose delivery area covers it; if several do, the one that is open and fastest (usually the nearest). Brands with no branch covering the point are left out. Order: as to show (open first is fine; the app moves closed ones to the bottom anyway).

```json
{
  "success": true,
  "data": [
    {
      "id": "lulu-gharrafa",
      "brand": {"id": "lulu", "name": "Lulu Hypermarket"},
      "name": "Lulu Hypermarket",
      "branch": "Al Gharrafa",
      "distanceKm": 3.2,
      "logo": {"small": "…", "medium": "…", "large": "…"},
      "banner": {"small": "…", "medium": "…", "large": "…"},
      "featured": true,
      "tags": ["Groceries", "Cleaning"],
      "rating": 4.6,
      "ratingCount": 3870,
      "eta": {"min": 25, "max": 35},
      "deliveryFee": 0,
      "freeOver": null,
      "minOrder": 30,
      "offer": {"type": "pct", "value": 20, "label": "20% OFF"},
      "open": true,
      "opensAt": null,
      "closesAt": "2026-11-22T20:00:00Z"
    },
    {
      "id": "familyfood-oldairport",
      "brand": {"id": "familyfood", "name": "Family Food Centre"},
      "name": "Family Food Centre",
      "branch": "Old Airport",
      "distanceKm": 2.7,
      "open": false,
      "opensAt": "2026-11-23T04:00:00Z",
      "…": "…"
    }
  ]
}
```

| Field | Notes |
|---|---|
| `id`, `name`, `open` | Required. `id` is the branch. |
| `brand {id, name}` | The brand; the app uses it to find the same brand's new branch when the address changes. |
| `branch`, `distanceKm` | "Al Gharrafa branch · 3.2 km". |
| `logo`, `banner` | Images (above). |
| `featured` | Shown under "Big brands near you". |
| `eta {min, max}` | Minutes: "25–35 min". "Under 30 mins" filter = `eta.max ≤ 30`. |
| `deliveryFee` | Today's fee for this address; `0` = "Free delivery" (also the "Free delivery" filter). |
| `freeOver`, `minOrder` | QAR or null. |
| `offer {type, value, label}` | The store's badge: `type` `pct` (`value` = percent), `bogo`, or `text`; `label` as shown ("20% OFF", "Buy 1 Get 1"). Drives the "Offers" filter. |
| `opensAt` / `closesAt` | `opensAt` when closed (the app writes "Opens tomorrow at 7:00 AM"). |

Please answer **404 `ROUTE_NOT_FOUND`** until it exists (as today), not 500.

## 2. Every `/shop` call names the branch

| Endpoint | How |
|---|---|
| `GET /shop?store=lulu-gharrafa` (`&category=`, `&bestSeller=`, `&sort=`, `&page=`) | query. That branch's `open`, `categories` (each with `photo`), `products`, `settings {fee, freeOver, maxPerProduct, minOrder}`. Without `store`: Cleany's shop, as today. |
| `GET /shop/products/{id}` | none needed; add `store {id, name, branch, logo}`. |
| `GET /shop/delivery?store=…` | query (today's windows, if still used). |
| `POST /shop/quote`, `POST /shop/orders` | body `store` (the cart's branch). |

**Sort** (`GET /shop`): `sort=recommended` (default, the store's order) · `price_asc` · `price_desc` · `name` (A–Z) · `offers` (items with an offer first).

**Products** add:

```json
{
  "id": "lulu-ariel-powder",
  "name": "Ariel Washing Powder Original",
  "size": "5 kg",
  "price": 42.00,
  "wasPrice": null,
  "offer": {"type": "pct", "value": 15, "label": "15% OFF"},
  "bestSeller": false,
  "photo": {"small": "…", "medium": "…", "large": "…"},
  "stock": {"state": "in", "left": null}
}
```

`offer.type`: `pct` (`value` percent off each unit), `bogo` (every second unit free), `text` (a label only, nothing taken off). `price` is the regular price; the cart takes the offer off (below). `wasPrice` only if a product's own price was lowered.

## 3. The cart: one branch, with discount and fee details

`GET /shop/cart` and every cart reply:

```json
{
  "store": {"id": "lulu-gharrafa", "name": "Lulu Hypermarket", "branch": "Al Gharrafa", "logo": {"…": "…"}},
  "lines": [
    {"id": "lulu-ariel-powder", "name": "Ariel Washing Powder Original", "size": "5 kg", "price": 42.00, "qty": 1, "total": 42.00, "discount": 6.30, "offer": {"type": "pct", "value": 15, "label": "15% OFF"}},
    {"id": "lulu-comfort", "name": "Comfort Fabric Softener", "size": "2 L", "price": 18.25, "qty": 2, "total": 36.50, "discount": 0},
    {"id": "lulu-dettol", "name": "Dettol Antiseptic Liquid", "size": "1 L", "price": 28.50, "qty": 1, "total": 28.50, "discount": 0}
  ],
  "count": 4,
  "subtotal": 107.00,
  "discount": 6.30,
  "fee": 0,
  "feeBefore": 9.00,
  "total": 100.70,
  "freeOver": null,
  "toFree": 0,
  "minOrder": 30,
  "feeInfo": {
    "title": "We're changing how our fees work",
    "heading": "Delivery fee",
    "text": "This fee is based on your location and how far you are from the store.",
    "url": "https://cleany.qa/fees"
  }
}
```

| Field | Shown as |
|---|---|
| `subtotal` | "Cart total" (regular prices). |
| `discount` (and per line) | "Discount − QAR 6.30", only when > 0; a line shows its price after the offer with the regular one struck through. |
| `fee`, `feeBefore` | "Delivery fee". `fee: 0` with `feeBefore` → "~~QAR 9.00~~ Free". |
| `total` | "Total amount" = subtotal − discount + fee. |
| `minOrder` | Below it the app says "Add QAR X more to order" and checkout stays off. |
| `feeInfo` | The (?) next to Delivery fee opens a sheet with it; no `feeInfo`: no (?). No `url`: no "Read about fees". |

**One branch per cart.** `POST /shop/cart` with another branch's product:

```http
POST /shop/cart
{"productId": "carrefour-tide-powder", "qty": 1, "store": "carrefour-citycenter"}
```

```json
HTTP 409
{"success": false, "code": "CART_OTHER_STORE", "message": "Your basket has items from Lulu Hypermarket.",
 "details": {"store": {"id": "lulu-gharrafa", "name": "Lulu Hypermarket", "branch": "Al Gharrafa", "logo": null}}}
```

The app asks "Start a new basket?"; on yes it re-sends with `"replace": true`: empty the cart, add the item, answer the cart (200). `POST /shop/orders/{id}/buy-again` takes `{"replace": true}` the same way.

A guest's cart joining the customer's at sign-in from another branch: keep the guest's (newest); please say so in the spec.

## 4. Changing the delivery address

The app reads `GET /shop/stores?addressId=` for the new address. If the cart's branch isn't in the answer, it asks the customer ("Switch to the Lusail branch? Your cart will be cleared…") and, on yes, empties the cart (`POST /shop/cart` qty 0 per line, or `DELETE /shop/cart` if you add it) before switching.

So the server also stays consistent, please answer **409 `CART_BRANCH_CHANGED`** (`details {store, newStore}`) to `POST /shop/quote` / `POST /shop/orders` when the order's address is outside the cart branch's delivery area.

## 5. Checkout

`POST /shop/orders`:

```json
{
  "store": "lulu-gharrafa",
  "delivery": {"type": "asap"},
  "addressId": "a_123",
  "payMethod": "cash",
  "expectTotal": 100.70
}
```

- `delivery.type: "asap"`: delivered as soon as the branch can; the order's `delivery {from, to}` = now + `eta.min` / `eta.max` ("Arriving in 20–40 mins" on checkout comes from the store's `eta`).
- **Cash only for now**; card stays off until the gateway.
- Errors: `STORE_CLOSED` (or today's `SHOP_CLOSED`), `BELOW_MIN_ORDER` (`details {minOrder, subtotal}`), `PRICE_CHANGED` (`details {total}`), `CART_BRANCH_CHANGED`.

Orders (`GET /shop/orders`, `GET /shop/orders/{id}`, pushes) carry `store {id, name, branch, logo}`. One orders list across all stores.

## 6. `GET /shop/search` (new, public)

```http
GET /shop/search?q=Detergent&page=1&pageSize=30&addressId=a_123
GET /shop/search?q=Fairy&store=lulu-gharrafa
GET /shop/search?q=Softener&store=lulu-gharrafa&category=laundry
```

| Query | |
|---|---|
| `q` | Required, 2+ characters. Matches English **and** Arabic names, brands and tags whatever the language; ignores case, Arabic diacritics and alef / taa marbuta / yaa spellings. |
| `addressId` or `lat`/`lng` | The branches for that point (as `/shop/stores`). |
| `store`, `category` | Only that branch (and category): products only, no `shops`. |

```json
{
  "success": true,
  "data": {
    "shops": [{"id": "lulu-gharrafa", "name": "Lulu Hypermarket", "branch": "Al Gharrafa", "distanceKm": 3.2, "logo": {"…": "…"}, "eta": {"min": 25, "max": 35}, "deliveryFee": 0, "offer": {"type": "pct", "value": 20, "label": "20% OFF"}, "open": true}],
    "products": [
      {"id": "lulu-ariel-powder", "name": "Ariel Washing Powder Original", "size": "5 kg", "price": 42.00, "offer": {"type": "pct", "value": 15, "label": "15% OFF"}, "photo": null, "stock": {"state": "in"},
       "store": {"id": "lulu-gharrafa", "name": "Lulu Hypermarket", "branch": "Al Gharrafa", "logo": null}}
    ],
    "total": 12, "page": 1, "pages": 1
  }
}
```

How the app shows it (design screens 7–10):

- **A store's name typed** ("Lulu"): that store in `shops` (first), and its best items in `products` (bestsellers / offers), even if their names don't contain "Lulu". The app shows the store, "Items from Lulu Hypermarket", then the other open stores.
- **A product typed** ("Detergent"): `products` from every branch that sells it, each with `store`; the app groups them per store ("Found in 3 stores near you", per store its items).
- **`store` (and `category`)**: that branch's (category's) matching products only.
- Fewer than 2 characters: `400 VALIDATION_ERROR`. Until it exists: **404 `ROUTE_NOT_FOUND`** (the app then searches the open store's catalogue).

## 7. Error codes

| Code | HTTP | When |
|---|---|---|
| `CART_OTHER_STORE` | 409 | Cart / buy-again with another branch's product, without `replace: true`. `details.store` = the cart's branch. |
| `CART_BRANCH_CHANGED` | 409 | Quote or order for an address the cart's branch doesn't deliver to. `details {store, newStore}`. |
| `STORE_NOT_FOUND` | 404 | Unknown `store`. |
| `STORE_CLOSED` / `SHOP_CLOSED` | 400 | Ordering while closed (browsing and filling the cart stay allowed). |
| `BELOW_MIN_ORDER` | 400 | Order below `minOrder`; `details {minOrder, subtotal}`. |
| `ROUTE_NOT_FOUND` | 404 | `/shop/stores` or `/shop/search` not deployed yet. |

## 8. Partner API (notes)

- Each Shop order (and delivery) carries its `store {id, name, branch, logo}`; the order goes to that branch for picking and delivery.
- Please tell us which partner company fulfils which branch (one company per branch, or several), and whether a company sees only its own branches' orders. We'll adapt the partner app's Shop list.

## Checklist

- [ ] `GET /shop/stores?addressId= | lat,lng` (branch per brand, brand, branch, distanceKm, banner, featured, offer, eta, fee, minOrder, open/opensAt)
- [ ] `store` on `GET /shop` (+ category `photo`, `sort`), `/shop/quote`, `/shop/orders`
- [ ] Products: `offer {type, value, label}`, `bestSeller`, `wasPrice`
- [ ] Cart: `store`, line + total `discount`, `feeBefore`, `minOrder`, `feeInfo {title, heading, text, url}`, 409 `CART_OTHER_STORE` + `replace`
- [ ] Orders: `delivery {type: asap}`, `store`, `CART_BRANCH_CHANGED`, `BELOW_MIN_ORDER`
- [ ] `GET /shop/search` grouped as above
- [ ] Partner API: `store` on Shop orders; who fulfils which branch

## 9. Live tracking (C171)

**The customer map starts at `on_the_way`** (owner, 24 Nov): once the courier has set the delivery on its way, the customer app shows it live on a map: the courier moving to the delivery address, with the arrival time. The app reads this every 10 s **only while the stage is `on_the_way`**, the order page is open and the app is on screen (and at once on a push or on coming back); it stops when the order is delivered or cancelled. Before that (`placed`, `accepted`, `packing`, `picked_up`) the app shows the normal order page with its steps and reads `/track` only when it refreshes the order itself (no 10 s poll). The order's own status should be `out` from `on_the_way`, and a push (`shop_out`) when the courier sets it on its way lets the map open at once.

### Customer API: `GET /shop/orders/{id}/track`

```json
{
  "success": true,
  "data": {
    "stage": "on_the_way",
    "eta": {"min": "2026-11-23T14:14:00Z", "max": "2026-11-23T14:24:00Z"},
    "etaOriginal": {"min": "2026-11-23T14:18:00Z", "max": "2026-11-23T14:28:00Z"},
    "driver": {
      "name": "Ahmed Khan",
      "phone": "+97455550123",
      "photo": {"small": "…", "medium": "…", "large": "…"},
      "vehicle": "Motorcycle",
      "plate": "33103",
      "location": {"lat": 25.3021, "lng": 51.4987, "heading": 128, "at": "2026-11-23T14:02:11Z"}
    },
    "store": {"id": "lulu-gharrafa", "name": "Lulu Hypermarket", "branch": "Al Gharrafa", "logo": {"…": "…"},
              "location": {"lat": 25.3291, "lng": 51.4593}},
    "destination": {"lat": 25.2836, "lng": 51.5064, "label": "Home", "address": "Building 24, Street 850, Zone 38, Al Sadd"},
    "polyline": "_p~iF~ps|U_ulLnnqC_mqNvxq`@"
  }
}
```

| Field | Notes |
|---|---|
| `stage` | `placed` · `accepted` · `packing` · `picked_up` · `on_the_way` · `delivered` · `cancelled`. The app shows the map **only at `on_the_way`**, once `driver.location` is there; the bubble says "Heading to you · Arrives in 13 min". Earlier stages: no map (the steps only), so `driver.location` isn't needed before `on_the_way`. |
| `eta {min, max}` | Instants. **Computed by the backend** (Google Routes API with the backend's own key). Before `on_the_way`: the promise from the order. From `on_the_way`: from the courier's last position to the customer. The app never computes arrival times. |
| `etaOriginal {min, max}` | The first promise (at acceptance). When `eta` differs, the app shows "Updated arrival 5:14–5:24 PM" with "Originally 5:18–5:28 PM" under it. |
| `driver` | `name`, `phone` (the app's only contact: a Call button; no chat), `photo` (image or null), `vehicle` (per `Accept-Language`), `plate`, `location {lat, lng, heading (degrees from north), at}` (null until the courier's app has sent one). |
| `store` | `{id, name, branch, logo, location {lat, lng}}`. |
| `destination` | The delivery point `{lat, lng}` and, optionally, `label` and `address` (else the app uses the order's address). |
| `polyline` | Optional, only at `on_the_way`: Google's encoded polyline of the route ahead, **courier → customer only**. Without it the app draws a dashed straight line. |

- No tracking for the order (not accepted, a delivery with a cleaning visit, or not built yet): **404 `ROUTE_NOT_FOUND` / `SHOP_ORDER_NOT_FOUND`**. The app then shows the order page as today, without a map.
- After `delivered`, keep answering with `stage: delivered` and no `location` (the app shows "Delivered at…", the delivery photos, rating and Order again).
- Cache it a few seconds if you like; the app reads it at most every 10 s per open order page.

### Partner API: the courier's position

The courier's partner app sends its position **only while the delivery is `on_the_way`** (from the moment the courier sets it on its way until delivered):

```http
POST /staff/deliveries/{id}/location
{"lat": 25.3021, "lng": 51.4987, "heading": 128, "speed": 8.4, "accuracy": 12, "at": "2026-11-23T14:02:11Z"}
```

- Every 5–10 s while on the way; it stops at `delivered` (or cancelled).
- The backend keeps the last point per delivery (older `at` than the stored one: ignore) and recomputes `eta` with the Routes API when it needs to (e.g. every minute or when the courier has moved more than ~200 m).
- **409 `DELIVERY_NOT_ACTIVE`** when the delivery isn't `on_the_way`; 404 when it isn't this courier's.
- Answer `{success: true}` quickly (no body needed).

### Checklist (live tracking)

- [ ] `GET /shop/orders/{id}/track` with `stage`, `eta`, `etaOriginal`, `driver` (+ `location`), `store` (+ `location`), `destination`, optional `polyline`
- [ ] ETA from the Routes API on the backend, courier → customer, from `on_the_way`
- [ ] `polyline` courier → customer only; map and poll start at `on_the_way` (order status `out` + `shop_out` push then)
- [ ] Partner: `POST /staff/deliveries/{id}/location` only while `on_the_way`, 409 `DELIVERY_NOT_ACTIVE` otherwise

## 10. Store filters and the stores' See all (C176)

The Shop page's filter chips (today: Offers · Free delivery · Under 30 mins) come from the server, and applying them asks the server. "See all" on Big brands opens every big brand (or every store) in a grid with a search, read a page at a time.

`GET /shop/mart` and `GET /shop/stores` add:

```json
"filters": [
  {"key": "offers", "label": "Offers", "icon": "tag"},
  {"key": "free_delivery", "label": "Free delivery", "icon": "truck"},
  {"key": "fast", "label": "Under 30 mins", "icon": "lightning"}
]
```

- `label` in the request's `Accept-Language`; `icon` optional (an app icon name).
- Keys the app understands without the server's filtering: `offers` (has an offer: `offerPct` or a product offer), `free_delivery` (`freeDelivery`), `fast` (`eta.max` ≤ 30).

`GET /shop/stores` takes:

| Query | |
|---|---|
| `filter` | Repeatable (`filter=offers&filter=fast`) or a comma list (`filter=offers,fast`); every one must match. |
| `q` | The store's name or tags, 2+ characters (English and Arabic, as search). |
| `bigBrand` | `true`: the big brands only. |
| `page`, `pageSize` | Default 20. |
| `addressId` \| `lat`&`lng` \| `area` | As today. |

and answers a page:

```json
{
  "items": [ { "id": "lulu", "name": "Lulu Hypermarket", "…": "as today" } ],
  "total": 41, "page": 1, "pageSize": 20, "pages": 3,
  "openCount": 30,
  "filters": [ { "key": "offers", "label": "Offers", "icon": "tag" } ]
}
```

`openCount`: the open stores in the filtered set (the count above the list). The app shows the server's list as it comes. While the server answers a plain array (today), the app filters and searches that list itself and shows it as one page.

