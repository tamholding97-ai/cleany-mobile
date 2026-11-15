# Hard-coded values and sample data on the API path: audit

**Customer app, branch `new-design`. Audited 14–15 Nov 2026 on `6b69800` and earlier; fixed in `dec1aed`, `c08d38d`, `e6703de` and the commit that adds this file.**

**Owner's rule:** no mock data and no hard-coded business values; with `SAMPLE_DATA=false` (every shipped build), all data comes from the API.

- **Sources:** `docs/api/app-api.openapi.json`, `docs/backend-reply/backend-guide.md` (sections 4.7–4.12), and the live public replies of 14 Nov, saved as `test/fixtures/api/live_2026-11-14.json`.
- **File:line** is where the value was when audited; the fixes moved most lines.

## How this is kept true

- `test/architecture/no_sample_on_api_path_test.dart` fails when an API repository, a data source, a screen or a widget imports a sample module (`data/sample/`, `core/sample/`, `sample_*.dart`). Only the providers that choose Sample or Api by mode may import them.
- The sample data that sat under other names has moved to `data/sample/`:
  - `shop_catalog.dart` → `shop/data/sample/sample_shop_catalog.dart`
  - `support_catalog.dart`, `faq_data.dart` → `support/data/sample/`
  - `feed_data.dart` → `updates/data/sample/`
  - the prototype's ID maps → `catalog/data/sample/sample_kit_maps.dart`

## Status key

| Status | Meaning |
|---|---|
| **Fixed** | Now read from the API. |
| **Hidden** | The API has no field for it, so nothing is shown (no invented text or photo); a C-item is open in `docs/backend.md`. |
| **Spec** | A limit from the OpenAPI spec, used only when the server's form doesn't send it. Since 16 Nov `GET /booking/form` serves `limits.fields`, `limits.saved_address`, `limits.cancel_note` and `limits.review_comment`; `BookingLimits` and `AddressLimits` read them and keep the spec's values as the fallback. |
| **Kept** | Styling, UI chrome, or a format rule (not business data). |
| **Sample** | Reachable only with `SAMPLE_DATA=true` or in tests. |

## 1. Catalogue and Home

| File:line | What | API source | Status |
|---|---|---|---|
| catalog/data/repositories/api_catalog_repository.dart:14, 358, 418, 517, 530–551, 564 | `sampleServices`, `sampleCompanies.first` (Cleany's colour, tagline, quotes), `sampleWindows` names, `sampleMaintenance`, `sampleExtraServices`, `sampleBadges`, `sampleCategoryGroups` (names, subtitles, images, tints, icons), `sampleFamilies`, `sampleConfirmNote` | `GET /catalog?include=types,providers` (`featured`, `families`, types, providers, `booking.windows[].name`, `booking.policy.confirmationNote`), `/companies`, `/companies/{id}` (Cleany's too) | **Fixed**. Cleany's services are its hourly form types (featured first); the quoted section is the API's quoted categories; groups are the API's families; badges come from the companies. The family subtitle is **Hidden** (C108). |
| catalog/domain/entities/catalog.dart:297–439 | `svcKit`, `quoteKit`, `kitSvc`, `catLook` (photos, positions, icons, tints), `typeIcons`, `_svcTypes`, `_quoteTypes` | Category and type keys, `photo`, `icon`, `tint` | **Fixed**. Moved to `sample_kit_maps.dart`; they reach the `Catalog` only through the sample repository. With the API, services and quotes are the form's own keys. |
| catalog/presentation/booking_start.dart:43, 60 | Defaults `('residential_cleaning', 'res_regular')`, `('other_services', null)` | The catalogue's own keys | **Fixed**. Unknown means nothing opens. |
| home/domain/services/next_free_times_policy.dart:52 | Target `residential_cleaning` / `res_regular` | `/app/config` `defaults {category, type}` | **Fixed**. No default means no pop-up. |
| catalog/data/models/dashboard_config_model.dart:12–58 | Pop-up `everyDays 1`, `aheadDays 3`, allowed lists, Shop on when config fails | `/app/config` `nextAvailable`, `options`, `max`, `shop` | **Fixed**. A failed or incomplete config means no pop-up and no Shop. |
| catalog/domain/repositories/catalog_repository.dart:28–29 | `aheadDays = 3`, `max = 4` | `nextAvailable.aheadDays`, `max` | **Fixed** (required arguments now). |
| catalog/domain/entities/catalog.dart:22 | `policy = CatalogPolicy.sample` (24 h, 50 %, 15 %, 10 %) | `booking.policy`, `discounts` | **Fixed**. The default is an empty policy; the sample passes its own. |
| api_catalog_repository.dart:562 | `daysAhead ?? 30` | `booking.daysAhead` | **Fixed** (`?? 0`: no day bookable rather than a guess). |
| home/presentation/pages/home_page.dart:354 | First-booking card opens `residential_cleaning` | `discounts.firstBooking.categories` | **Fixed**. |
| home/presentation/pages/home_page.dart:389 | Home slides: every service | `featured` | **Fixed**. |
| catalog/presentation/pages/categories_page.dart:34–35, 82, 207 | `groups[0]` / `groups[1]`, `'maintenance'` route, `?? 'svc-regular'` photo | `families` | **Fixed**. Every group is shown; no photo means a neutral tile. |
| catalog/presentation/pages/services_page.dart:343–390 | `categoryOf('maintenance')`, ARB `maintenanceTeaser` ("AC, plumbing, electrical, painting…") | Quoted categories' names | **Fixed**. |
| catalog/presentation/pages/company_page.dart:343, 927–988 | `catalog.badges[k]!`, the "In-house" / "Checked by Cleany" claims, fallbacks `coHoursV` ("Daily 8:00 AM – 8:00 PM…") and `coAreasV` | Companies' `badges[]`, `hours`, `areas` | **Fixed**. Badges are the API's; hours and areas show only when sent. |
| catalog/presentation/pages/companies_page.dart:141 | "Partner companies shown here are sample data…" | — | **Fixed** (sample mode only). |
| catalog/domain/services/catalog_search.dart:73–87, 222–232 | Search synonyms `_also`, `popularSearches` | Category `keywords`, `/search` trending | **Fixed** (the API's keywords; the sample's popular chips only in sample mode). |
| booking/presentation/widgets/booking_sheets.dart:172 | "Good to know" tip per category (ARB `gtk_tip_*`) | Category `tips` | **Fixed** (none means no note). |
| home/presentation/widgets/next_free_times_sheet.dart:117 | Confirmation note | `booking.policy.confirmationNote` | **Fixed**. It is **Hidden** while the server sends `null` (C110). |
| catalog/presentation/pages/service_detail_page.dart:305 | Team size "not in the API" | Type `teamSize` | **Fixed** (`recCleaners` from `teamSize`; null means hidden). |
| home/presentation/pages/home_page.dart:369 (ARB `companyLine`), home_hero.dart:239 (`chk1-3`), ARB `gtkTeamB`, `gtkPartnerB`, `companiesSub`, "Free inspection" | Brand line and marketing claims | No API field | **Kept** (app chrome). C123 asks whether the dashboard should own them. |

## 2. The booking form

| File:line | What | API source | Status |
|---|---|---|---|
| booking/domain/kit/booking_kit_data.dart:8–1565 (via booking_kit.dart) | The whole form: steps, families, categories and types, each type's estimate (`rate`, `min_h`, `base`, `room`, `bath`, `sqm`), fields, required rules, options, texts, limits | `GET /booking/form` + `/catalog` | **Fixed**. `BK.useServerKit` builds the kit from the server; nothing of the demo kit is kept. The server's `conditions` decide which questions apply (`size` now also for `other`). |
| booking_kit_data.dart:1233–1249 | `round_to 0.5`, `auto_workers` | `booking.estimate.roundTo`, `autoWorkers` | **Fixed**. |
| booking/domain/kit/booking_kit.dart:474–476; api_booking_repository.dart:701 | Workers `^[1-5]$` / `^[1-9]$`, fallback 5 | `booking.estimate.maxWorkers` | **Fixed**. |
| booking_kit.dart:122–130 | Upload and text limits | `/booking/form` `limits` | **Fixed**. |
| booking_kit.dart:107–118 | Window names | `booking.windows[].name` | **Fixed**. |
| booking/domain/kit/booking_kit_data.dart:838; book_property_page.dart:821–848; api_booking_repository.dart:1051 | "Google Maps location" field, "Use my current location" button, `mapLink` | The address's pin (`lat`/`lng`) | **Fixed**. Removed (owner): "another address" takes its pin from the map, and a saved address keeps its own. C112 asks the server to drop `map` from the form. |
| booking/domain/kit/booking_areas.dart:147–166 | Access, parking and request chips | `/booking/form` `options.access_suggestions`, `request_suggestions` | **Fixed** (QA A-6): the server's lists as chips (requests on the cleaning form); the sample's only in sample mode. |
| book_property_page.dart:447, 462, 539, 584, 723, 780, 791; book_customer_page.dart | Input limits (7 digits, steppers 20 and 60, lengths 80 / 120 / 60, no caps on name / email / business) | `POST /bookings` spec: size 100000, floors 300, facility units 100000, units 1000, rooms and bathrooms 50, name 100, email 200, business 160, street 120, building name 100 | **Fixed** (16 Nov, QA A-4): `limits.fields` from `/booking/form`; the spec's values only for a key it doesn't send. Over a maximum shows under the field. |
| book_review_page.dart:617 | `policyCleany(24)`, `coChangesPartner(24, 50)` | `booking.policy.rescheduleMinHours`, `freeCancelHours`, `lateCancelFeePct` | **Fixed**. |
| book_schedule_page.dart:174, schedule_parts.dart:400 | `bfMorningOffer(10)` "Sun–Wed", the `'−10%'` badge | `discounts.morning {pct, days}` | **Fixed**. |
| book_review_page.dart:191; api_shop_repository.dart:269 | `'apartment'` / `'-'` / kind `'other'` / English label `'Other'` | What the customer gave | **Fixed**. |
| api_booking_repository.dart:1271, 1405; upcoming_card.dart:54 | Window `'08:00'`, `?? 'morning'` | `booking.windows` | **Fixed**. |
| api_booking_repository.dart:1598 | `InitialQuote.status ?? 'sent'` | `quotes.initial.status` | **Fixed** (unknown means none). |
| api_booking_repository.dart:1410 | A visit's address titled `kind: 'other'` | Address `kind` / `label` | **Fixed** (its building, else its type). |
| booking_areas.dart:12–102 | The 12 service areas, their bounding boxes, ID mapping | `GET /areas` (`bounds`, `boundary`), `/areas/lookup` | **Partly.** Area *names* come from the form's `areas` options. The pin-to-area lookup still uses the app's boxes, because every live area has `bounds` and `boundary` null (C116). |
| booking_areas.dart:129–135 | Property types | `/booking/form` `options.property_type` | **Fixed** (the address form uses the form's options; icons are styling). |
| booking_areas.dart:137–144 | Address lengths | `POST /addresses` spec: zone 10, street 60, building 20, any text | **Fixed** (16 Nov, QA A-4): `limits.saved_address` from `/booking/form` (zone 10, street 60, building 20, unit 40, label 40, access 500); the spec's values only as fallback. The validator no longer requires 1–6 digits or the sample's 12 areas. |
| booking_areas.dart:176–186 | Cancellation reasons | `/app/config` `values.cancelReasons` | **Fixed**. |
| bookings/presentation/widgets/booking_parts.dart:1084–1089 | Quote-decline reasons | `values.declineReasons` | **Fixed**. |
| booking_areas.dart:188–200 | Skip-reason names | No API field (`skipReason` is text) | **Kept** for the sample; the API's text is shown as sent (C114). |
| booking_parts.dart:1140, 1452 | Note `maxLength 300` (decline, cancel) | Decline `reason` 500 (spec); cancel `note` has no limit in the spec | Decline: **Spec** (440, leaving room for the chosen reason). Cancel: **Fixed** (QA A-5): `limits.cancel_note` (500); the review comment reads `limits.review_comment` (1000). |
| booking_areas.dart:203–208; receipt_page.dart:261, 302 | Support phone and email, office address, "Cleany Facility Services W.L.L." on the receipt | `GET /bookings/{id}/receipt` `company {nameEn, nameAr, address, phone}` | **Fixed** (the receipt's own seller; sample only otherwise). |
| booking_engine.dart:14–40 `BookingConfig` | Lead time, rules, rates, hours | `booking.*`, `/policy` | **Sample** (the sample engine). The policy screens use `/bookings/{id}/policy`. |
| booking_engine.dart:434 `techVisitHours = 2`, 449 `?? 2` | Length of a quoted visit for `/availability` | `/availability` works out `need` itself | **Fixed** (QA A-1, A-7): a cleaning visit is asked with `POST /estimate`'s `hours` and `workers` (within the company's `maxWorkers`); a site visit with `booking.policy.siteVisitMinutes`. `techVisitHours` only when the policy doesn't say. |
| booking_engine.dart:597–650 | Demo quote prices | — | **Sample**. |
| app/providers/payment_methods_provider.dart:9 | `cashOnlyProvider` | `values.paymentMethods[].available` | **Kept** (owner's decision, cash only). C120 asks the server to say so. |
| visit_text.dart:128; booking_parts.dart:1487; book_customer_page.dart:98 | `card_on_site` / `pay_link` | `paymentMethods` | **Kept** (unused while cash only). |

## 3. Support, legal, profile

| File:line | What | API source | Status |
|---|---|---|---|
| support/presentation/pages/new_ticket_page.dart:219; support_catalog.dart:26–41; api_support_repository.dart:24–40 | Request types and the `quality` → `booking` mapping | `/support` `requestTypes` | **Fixed** (the API's keys, sent and read as they are). |
| new_ticket_page.dart:67; fields.dart:617; photo_picker.dart:240; ticket_page.dart:263; feedback_sheet.dart:48, 109 | Description 10–400, reply 400, photos 4, feedback 10–1000 | `/support` `limits` (5–2000, 2000, 4, 10–1000) | **Fixed**. The contact phone is optional (spec). |
| support/presentation/pages/rate_page.dart:120–122 | Review tags | `values.reviewTags` (+ `positive`) | **Fixed**. |
| support/presentation/widgets/contact_sheet.dart | Phone, WhatsApp, address and hours ignored | `/support` `contact` | **Fixed**. Each is shown when set; live, all four are null (C117). |
| support/presentation/pages/help_page.dart:62 | FAQ | `/support` `faqs` + `faqCategories` | **Fixed** (grouped; the sample's FAQ only in sample mode). |
| legal/presentation/widgets/legal_sheet.dart:24 | `https://cleany.qa/$lang/$page` | `GET /legal/{kind}` `url` | **Fixed** (the API's own text in a sheet when there's no URL). |
| profile/presentation/widgets/profile_parts.dart:123 | "version 1.7" | The installed build | **Fixed** (`package_info`). The "made by" credit is **Kept**. |
| profile/presentation/pages/notif_prefs_page.dart:70–110 | Fixed notification rows | `/notifications/settings` | Already the API's in API mode; the fixed rows are **Sample**. |
| booking/presentation/pages/address_form_page.dart:237; profile/pages/addresses_page.dart:138–169 | Address kinds | `values.addressKinds` | **Fixed** (address form); the list's icons are styling. |
| core/utils/validators.dart, `+974`, QAR, OTP/resend timers | Format rules, currency, UI timing | — | **Kept**. |

## 4. Shop (shown only when `/app/config` `shop.enabled`)

| File:line | What | API source | Status |
|---|---|---|---|
| shop/data/repositories/api_shop_repository.dart:170–175 | Sample category tints | `/shop` categories' `tint` | **Fixed** (each category's own tint; the paper colour when none). |
| shop_parts.dart:803; order_placed_page.dart:258; shop_order_page.dart:525 | A line's category from sample product IDs | Order item `category` | **Fixed**. |
| shop/presentation/widgets/shop_text.dart:115 | Area names | The form's `areas` | **Fixed**. |
| shop/presentation/providers/shop_search_provider.dart | Sample search words | — | **Fixed** (the API's index has only its names and descriptions). |
| api_shop_repository.dart:149 | `?? 999` stock | `stock.left` / `stock.count` | **Fixed** (not counted means no cap of the app's own). |
| boot_provider.dart:24 | Shop `?? true` | `shop.enabled` | **Fixed** (hidden until known). |
| api_shop_repository.dart:36–44 `shopCategoryKeys`, `shopArtOf` | API key → drawing family | — | **Kept** (styling: the still-life drawings). |
| checkout_page.dart:638 ARB `spWinClosed` "Orders close two hours before…"; shop_banner.dart:75 `'prod-shelf'` | Cut-off in a sentence; asset as content | No API field | **Kept**. C122 asks for a cut-off. |
| shop/domain/entities/shop_entities.dart:8–17 `ShopRules` | Fee 10, free over 150… | `/shop` `settings` | **Sample**. |

## 5. Sample imports (outside `data/sample/`)

| Import | Verdict |
|---|---|
| Providers choosing Sample or Api: `auth_providers.dart`, `booking_providers.dart`, `shop_providers.dart`, `inbox_providers.dart`, `support_providers.dart`, `account_providers.dart`, `catalog_providers.dart` | OK (wiring) |
| `api_address_repository.dart` → `SampleAddressRepository.validate`, `sampleError`, `sampleValidation` | **Fixed** (`validateAddressForApi`, the spec's rules) |
| `auth_repository_impl.dart`, `api_account_repository.dart` → `SampleAuthRepository.normPhone` | **Fixed** (`core/utils/qatar_phone.dart`) |
| `api_catalog_repository.dart` → `sample_catalog_data.dart` | **Fixed** |
| `booking_engine.dart` → `sample_kit_maps.dart` | The sample engine only; `kitSvcOf` returns the type key in API mode |
