# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 15 November 2026

Thank you for the guide and the answers of 14 November. Both apps are now built against your 14 November spec. This is what's still open, in the order that matters for us. Item numbers match your "Your requests, item by item".

---

## 1. Deploy (blocking everything)

Step 1 and step 2 are not on the live servers yet, so we can't test anything signed in:

- `app-api.cleany.qa` still has 94 endpoints: no `POST /profile/email/resend`, no `POST /bookings/{id}/files`.
- `partner-api.cleany.qa` still has `POST /orders/{id}/initial-quote`.
- Every test account is refused: `+974 5512 3456` / `demo@cleany.qa` (`INVALID_CREDENTIALS`), `ops@sidra.qa` (`INVALID_CREDENTIALS`), `E1001` (`WRONG_EMPLOYEE_LOGIN`).
- `GET /availability` still answers every time as `full` or `past` (never `no_team`).

**Please deploy step 1 and step 2 to both servers and seed the test accounts.**

---

## 2. Partner app — your step 2 (the rest)

| # | Needed |
|---|---|
| — | **My jobs** as a list with Active / Past for the employee (today we build it from `GET /staff/schedule`) |
| P11 | The customer's time of day on orders: `timeWindow { key, from, to }` |
| P12 | Free times to offer when the admin accepts an order (e.g. `GET /orders/{id}/slots?day=` → `[{ start, free }]`) |
| P13 | Free times for a site visit (e.g. `GET /orders/{id}/visit-slots`) |
| P3 | Home totals: `counts.total`, `counts.completed`, `counts.waiting` |
| P5 | Notification kinds and their `data` keys, for admins and employees, and an employee notifications endpoint (`/staff/notices`) |
| P16 | Jobs today per team member (`jobsToday` on `GET /team`) |
| P17 | When Start opens: `startOpensAt` on the job |

---

## 3. Cleany Shop deliveries — your step 3

| # | Needed |
|---|---|
| P18 | Shop orders in the Companies API. Admin: list (new / current / past with counts), detail, accept, reject (reason), assign a driver. Driver (employee ID): the delivery in their jobs, picked up, on the way, delivered with up to 4 photos and the payment collected (`cash` with amount, or `card`). |
| C95, C96, C31, C102 | Customer side: the Shop order receipt, the order history (`history[]`), the delivery window on the order, and the "with my next visit" option |
| C98 | The driver on `GET /shop/orders/{id}/track` |

---

## 4. New questions from building step 1 (15 November)

| # | Endpoint | Needed | P |
|---|---|---|---|
| C103 | `POST /bookings` `problemLocation` | The repair form lets the customer pick several places; the field takes one value. Please accept an array. | P2 |
| C104 | `POST /bookings` with `addressId` | The customer's notes for this visit (gate code, parking) have no field when a saved address is used. Please allow `address.notes` next to `addressId`. | P2 |
| C105 | `GET /bookings/{id}` | Please type `booking.answers`, `booking.money` and `lines[]` in full in the spec (the app reads camelCase). | P2 |
| C106 | `quotes.final` | `parts`: a list or a number? Please also send the quotation's `vat`. | P3 |
| C107 | `cancellation` | The company's note when it declines a cancellation request, to show the customer. | P3 |

---

## 5. Customer app — your "later" list

| Area | # | Needed |
|---|---|---|
| Payments | C6, C92, C35, C93, C94 | Card gateway: online payment, `payment: "pay_link"`, `POST /bookings/{id}/pay`; payments' and receipts' fields |
| App start | C52, C54, C13 | Maintenance flag on `/app/version`; `nextAvailable.max`, the default category and the allowed values on `/app/config` |
| Profile | C56, C24, C51, C23 | Signed-in sessions (list, sign out one, sign out the others, `deviceName`); profile photo |
| Areas | C43 | Area outlines and a pin → area lookup |
| Notifications | C59, C20, C60, C48, C21, C61 | Groups and unread counts per group, `kind` values and `data` keys, `pages`; channel switches (push / SMS / email), `locked` |
| Offers & news | C62, C14 | `photo`, a `book` link kind, a button `label`, `pinned` |
| Support | C22, C63, C64, C11, C34, C65 | Phone, WhatsApp, hours; support requests' fields, types and limits |
| Catalogue | C66, C68, C41, C19, C40, C69, C70, C39, C71, C67, C37 | Featured services, family labels, service descriptions and included / not included, estimate inputs, booking rules, first-booking eligibility, `photo` on types |
| Companies | C38, C73, C9, C18, C42, C74, C72 | Cleany's own company page; fewer calls at start (`include=` on `/catalog`, rating and counts on `/companies`); companies' extra fields; `record=false` |
| Search | C75 | Search keywords per category |
| Availability | C76, C77 | Availability and estimate by the customer's area; taking the form's answers; a per-window `promo` |
| Booking form | C79 | The booking form from the API (`GET /booking/form`), including the file limits |
| My bookings | C89, C90, C17 | The policy's extra fields; a `reasonKey` when declining a quotation; per-service quotation prices and `basis` |
| Reviews | C9, C91 | The tags' labels list, `items[].id`, `review.id` |

---

## 6. Content (Cleany's team, in the dashboard)

| # | Needed |
|---|---|
| C27 | **Terms of use and Privacy policy** in English and Arabic — **needed before release** (today both are the placeholder text) |
| C22 | The FAQs |
| C37, C62 | Photos for services, Shop products and offers |
| C53 | App minimum and latest versions, and the store links |
| B1 | Firebase apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner`, the iOS APNs key, and the service account on the server |

---

**Order of priority for us:** 1 (deploy) → 2 (Partner step 2) → 3 (Shop step 3) → 4 (new questions) → card payments → the rest of 5. Section 6 is needed before release.
