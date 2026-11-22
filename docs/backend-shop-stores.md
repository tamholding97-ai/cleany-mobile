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
