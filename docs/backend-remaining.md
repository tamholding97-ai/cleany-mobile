# Cleany apps — what's still needed from the backend

**For:** the backend team · **From:** the mobile team · **Date:** 15 November 2026

Thank you — steps 1, 2 and 3 and the customer groups 1–7 are on the live servers (110 and 122 endpoints). This is all that's left, in order.

**Payments:** for now every service and every Cleany Shop order is paid **in cash**. The card gateway is pending on Cleany's side, so card payments are not needed from you yet.

---

## 1. Load the demo data on the live servers (blocking)

The new code is live, but none of the test accounts signs in, so nothing signed in can be tested:

| Account | Answer |
|---|---|
| `+974 5512 3456`, `demo@cleany.qa` / `cleany123` | `INVALID_CREDENTIALS` |
| `ops@sidra.qa`, `desk@sidra.qa`, `ops@cleany.qa` / `cleany123` | `INVALID_CREDENTIALS` |
| `E1001`, `E1004` / `cleany123` | `WRONG_EMPLOYEE_LOGIN` |

Please run `database/seeds/demo/006_app_testing_demo.sql` (and the accounts it needs) on `app-api.cleany.qa` / `partner-api.cleany.qa`.

---

## 2. Our questions of 15 November (not in your reply yet)

| # | Endpoint | Needed | P |
|---|---|---|---|
| C103 | `POST /bookings` `problemLocation` | The repair form lets the customer pick **several** places; the field still takes one value. Please accept an array. | P2 |
| C104 | `POST /bookings` with `addressId` | Please confirm `address.notes` (this visit's gate code, parking) is accepted **together with** `addressId`. | P2 |
| C106 | `quotes.final` | `parts`: a list or a number? Please also send the quotation's `vat`. | P3 |
| C107 | `cancellation` | The company's note when it declines a cancellation request, to show the customer. | P3 |

---

## 3. Cleany's team (dashboard and setup, no code)

| # | Needed |
|---|---|
| C27 | **Terms of use and Privacy policy** in English and Arabic — **needed before release** |
| B1 | Firebase apps for `com.sayndtech.cleany` and `com.sayndtech.cleany.partner`, the iOS APNs key, and the service account on the server (push) |
| C22 | The FAQs, and Contact Support's phone, WhatsApp and hours |
| C37 | Photos: services, Shop products and categories |
| C19, C39 | Each service's summary and what's included; the categories' "Good to know" tips |
| C18 | The companies' badges and languages |
| C43 | The area outlines |
| C53 | App minimum and latest versions, and the store links |
