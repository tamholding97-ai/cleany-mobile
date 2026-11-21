# Cleany Shop: several shops (C170)

**For:** the backend team · **From:** the mobile team · **Date:** 22 November 2026

The Shop tab is becoming several shops in one place: Cleany's own shop, then partner shops such as Lulu and Al Meera. The customer picks a shop, fills a basket from that shop, and orders. A basket holds items from **one shop at a time**.

The customer app is ready for this and already works against the API as it is today: while `GET /shop/stores` doesn't exist (or lists one shop), the app shows the one Cleany shop exactly as now and sends no `store` anywhere. As soon as `GET /shop/stores` lists two or more shops, the shop list appears and every call below carries the shop.

Everything here is a proposal: if you prefer other names, tell us and we'll follow the spec.

## General rules

- Base: `https://app-api.cleany.qa/api/v1`. Same envelope as today: `{success, status, message, data}`; lists `{items, total, page, pageSize, pages}`.
- **Language:** names, taglines, tags, offers and messages in the request's `Accept-Language` (`en` or `ar`), as `/shop` does today.
- **Shop id:** a stable string (`"cleany"`, `"lulu"`, `"almeera"`, or an id). Product ids stay unique across all shops.
- **Images** (`logo`, `cover`, product `photo`): the same shape as today's category and product photos, `{small, medium, large}` URLs, or `null`. Suggested sizes: logo square 96 / 192 / 384 px; cover 3:1, 480 / 960 / 1440 px wide (WebP). `null` is fine: the app shows a neutral placeholder.
- **Times:** ISO 8601 instants (`"2026-11-23T05:00:00Z"`); the app shows them in Qatar time.
- **Money:** QAR numbers, as today.
- Anything not sent is simply not shown; please don't send placeholder values.

## 1. `GET /shop/stores` (new, public)

The shops, in the order to show them.

```json
{
  "success": true,
  "data": [
    {
      "id": "lulu",
      "name": "Lulu Hypermarket",
      "tagline": "Household essentials at everyday prices",
      "logo": {"small": "https://…/lulu-96.webp", "medium": "https://…/lulu-192.webp", "large": "https://…/lulu-384.webp"},
      "cover": {"small": "https://…/c-480.webp", "medium": "https://…/c-960.webp", "large": "https://…/c-1440.webp"},
      "tags": ["Groceries", "Cleaning", "Offers"],
      "rating": 4.6,
      "ratingCount": 3870,
      "eta": {"min": 35, "max": 50},
      "deliveryFee": 12,
      "freeOver": 100,
      "minOrder": 40,
      "open": true,
      "opensAt": null,
      "closesAt": "2026-11-22T20:00:00Z",
      "promo": "Up to 25% off"
    },
    {
      "id": "almeera",
      "name": "Al Meera",
      "open": false,
      "opensAt": "2026-11-23T05:00:00Z",
      "…": "…"
    }
  ]
}
```

| Field | Type | Notes |
|---|---|---|
| `id`, `name`, `open` | required | |
| `tagline`, `promo` | string or null | One line each. `promo` shows as a ribbon on the shop. |
| `logo`, `cover` | image or null | See images above. |
| `tags` | string[] | Short words; the list's filter chips are built from them. |
| `rating`, `ratingCount` | number or null | |
| `eta {min, max}` | minutes | Delivery time shown as "25–35 min". |
| `deliveryFee`, `freeOver`, `minOrder` | QAR or null | `0` fee = free delivery. `minOrder`: the basket's subtotal must reach it to order. |
| `opensAt` / `closesAt` | instant or null | `opensAt` when `open: false` (the next opening); `closesAt` when open. |

- One shop or none in the list: the app keeps today's single-shop Shop.
- Please answer **404 `ROUTE_NOT_FOUND`** until it exists (as today), not 500.

## 2. Every `/shop` endpoint takes the shop

| Endpoint | How the shop is sent |
|---|---|
| `GET /shop?store=lulu` (also `&category=`, `&bestSeller=`, `&page=`) | query. Answers that shop's `open`, `categories`, `products`, `settings {fee, freeOver, maxPerProduct}` (plus `minOrder`). Without `store`: Cleany's shop, as today. |
| `GET /shop/products/{id}` | none needed (ids are unique); please add `store {id, name, logo}` to the product. |
| `GET /shop/delivery?store=lulu` | query: that shop's delivery days and windows. |
| `POST /shop/quote` | body `store`, next to `delivery`. |
| `POST /shop/orders` | body `store` (must be the cart's shop). |

Products may also carry `wasPrice` (the price before a discount) when on offer; the app shows it struck through with "−20%".

## 3. The cart: one shop at a time

`GET /shop/cart` and every cart reply add the shop and its minimum:

```json
{
  "lines": [{"id": "lulu-dish", "name": "Dishwashing Liquid", "price": 11, "qty": 2, "total": 22, "…": "…"}],
  "count": 2,
  "subtotal": 22,
  "fee": 12,
  "total": 34,
  "freeOver": 100,
  "toFree": 78,
  "minOrder": 40,
  "store": {"id": "lulu", "name": "Lulu Hypermarket", "logo": {"small": "…", "medium": "…", "large": "…"}}
}
```

`store` is `null` when the cart is empty.

`POST /shop/cart` with a product from **another** shop than the cart's:

```http
POST /shop/cart
{"productId": "almeera-toilet", "qty": 1, "store": "almeera"}
```

```json
HTTP 409
{
  "success": false,
  "code": "CART_OTHER_STORE",
  "message": "Your basket has items from Lulu Hypermarket.",
  "details": {"store": {"id": "lulu", "name": "Lulu Hypermarket", "logo": null}}
}
```

The app then asks the customer: "Start a new basket? Your basket has items from Lulu Hypermarket. Adding this item will clear it." If they agree, the app sends the same request with `replace: true`; the server empties the cart and adds the item, answering the new cart (200):

```http
POST /shop/cart
{"productId": "almeera-toilet", "qty": 1, "store": "almeera", "replace": true}
```

`POST /shop/orders/{id}/buy-again` works the same way: 409 `CART_OTHER_STORE` when the cart holds another shop's items, and `{"replace": true}` in the body to clear it first.

A guest's cart (by `X-Device-Id`) follows the same rule; when it joins the customer's cart at sign-in and the two are from different shops, please keep the **guest's** (the newest) and say so in the spec.

## 4. Orders carry the shop

`GET /shop/orders`, `GET /shop/orders/{id}`, `POST /shop/orders` replies and pushes add:

```json
"store": {"id": "lulu", "name": "Lulu Hypermarket", "logo": {"small": "…", "medium": "…", "large": "…"}}
```

The orders list stays one list across all shops (no `store` filter needed).

## 5. `GET /shop/search` (new, public)

One search across the shops, or within one.

```http
GET /shop/search?q=dish&store=lulu&page=1&pageSize=30
```

| Query | Notes |
|---|---|
| `q` | required, at least 2 characters; matches English **and** Arabic names (and tags) whatever the language, ignoring case, Arabic diacritics and the alef/taa marbuta/yaa spellings. |
| `store` | optional: only that shop's products (and no shops). |
| `page`, `pageSize` | as other lists; up to 30 a page is enough. |

```json
{
  "success": true,
  "data": {
    "shops": [{"id": "lulu", "name": "Lulu Hypermarket", "logo": {"…": "…"}, "rating": 4.6, "eta": {"min": 35, "max": 50}, "deliveryFee": 12, "open": true}],
    "products": [
      {"id": "lulu-dish", "name": "Dishwashing Liquid, Lemon", "size": "1.5 L", "price": 11, "wasPrice": null, "photo": null, "stock": {"state": "in"}, "category": "kitchen", "store": {"id": "lulu", "name": "Lulu Hypermarket", "logo": null}}
    ],
    "total": 4,
    "page": 1,
    "pages": 1
  }
}
```

- `shops` uses the same fields as `/shop/stores` (a short version is fine).
- Products as in `GET /shop`, each with its `store`.
- Fewer than 2 characters: `400 VALIDATION_ERROR`.
- Until it exists: **404 `ROUTE_NOT_FOUND`**; the app then searches the open shop's catalogue as it does today.

## 6. Error codes

| Code | HTTP | When |
|---|---|---|
| `CART_OTHER_STORE` | 409 | `POST /shop/cart` or buy-again with another shop's product, without `replace: true`. `details.store` = the cart's shop. |
| `STORE_NOT_FOUND` | 404 | Unknown `store`. |
| `STORE_CLOSED` (or today's `SHOP_CLOSED`) | 400 | `POST /shop/orders` while the shop is closed. Browsing and filling the basket stay allowed. |
| `BELOW_MIN_ORDER` | 400 | `POST /shop/orders` below the shop's `minOrder`; `details {minOrder, subtotal}`. |
| `ROUTE_NOT_FOUND` | 404 | `/shop/stores` or `/shop/search` not deployed yet. |

## 7. Partner API (notes, no app work yet)

- Every Shop order and delivery in the partner API should carry its `store {id, name, logo}`, so the partner team sees which shop the items come from.
- Please tell us which partner company fulfils which shop (one company per shop, or several), and whether a partner company only sees the orders of its own shops. We'll adapt the partner app's Shop orders list to the answer.

## Checklist

- [ ] `GET /shop/stores`
- [ ] `store` on `GET /shop`, `/shop/delivery`, `/shop/quote`, `/shop/orders`
- [ ] Cart: `store`, `minOrder`, 409 `CART_OTHER_STORE`, `replace: true` (cart and buy-again)
- [ ] Orders: `store`
- [ ] `GET /shop/search`
- [ ] Partner API: `store` on Shop orders; who fulfils which shop
