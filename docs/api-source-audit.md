# API source audit: customer app, every screen

Branch `new-design`, audited 19 Nov 2026. Checked against the live API (`https://app-api.cleany.qa/api/v1`, test customer, one pass of: `/auth/login`, `/catalog?include=types,providers`, `/booking/form`, `/app/config`, `/app/version`, `/support`, `/shop`, `/shop/orders`, `/companies`, `/companies/{id}`, `/bookings`, `/bookings/{id}`, `/bookings/{id}/policy`, `/notifications`, `/notifications/settings`, `/profile`, `/addresses`, `/areas`, `/search/trending`, `/legal/terms`, `/legal/privacy`).

**Source key.** **A** = an API field (named). **UI** = app chrome: labels, buttons, headings, generic instructions and errors that state no business fact. These are only counted, not listed. **Brand** = a brand asset for the owner to approve. **V-n** = a violation, described in section 2.

Coverage = the distinct ARB strings the screen uses (from a scan of every `l.` / `context.l10n.` key per file, matched against `app_en.arb`), plus every image, number and API field it shows. Each string was classified. Strings that make a claim were checked in context: whether they show in API mode, what shows them, and the live value.

## Live API state that matters (19 Nov)

| Field | Live value | App shows |
|---|---|---|
| `/catalog` `discounts.firstBooking` | `{pct:15, eligible:false}` | First-booking card hidden (`eligible == false` maps to null, `api_catalog_repository.dart:651`). Correct. |
| `/catalog` `discounts.morning` | `{pct:10, days:[sun..wed], window:morning}` | −10 % badge on schedule and next-free sheet. A. |
| `/catalog` `booking.policy` | reschedule 24 h, free-cancel 24 h, late fee 50 %, site visit 45 min, fee 0, quote valid 3 days, `confirmationNote: null` | Policy lines use these; "Free inspection" comes from `siteVisitFee: 0`. A. |
| `/catalog` categories `photo` | all 11 set | Category tiles and Home slides use them. A. |
| `/catalog` types `photo`, `summary`, `included`, `excluded`, `teamSize` | all null or empty | Hidden. Cleany service rows show a plain paper tile. |
| Providers' services `photo` | all null | Plain tile. |
| `/companies` `cover`, `logo` | all null | Colour cover with an initial mark. |
| `/companies/{cleanyId}` | `data: null` (Cleany has no company record) | The Cleany page falls back to app text (V-3, V-10). |
| `/app/config` `texts` | `brandLine`, `welcomeTitle`, `welcomeText` set | **Not read anywhere in the app** (V-1, V-6). |
| `/support` `contact` | email, phone, WhatsApp, address, hours, title, text, tips: all set | All shown by the contact sheet. A. |
| `/booking/form` `text.confirm_note` | "{company} confirms the exact arrival time within your preferred time of day." | Used on the schedule step. Not used on the next-free sheet or the sent page (V-14). |
| `/booking/form` `text.vat_none`, `booking.vatRate: 0` | set | Not used by the Shop receipt (V-17). |
| `/shop` products `photo` | all 18 null | A drawn product illustration on every product (V-16). |
| `/shop` products `usedByTeam` | false for all 18 | The app uses `bestSeller` as "used by our team" (V-15). |
| `/shop` `settings` | fee 10, freeOver 150, maxPerProduct 10 | Fee, free-delivery bar and banner. A. |
| `/app/config` `paymentMethods` / `shopPaymentMethods` | cash only `available:true` | Cash only. But the auth gate still promises card and online (V-7). |

## 1. Per screen

### App shell, start, system

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Splash `app/shell/splash.dart` | none | Brand: `ob-1..3`, `ripple`, `logo-mask`, native splash `#19130F` | 1 string, 6 images |
| Update / maintenance gate `app_update_gate.dart` | `/app/version` `updateRequired`, `updateAvailable`, `message`, `storeUrl`, `maintenance.on/message` | none (ARB title, API message when sent) | 8 |
| 404 `not_found_page.dart` | none | none | 3 |
| Tab bar `app_frame.dart` | Shop tab: `/app/config` `shop.enabled` | none | 5 |
| Toasts `core/widgets/toast.dart` | messages come from callers; write errors use the API `message` | Brand: `assets/icons/icon-64.png` in the push toast | — |

### Auth

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Welcome `welcome_page.dart` | Terms/Privacy links: `GET /legal/{kind}` (`showLegalDocument`) | **V-6**: slide texts `ob1–3` are the app's. Brand: `ob-1/2/3.webp` | 18 strings, 3 images |
| Sign in `sign_in_page.dart` | `POST /auth/login` errors (`message`) | none | 10 |
| Sign up `sign_up_page.dart` | `POST /auth/register` errors | minor V-30 (`createAccountSub` "It takes a minute") | 18 |
| Verify `verify_page.dart` | `POST /auth/verify` | none | 8 |
| Forgot `forgot_page.dart` | `/auth/forgot`, `/auth/reset` | none | 12 |
| Auth gate `auth_gate_page.dart` | none | **V-7**: `gate3` "Pay in cash, by card or online", `gateShop2` "…or with your next visit", `gateShop3` "Pay online, by card or in cash on delivery"; `gate1` "Book in about a minute" | 11 |
| Legal accept gate `legal_pending_gate.dart` | `/profile` `legalPending[]`, `/legal/{kind}` title, version | none | 7 |

### Home

| Screen / part | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Hero `home_hero.dart` | user `name`; unread count (`/notifications` unread); default address (`/addresses`); Shop search on (`shop.enabled`) | **V-4**: `chk1–3` "Trained team · Flexible timing · Reliable quality". **V-5**: tagline `hero1/2` "Your home deserves a reset." Brand: `header-still.webp`, `ripple.webp` | 14 strings, 2 images |
| Upcoming card `upcoming_card.dart` | `/bookings` `services[].name`, `startAt`, `timeWindow`, `address.area`, team names (`/bookings/{id}` `team[]`) | none | 4 |
| Service show `service_show.dart` | `/catalog` `featured[]` `name`, `photo`, `pricing`; "From QAR x/hr" = `lowest.hourly`; quote line from `policy.siteVisitFee` | none | 7 |
| Categories grid `category_grid.dart` | `/app/config` `categories[].visible` + `/catalog` category `name`, `photo`, `photoPosition`, `icon`, `tint`; company count from `providers[]` | none | 1 |
| Partner rail (`home_page.dart` `_CompanyRail`) | `/companies` `name`, `tagline`, `color`, `logo`, `rating`, `reviewsCount` | none | — |
| First-booking promo `_PromoCard` | `discounts.firstBooking.pct` + `eligible` + `categories` | Hidden live (eligible false). Minor V-23: `promoFirstB` "Applied automatically at checkout." | 3 |
| Rate prompt / Book again `home_prompts.dart` | `/bookings` past items, `reviewed` | none | 6 |
| Footer `home_page.dart:396` | none | **V-1**: `companyLine` "Cleany Facility Services W.L.L. · Part of TAM Holding Group" | 1 |
| Next free times sheet `next_free_times_sheet.dart` | `/app/config` `nextAvailable.*`, `defaults`; `/availability` slots; `discounts.morning.pct`; `policy.confirmationNote` (null, so hidden) | **V-14**: `naPopB` "…Cleany confirms the exact arrival time" (the app's own sentence, names Cleany even for a partner) | 7 |
| Address picker sheet | `/addresses` | none | — |

### Catalogue

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Categories (Cleany Services) `categories_page.dart` | `/catalog` `families[]`, categories, `lowest.hourly` | **V-10**: `cleanyServicesSub` "Cleaning and maintenance by Cleany's own trained team." | 7 |
| Category `category_page.dart` | category `name`, `description`, `photo`, types, providers, rates | minor V-27: `catMaintNote` "Cleany sends you a quotation, and nothing is done before you accept it" (said for partners' categories too) | 6 |
| Kit category `kit_category_page.dart` | types, Cleany rate, partner list (`providers[]`), `lowest` | none (`kcPartnersNone` comes from the provider count) | 12 |
| Services `services_page.dart` | Cleany's hourly types (`providers[kind=cleany].services[]` `name`, `price`, `minHours`); `booking.maxVisitHours` | **V-10**: `servicesSub` "Cleaning by Cleany's own team, priced by the hour…" | 15 |
| Service detail `service_detail_page.dart` | service `price`, `minHours`; `estimate.maxWorkers` ("1–5 cleaners"); `/availability` next times; `maxVisitHours`; `materialsPerHour`; `rescheduleMinHours`; category `tips` | **V-8**: `gtkTeamB` "Done by trained Cleany staff, employed and supervised by Cleany…" (line 468). **V-11**: `gtkCancelB` "…Cleany bookings can be rescheduled but not cancelled" (476–477). Minor V-26: `noneAvailable` "Fully booked this week" | 26 |
| Companies `companies_page.dart` | `/companies` `name`, `tagline`, `color`, `rating`, `reviewsCount`, `lowest`, `badges` | **V-10**: `companiesSub` "Every partner is checked and signed up by Cleany." (72), `cleanyServicesStrip` "by Cleany's own team" (139) | 11 |
| Company `company_page.dart` | `/companies/{id}` `name`, `tagline`, `about`, `cover`, `logo`, `rating`, `reviewsCount`, `jobsDone`, `responseMinutes`, `badges[]`, `promo`, `hours.daysLabel/from/to`, `areas[]`, `languages[]`, `partnerSince`, `listing`, reviews; policy hours and % from `booking.policy` | **V-3**: `coGroup` "Part of TAM Holding Group" when `partnerSince` is missing, which is always the case on Cleany's page (338). **V-11**: `coChangesCleany*` "Cleany's own services can't be cancelled" (990–991). **V-12**: `coChangesPartner(freeCancelHours, pct)` also uses the free-cancel hours as the reschedule hours (994). Minor V-28: rating "0.0" when `jobsDone > 0` and there are no reviews (454) | 38 |
| Search `search_page.dart` | `/search` (results, `trending`, `popular`, recent); category `keywords`; rates; provider counts | none | 18 |
| Maintenance `maintenance_page.dart` | quoted categories (`pricing: quote`), photos, `siteVisitFee` | none | — |

### Booking form (6 steps) and sheets

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Good-to-know sheet `booking_sheets.dart:40–105` | `lowest`/company rate, `materialsPerHour`, `rescheduleMinHours`, `lateCancelFeePct`, `limits.files` | **V-8**: `gtkTeamB` (85). **V-9**: `gtkPartnerB` "A partner company checked by Cleany" (87), although the API sends a badge. **V-11**: `gtkCancelB*` (92). **V-12**: `gtkPartnerCancelB(hours = rescheduleMinHours, pct)` uses the reschedule hours as the free-cancel hours (99) | 44 (file) |
| Customer `book_customer_page.dart` | `/booking/form` fields, `limits.fields`, `customerTypes`; profile name, phone, email | none | 2 + form text |
| Service `book_service_page.dart` | form types, company rates (`services[].price`), `maxTypes`, `maxTypeHours`, `autoWorkers` ("Cleany suggests n") | none | 13 |
| Property `book_property_page.dart` | form fields and options (`property_type`, areas), `limits`, `access_suggestions`, `request_suggestions`, `/addresses` | none (area lookup still uses the app's boxes, C116) | 10 |
| Schedule `book_schedule_page.dart` + `schedule_parts.dart` | `/availability`, `booking.windows`, `hours`, `daysAhead`, `leadMinutes`, `discounts.morning`, `text.confirm_note`, `text.friday_note` | none (falls back to the app's `bfConfirmNoteCo` only when the server note has no `{company}`) | 13 + 8 |
| Extras `book_extras_page.dart` | form `request_suggestions`, `limits.instructions`, `limits.files` | none | 7 |
| Review `book_review_page.dart` | `POST /estimate` lines, hours, workers, materials, discount, VAT, total; `booking.policy` hours and %; payment = `cashOnlyProvider` | **V-11**: `policyCleany` / `coChangesCleanyNoHours` (662–663). The card lines (`bfPayOnlineNow` etc.) are gated by cash-only: OK | 28 |
| Sent `book_sent_page.dart` | `POST /bookings` reply `ref`, status, company, window | **V-14**: `bfSentBEst` "{company} picks the exact arrival time within {when}. You get a notification." (183). Shop card **V-15** (KeepFresh) | 21 |
| Pay later `pay_later_page.dart` | — | Reachable only when not cash-only: OK while cash only | 16 |
| Card payment sheets `BookingPaymentSheet`, `ShopPaymentSheet` | — | Demo cards only with `SAMPLE_DATA`; card flows unreachable while cash only: OK | 14–44 |
| Address form `address_form_page.dart` + `address_map.dart` | `values.addressKinds`, `limits.saved_address`, areas, `/addresses` | none (the `buildingNamePh` example "Porto Arabia, Tower 12" is placeholder chrome) | 34 + 15 |

### Bookings

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Bookings list `bookings_page.dart` | `/bookings` `counts`, `items[]` `ref`, `status`, services, `startAt`, `company`, `total`, `address.area` | none | 10 |
| Booking detail `booking_detail_page.dart` + `booking_api_parts.dart` + `booking_parts.dart` | `/bookings/{id}` `booking`, `lines`, `team[]` (`name`, `jobTitle`), `company`, `events`, `files`, `finishPhotos`, `quotes`, `siteVisit`, `due`, `payments`, `review`, `cancellation`, `can`; `/bookings/{id}/policy` `reschedule.*`, `cancel.*`, `reasons` | **V-11**: `cleanyNoCancelNote` chosen by the company kind, not by `policy.cancel` (`booking_detail_page.dart:708`). **V-13**: `crWho` "…usually within minutes" (`booking_parts.dart:1496`). Minor V-25: `tlNowReviewing` "…may call you" (203), `reschedLate` "…go through customer care" (1620). **V-22**: unknown company maps to Cleany (`api_booking_repository.dart:1476`) | 62 + 35 + 85 |
| Reschedule `reschedule_page.dart` | `/availability`, windows, `policy.reschedule` | none | 14 |
| Receipt `receipt_page.dart` | `/bookings/{id}/receipt` `company {nameEn, nameAr, address, phone}`, lines, payments, refunds | none | 20 |
| Private video `private_video_page.dart` | `files[]` URL | none | 1 |
| Rate `support/rate_page.dart` | `values.reviewTags`, `limits.review_comment`, team names | none | 15 |

### Profile

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Profile `profile_page.dart` + footer `profile_parts.dart` | `/profile` `name`, `email`, `phone`, `photo`, deletion state; version from `package_info` | **V-2**: `groupLine` "Part of TAM Holding Group" (`profile_parts.dart:135`). The "made by sayndtech" credit is UI | 32 + 6 |
| Personal `personal_page.dart` + `contact_change_sheet.dart` | `/profile` fields, `emailVerified`, `phoneVerified` | none | 22 + 26 |
| Addresses `addresses_page.dart` | `/addresses` | none | 16 |
| Payments `payments_page.dart` | `/payments` list (bookings and Shop orders) | `cardsNote` hidden while cash only: OK | 5 |
| Security `security_page.dart` | `/auth/change-password` | minor V-29: `securityNote` "Cleany will never ask for your password…" (owner to approve) | 19 |
| Notification prefs `notif_prefs_page.dart` | `/notifications/settings` `items[]` `title`, `description`, `icon`, `enabled`, `locked`, `channels` | none (the app's own rows are sample only) | 16 |
| Delete account `delete_account_page.dart` | `DELETE /profile` (API mode shows `_DeleteNow`; the 30-day texts are sample only) | none | 19 |

### Support and updates

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Help `help_page.dart` | `/support` `faqs`, `faqCategories` | minor V-24: `stillNeedHelpB` "Our team replies during working hours." (152); `faqEmptyB` | 11 |
| Contact sheet `contact_sheet.dart` | `/support` `contact.title`, `text`, `phone`, `whatsapp`, `email`, `address`, `hours`, `tips` | none in API mode (`contactSub` "Every day, 10:00 AM – 6:30 PM" is sample only). Minor V-24: `feedbackSub` "We read everything, but we don't reply" | 15 |
| Feedback sheet | `limits.feedback` | none | 10 |
| Tickets / Ticket / New ticket | `/support` `requestTypes`, `statuses`, `resolutions`, `limits`; `/tickets` | none | 5 / 12 / 16 |
| Notifications / Updates `notifications_page.dart` | `/notifications` `title`, `body`, `kind`, `read`, `createdAt`; feed items | none (the app's own wording only when the API sends no `title`) | 14 + 8 |

### Shop (shown when `shop.enabled`)

| Screen | API-backed (A) | Violations | Coverage |
|---|---|---|---|
| Shop banner on Home `shop_banner.dart` | `shop.homeBanner` | Brand: `prod-shelf.webp` (a photo of products). Minor V-31: `spBannerE` "New on Cleany", `shopSub` | 8 |
| KeepFresh card (Sent page) `shop_banner.dart:204` | product names and prices | **V-15**: products picked by `team`, which is set from `bestSeller` (`api_shop_repository.dart:161`); `spFreshB` "The products our team uses…"; card shown even with no picks | — |
| Shop home `shop_home_page.dart` | `/shop` `categories[]`, products, `settings.freeOver`, `open` | **V-16** (drawings). Minor V-31: `shopSub`, `spCollection` "The Cleany Collection" | 26 |
| Category / Search | `/shop?category=`, `bestSeller`, search | V-16 | 2 / 8 |
| Product `product_page.dart` | `name`, `size`, `price`, `stock`, `description`, `howToUse`, `bestSeller`, delivery slots | **V-16**: drawing in place of `photo` (165) | 11 |
| Cart `cart_page.dart` | `settings.fee`, `freeOver`, `maxPerProduct`, prices | minor V-31: `spCartEmptyB` "We deliver them to your door." | 13 |
| Checkout `checkout_page.dart` | `/shop/windows` slots, `/addresses`, `shopPaymentMethods`, quote total | **V-18**: `spTermsNote` "You can cancel until your order is packed…" (452) | 36 |
| Order placed / Orders / Order `shop_order_page.dart` | `/shop/orders` `status`, `items`, `delivery`, `driver`, `payments`, timeline | **V-17**: `spReceiptNote` "Prices include everything. No VAT is charged in Qatar." (917). **V-19**: `spMovedNote` "…still with free delivery" (268). **V-20**: `spEtaB` "Delivered by the Cleany team" when no driver is set (219) | 10 / 6 / 62 |

---

## 2. Summary

### (1) Violations (status 19 Nov: V-7…V-28 fixed in the app, V-1…V-6 kept by the owner; guard: `test/architecture/api_source_guard_test.dart`) (23 items, plus one row of minor wording; V-21 not used)

| # | File:line | What shows | Change |
|---|---|---|---|
| V-1 | `features/home/presentation/pages/home_page.dart:396` | "Cleany Facility Services W.L.L. · Part of TAM Holding Group" (`companyLine`) | Show `/app/config` `texts.brandLine` (live: "Cleaning and home services in Qatar"); hide the footer when it is absent. The legal name or group line needs an API field (M-1). **Kept (owner, 19 Nov):** brand footer stays. |
| V-2 | `features/profile/presentation/widgets/profile_parts.dart:135` | "Part of TAM Holding Group" (`groupLine`) | Remove, or read M-1. **Kept (owner, 19 Nov):** brand line stays. |
| V-3 | `features/catalog/presentation/pages/company_page.dart:338` | "Part of TAM Holding Group" (`coGroup`) whenever `partnerSince` is missing (always on Cleany's page) | Show nothing when there is no `partnerSince`. **Kept (owner, 19 Nov):** brand line stays. |
| V-4 | `features/home/presentation/widgets/home_hero.dart:239` | "Trained team · Flexible timing · Reliable quality" | Remove, or read M-3. **Kept (owner, 19 Nov):** hero trust points stay. |
| V-5 | `home_hero.dart:173–174` | "Your home deserves a reset." | Read `texts` (M-3), or the owner approves it as a brand tagline. **Kept (owner, 19 Nov):** brand tagline. |
| V-6 | `features/auth/presentation/pages/welcome_page.dart:96–98` | Slide texts `ob1–3` ("Book professional cleaning in a minute…", "Pay in cash…") | Use `texts.welcomeTitle` / `welcomeText` (sent but unread); per-slide texts need M-2. **Kept (owner, 19 Nov):** Welcome slides (texts and photos) stay. |
| V-7 | `features/auth/presentation/pages/auth_gate_page.dart:45–46` | "Pay in cash, by card or online", "Pay online, by card or in cash on delivery", "…or with your next visit", "Book in about a minute" | Build the payment line from `paymentMethods` / `shopPaymentMethods` where `available`, or drop it. Remove the time claim. **Fixed:** payment line = `available` names from `paymentMethods` / `shopPaymentMethods` (cash only while `cashOnlyProvider`), none: no line (`gatePayNames`); "in about a minute" and "with your next visit" dropped. |
| V-8 | `catalog/presentation/pages/service_detail_page.dart:466–468`; `booking/presentation/widgets/booking_sheets.dart:85` | "Done by trained Cleany staff, employed and supervised by Cleany…" | Hide the row, or show Cleany's `badges[]` once `/companies/{cleanyId}` sends them (M-5). **Fixed:** row shows Cleany's API `badges[]` only; none: no row. |
| V-9 | `booking_sheets.dart:87` | "A partner company checked by Cleany…" | Use the company's API `badges[].name` (live: "Verified by Cleany"); no badge means no row. **Fixed:** the company's API `badges[]` names; none: no row. |
| V-10 | `categories_page.dart:43`, `services_page.dart:65`, `companies_page.dart:72`, `companies_page.dart:139` | "…Cleany's own trained team", "Every partner is checked and signed up by Cleany", "priced by the hour. You see the total…" | Neutral subtitles (no claim), or an API text (M-3). **Fixed:** neutral subtitles. |
| V-11 | `company_page.dart:990–991`, `booking_sheets.dart:92`, `service_detail_page.dart:476–477`, `book_review_page.dart:662–663`, `bookings/presentation/pages/booking_detail_page.dart:708` | "Cleany's own services can't be cancelled" (a rule decided by the company kind) | On a booking, read `/bookings/{id}/policy` `cancel.allowed` / `reason`. Before booking, use a provider-level `cancellable` field (M-6); without it, say only the reschedule rule. (`booking_parts.dart:1443` is correct: it comes from the API error `cleany_no_cancel`.) **Fixed:** detail reads `/policy` `cancel.allowed`/`reason` (never the company kind); before booking only the reschedule rule (M-6 for the rest). |
| V-12 | `booking_sheets.dart:99`; `company_page.dart:994` | One `{h}` used for both reschedule and free-cancel hours | Two placeholders: `rescheduleMinHours` and `freeCancelHours`. **Fixed:** `{r}` reschedule hours and `{h}` free-cancel hours (also on the Review step). |
| V-13 | `bookings/presentation/widgets/booking_parts.dart:1496` | "…accepts or declines it, usually within minutes." | Drop "usually within minutes". **Fixed** (also `reschedReconfirm`). |
| V-14 | `home/presentation/widgets/next_free_times_sheet.dart:87`; `booking/presentation/pages/book_sent_page.dart:183` | "Cleany confirms the exact arrival time" / "{company} picks the exact arrival time… You get a notification." | Use `/booking/form` `text.confirm_note` with `{company}` (as the schedule step does); none means no sentence. **Fixed:** `confirmationNote`, else the form's `text.confirm_note` with `{company}`; none: no sentence. Sent page: "Sent to {company} for {when}." + the server note. |
| V-15 | `features/shop/data/repositories/api_shop_repository.dart:161`; `shop_banner.dart:216–219, 245` | Best sellers presented as "The products our team uses"; card shown with no picks | `team: j['usedByTeam'] == true`, and hide `KeepFresh` when there are no picks (live: 0, so the card should not show). **Fixed.** |
| V-16 | `shop/presentation/widgets/product_art.dart:493–495` (used by `shop_parts.dart:236, 810, 1211`, `product_page.dart:165`) | A drawn bottle or tool for every product (all 18 `photo: null`) | With no `photo`, show the neutral Cleany placeholder (as `AppImage` does), not a drawing that looks like the product. Product photos are needed (M-8). **Fixed:** API mode shows `CleanyImagePlaceholder` (drawings only in the sample). |
| V-17 | `shop/presentation/pages/shop_order_page.dart:917` | "Prices include everything. No VAT is charged in Qatar." | Use `/booking/form` `text.vat_none` when `booking.vatRate == 0`; otherwise nothing. **Fixed.** |
| V-18 | `shop/presentation/pages/checkout_page.dart:452` | "You can cancel until your order is packed. You pay in cash on delivery." | Payment line from `shopPaymentMethods`; cancel rule from M-7, else drop it. **Fixed:** note dropped (and the order page's `spCancelUntil`); the payment choice shows the methods. |
| V-19 | `shop_order_page.dart:268` (+ ARB `nShopMovedB`) | "…still with free delivery" | Say "free delivery" only when the order's `fee == 0`. **Fixed:** `spMovedNoteFree` only when `fee == 0`; the push text is neutral. |
| V-20 | `shop_order_page.dart:219` | "Delivered by the Cleany team to {where}" when there is no driver | Neutral: "Delivered to {where}". **Fixed.** |
| V-22 | `booking/data/repositories/api_booking_repository.dart:1476` (also `book_intro_gate.dart:48`, `book_customer_page.dart:101`, `notif_text.dart:92`) | A booking whose company isn't matched shows as Cleany (name, Cleany's rules) | Use the booking's own `company` / `companyName`; never default to Cleany. **Fixed:** unknown company = the booking's own name, no mark/rating/page link, never Cleany (repo, detail, `companyName`, notification text). The form's own default provider for a new booking (`book_intro_gate`, `book_customer_page`) is unchanged. |
| V-26 | `service_detail_page.dart:357` | "Fully booked this week", whatever window was checked | Neutral, or "in the next {n} days" with `nextAvailable.aheadDays`. **Fixed:** "No free times in the next {n} days" with `booking.daysAhead`; none: "No free times found". |
| V-28 | `company_page.dart:454` | Rating "0.0" when `jobsDone > 0` and there are no reviews | Show the rating only when `reviewsCount > 0`. **Fixed** (no stats box when nothing has a number). |
| V-23–25, V-27, V-29–31 (wording) | `home_page.dart:539` "Applied automatically at checkout."; `help_page.dart:152` "Our team replies during working hours."; `contact_sheet.dart:313` "we don't reply"; `booking_parts.dart:203` "may call you", `:1620` "go through customer care"; `category_page.dart:79` "Cleany sends you a quotation"; `security_page.dart:210`; `sign_up_page.dart:165` "It takes a minute"; Shop `spBannerE`, `shopSub`, `spCollection`, `spCartEmptyB`, `spFreshB` | Process and marketing claims written in the app | The owner approves each one as UI chrome, or it moves to `/app/config texts` (M-3). `stillNeedHelpB` can show `contact.hours` instead. **Fixed:** `stillNeedHelpB`, `feedbackSub`, `tlNowReviewing`/`stLongReviewing`, `reschedLate`, `catMaintNote`, `securityNote` made neutral. **Kept for the owner:** `promoFirstB` (card hidden live), `createAccountSub`, Shop taglines. |

Correct as built (these were checked, so they need not be checked again): first-booking card (`eligible`), morning offer, inspection fee wording, contact sheet, receipt seller, notification texts, notification settings, payment and card flows gated by cash-only, demo cards only in sample mode, categories with API photos, delete-account in API mode, sample-only strings (`contactSub`, `coHoursV`, `coCheckedB`, `coInhouseB`, `deleteB`, `legalPlaceholder`, `npOffersB`). Every network image goes through `AppImage` (`core/widgets/app_image.dart`: cache plus placeholder); `Photo` (`media.dart:62`) and `coCoverImage` (`company_widgets.dart:45`) load an asset only for non-`http` names, which only the sample produces.

### (2) Missing API fields for the backend

| # | Endpoint + field | Example | Where it shows |
|---|---|---|---|
| M-1 | `/app/config` `texts.legalLine` (+ `texts.groupLine`) | "Cleany Facility Services W.L.L. · Part of TAM Holding Group" | Home footer, Profile footer, Cleany's company page |
| M-2 | `/app/config` `texts.welcomeSlides[] {eyebrow, title, text, photo}` (`welcomeTitle`/`welcomeText` exist but cover one slide) | `{eyebrow:"Choose", title:"Your home deserves a reset.", text:"…"}` | Welcome slides |
| M-3 | `/app/config` `texts.heroTitle`, `texts.heroPoints[]`, `texts.authGatePoints{book[], shop[]}`, `texts.cleanyServicesSub`, `texts.companiesSub`, `texts.shopSub` | `heroPoints:["Trained team","Flexible timing"]` | Home hero, auth gate, Categories / Services / Companies subtitles, Shop banner |
| M-4 | `/catalog` `booking.policy.confirmationNote` (null) | "{company} confirms the exact arrival time…" | Next-free sheet. The form's `text.confirm_note` can serve until then. |
| M-5 | `GET /companies/{cleanyId}` returns `data: null` | Cleany's `about`, `badges[]` (e.g. `inhouse` "Employed and trained by Cleany"), `hours`, `partnerSince` | Cleany's company page; the "Cleany's own team" row |
| M-6 | `/catalog` providers `company.cancellable` (or `booking.policy.cleanyCancellable`) | `false` for Cleany | Good-to-know, Company page, Review step, Service detail |
| M-7 | `/shop` `settings.cancelUntil` | `"packed"` | Checkout terms note |
| M-8 | `/shop` products `photo` (all 18 null), categories `photo` (all 6 null) | `{small, medium, large}` | Shop home, category, product, cart, orders |
| M-9 | `/catalog` types `photo` and providers' `services[].photo` (all null), `summary`, `included`, `excluded`, `teamSize` (C37, C109) | — | Cleany services rows, service detail |
| M-10 | `/companies` `logo`, `cover` (all null) | — | Company cards and page (colour and initial mark now) |
| M-11 | `/areas` `bounds` (C116, still null) | — | Address map area lookup |
| M-12 | Optional `company.cancelResponseMinutes` if a time claim is wanted | `30` | Cancel-request sheet (V-13) |

### (3) Brand assets for the owner to approve

| Asset | Where |
|---|---|
| `assets/images/ob-1.webp`, `ob-2.webp`, `ob-3.webp` | Welcome slides, splash preload |
| `assets/images/header-still.webp` | Home hero background |
| `assets/images/prod-shelf.webp` | Shop banner on Home: a photo of products, so confirm they are real Cleany Shop products |
| `assets/images/ripple.webp` | Decoration: hero, auth, splash, sheets, feed |
| `assets/images/logo-mask.webp`, `logo-ink.webp`, `assets/icons/icon-64.png` | Logo, push toast icon |
| Native splash `#19130F` and `app/shell/splash.dart` | Start |
| `shop/presentation/widgets/product_art.dart` SVG still-lifes | Every Shop product without a photo (V-16) |
| Sample-only, never on the API path (could be dropped from the bundle): `svc-*.webp` (5), `mt-*.webp` (9), `co-*.webp` (6), `home-sofa.webp` | — |
| Store icon `store_assets/icon-1024.png`, `google_play/icon-512.png` | Stores |
