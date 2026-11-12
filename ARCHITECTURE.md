# Cleany Architecture

Read this before adding a feature or changing shared code. Cleany follows
the same architecture as Tam Elite: feature-first Clean Architecture with
MVVM and Riverpod.

```text
UI page/widget
  -> Riverpod ViewModel/provider
    -> domain UseCase
      -> domain Repository interface
        -> data Repository implementation
          -> RemoteDataSource -> DioClient -> API
```

The domain layer stays independent of Flutter, Dio, Hive and secure storage.
UI code never calls Dio, Hive or FlutterSecureStorage directly: infrastructure
is exposed through Riverpod providers (`app/providers/app_providers.dart`).

## Folders

```text
lib/
  main*.dart        one entry point per environment
  bootstrap.dart    shared startup: env file, Hive, Firebase, runApp
  app/              MaterialApp, router, app-wide providers
  core/             network, storage, theme, shared widgets, services, utils
  features/<name>/
    data/           datasources, models, repository implementations
    domain/         entities, repository interfaces, use cases
    presentation/   pages, widgets, providers, viewmodels
  l10n/             English and Arabic strings
assets/env/         API settings per environment
```

`core` must not import `features`. Features are added as the new design
arrives; the routes and stubs are in place for all of them.

## Running

```bash
flutter run -t lib/main_dev.dart       # or main_staging.dart / main_prod.dart
flutter analyze && flutter test
```

Flutter 3.50.0 (`.fvmrc`). After changing an `.arb` file: `flutter gen-l10n`.

## Networking

- Every call goes through `DioClient` (`core/network/dio_client.dart`); it only
  ever throws `AppException`. Repositories turn that into `ApiResult`.
- Paths live in `core/network/api_endpoints.dart`.
- Replies are `{success, status, message, data}`. Use `dioClient.unwrap` for
  one object, `unwrapPaged` for lists, `unwrapVoid` when there's no `data`.
- A 422 becomes `ValidationException` with `fieldErrors` from `errors`.
- Public calls pass `Options(extra: {'skipAuth': true})`.

### How Cleany differs from Tam Elite

| | Cleany |
|---|---|
| Sign-in token | A 15-minute access token and a single-use 7-day refresh token, both in secure storage. A 401 `TOKEN_EXPIRED` refreshes once and retries (`AuthInterceptor`); the session ends only when `/auth/refresh` answers 401, or a signed-in request answers 401 with another code. |
| Lists | `data: {items, total, page, pageSize, pages}` (the API's pages); `pagedFromJson` also reads a plain `data: [...]`. |
| Errors | POST/PATCH failures are HTTP 400; GET failures are HTTP 200 with `success: false` (`unwrap` throws with the `code`). Branch on `errorCode`, show the server's `message` (it is in the request's language). |
| Sign up | `auth/register` sends a code and creates nothing; `auth/register/verify` creates the account and signs in. Email **or** mobile in every auth body. |
| API spec | `docs/api/app-api.openapi.json`; base `API_BASE_URL` = `https://app-api.cleany.qa/api/v1`. `SAMPLE_DATA=true` keeps the in-memory sample repositories; features with no endpoint read `useApiProvider` to hide their entry points. |

## Riverpod

- A ViewModel is an `AsyncNotifier` with `AsyncActionMixin`: `runAction` handles
  loading, the error toast, and `onSuccess` / `onFailure`.
- Lists use `PaginationMixin` with `AppPaginatedSliver` / `AppPaginatedListView`.
  A list drawn in a `Column` (grouped rows, a tab inside a page) ends with
  `LoadMoreFooter`: it loads the next page when it comes within 400 px of the
  bottom of the scroll view, shows a spinner while that page loads, and shows
  Retry if it fails. State kept inside a bigger one (the inbox) uses
  `PageCursor`.
- On success, sign-in flips `authSessionProvider` and the router's redirect
  reacts: pages don't navigate after signing in.
- `session_reset_provider.dart` resets everything loaded when a session ends.
  Providers that belong to the app, not the member, go in its `_appProviders`.
- API content that depends on the language goes in `language_refresh_provider.dart`.

## UI kit

The design is the React prototype in `cleany-app-v1.7`; the rule is to copy it
exactly, for LTR and RTL. **CSS px are logical px**: never use `.w` / `.h` for a
design value. Import what you use from `lib/core/widgets/`; no Material
`Card`/`ElevatedButton`/`TextField`/`showModalBottomSheet` in feature code.

| Prototype | Flutter | File |
|---|---|---|
| `Screen`, `Scroll`, `NavBar`, `useScrolled`, `.large-title`, `.eyebrow`, `SecHead`, `.end-space` | `Screen`, `AppScroll`, `AppNavBar`, `ScrolledBuilder`, `LargeTitle`, `Eyebrow`, `SecHead`, `EndSpace` | `screen.dart` |
| `text-wrap: balance` (`.display .h1 .h2`) | `BalancedText` | `screen.dart` |
| `Button`, `IconButton`, `.link-btn` | `AppButton`, `AppIconButton`, `LinkButton` | `buttons.dart` |
| `Ic`, `Sparkle`, `Spinner`, `Logo`, `.gold-text` | `Ic`, `Sparkle`, `Spinner`, `Logo`, `GoldText` | `icons.dart` |
| `.card`, `.group`, `.group-label`, `Row`, `.divider`, `KV`, `.pad` | `AppCard`, `AppGroup`, `GroupLabel`, `AppRow`, `AppDivider`, `KV`, `Pad` | `surfaces.dart` |
| `StatusPill`, `PayPill`, `.pill`, `Money`, `AnimatedMoney`, `Chip`, `.chips`, `Seg` | same names (`AppPill`, `AppChip`, `ChipsRow`) | `pills.dart` |
| `Field`, `TextInput`, `PasswordInput`, `TextArea`, `FormError`, `Note`, shake | `Field`, `AppTextInput`, `PasswordInput`, `AppTextArea`, `FormError`, `Note`, `Shake` | `fields.dart` |
| `OtpInput` | `OtpInput` | `otp_input.dart` |
| `Toggle`, `RadioCard`, `Stepper`, `Stars`, `StarPick` | `AppToggle`, `RadioCard`, `AppStepper`, `Stars`, `StarPick` | `controls.dart` |
| `.bottom-bar`, `.bb-sum`, tab bar, `.badge` | `BottomBar`, `BottomBarSummary`, `AppTabBar`, `BadgeCount` | `bars.dart` |
| `Photo`, `.thumb`, `Avatar`, `Rating`, `Empty`, `CoMark`, `SvcVisual`, `Progress`, `.skeleton`, `fade-up` | same names, `Skeleton`, `FadeUp` | `media.dart` |
| `PhotoPicker`, `PhotoGrid` | same | `photo_picker.dart` |
| `ui.sheet`, `SheetHead`, `.sheet-body`, `ui.closeAll` | `showSheet`, `SheetHead`, `SheetBody`, `closeAllSheets`; `showConfirm` for yes/no | `sheets.dart` |
| `ui.toast`, `ui.banner` | `AppToast.show`, `AppBanner.show` (`ToastService` from a ViewModel) | `toast.dart` |
| `data-reveal`, `data-reveal-media` | `Reveal(index:)`, `RevealMedia` (first screen only) | `app/shell/reveal.dart` |

Screen shape, matching `.screen`:

```dart
ScrolledBuilder(
  builder: (context, scrolled) => Screen(
    children: [
      AppNavBar(title: l.title, scrolled: scrolled),
      AppScroll(children: [ /* sections */ const EndSpace(small: true) ]),
      BottomBar(children: [ /* BottomBarSummary, AppButton */ ]),
    ],
  ),
)
```

`AppScroll` is `Expanded`, so it goes directly in `Screen.children`. Tab roots
sit under the floating tab bar: end them with `EndSpace()`. `AppNavBar(over:
true)` must be a direct child of a `Stack`. `Screen(bar: StatusBarTone.hero)`
sets light status-bar icons over a dark header; `dark: true` implies them.

### Tokens and type

- Colours: `CustomColors.paper`, `ink2`, `goldInk`, `champ`, `champBtn`... named as
  the CSS variables. A colour only one screen's CSS has stays in that screen.
- `Radii`, `Shadows.sh1`, `Motion.ease` / `easeIo` / `spring` / `cssEase`,
  `kGutter`, `Gaps.y12` are in `core/theme/design_tokens.dart`.
- Type: `context.type.h1`, `.h2`, `.h3`, `.small`, `.tiny`, `.eyebrow`, `.body`,
  `.largeTitle`, `.rowTitle`, `.rowSub`, `.linkBtn`, `.groupLabel`,
  `.display(40)`. Anything else: `type.displayFont(size:, weight:, em:, height:)`
  or `type.bodyFont(...)` with the CSS numbers; a CSS rule with no `line-height`
  leaves `height` out and inherits the right one per language. `.app[dir=rtl]`
  values go through `context.isRtl`. `text-transform: uppercase` is
  `type.upper(text)`.
- Never `copyWith(fontSize:)` or `copyWith(fontWeight:)` on a built style (the
  variable-font axes go stale): use `.size(32)`, `.weight(650)`, `.em(-0.02)`.
- CSS painting: `core/theme/css_paint.dart`. `CssBox` is background + radius +
  `box-shadow`; `CssShadow` is one shadow (`CssShadow.line` for `inset 0 0 0 1px`),
  with blur and spread as written in the CSS. Do not use `BoxShadow` (its blur
  is a different sigma) or a `LinearGradient` for a CSS angle: use
  `CssLinearGradient(angle: 110, ...)` / `CssRadialGradient`. For `transparent`
  in a gradient use the next stop's colour at alpha 0, not black. Also there:
  `Glass` (`backdrop-filter`), `BlendLayer` (`mix-blend-mode`).
- Press feedback: `PressScale(scale: .., onTap: ..)`.

### Icons

`Ic(AppIcon.calCheck, size: 20, color: ..., flip: true)`: names are the
prototype's. Pass `flip` where it does (`Ic n="back" flip`). From data:
`AppIcon.fromName(svc.icon)`. Size and colour default to `IconTheme`.

### Strings and formatting

- Every customer string is in the ARBs: `context.l10n.ob1T` for `t('ob1_t')`,
  keys in lowerCamelCase (a Dart keyword gets `Label`: `continueLabel`).
  Parameters are positional in the order of the `@key` placeholders.
- A key built at runtime uses the prototype's name: `context.t('st_$status')`,
  `context.t('step_n', {'n': 1, 'total': 3})`.
- Adding a string (rare): both ARBs, `flutter gen-l10n`, and a line in
  `l10n/strings_lookup.dart` only if it's looked up at runtime.
- `core/utils/i18n.dart` is `lib/i18n.js`: `context.fmt.money(250)`, `.time`,
  `.date`, `.dateLong`, `.dayMonth`, `.hoursLabel`, `.cleanersLabel`... all in
  Qatar time with Western digits; `context.relDay`, `context.when`, `context.ago`;
  `fmt.l(bilingual)` for `L()`, with catalogue fields typed `Bilingual`;
  `iso(name)` to isolate typed text in a sentence.
- Use `Money(v)` for a price on its own, `fmt.money(v)` inside a string.

## Routes

- Paths are all in `app/router/app_routes.dart`; with parameters, `AppRoutes.bookingOf(id)`.
- Each feature owns `features/<name>/<name>_routes.dart`. Replace a stub page in
  place (same class, same constructor) and only touch your own routes file.
  `app_router.dart` needs no edit unless a new feature folder appears.
- A new page: a path in `AppRoutes`, then a `GoRoute` with
  `pageBuilder: (_, s) => AppPage(key: s.pageKey, child: MyPage(...))`.
- Navigate with the prototype's verbs (`app/router/app_page.dart`):
  `context.pushTo(path)`, `context.back()`, `context.replaceTo(path)` (`nav.replace`),
  `context.resetTo(path)` (`nav.reset`), `context.goTab(AppRoutes.shopTab)`,
  `context.popToPath(path)`. `AppPage` gives push-in, pop-out, edge swipe, RTL.
- Sign-in gate: a guest's action needing an account keeps the place, then opens the
  gate: `ref.read(pendingLinkProvider.notifier).keep(path)` and
  `context.pushTo('${AppRoutes.authGate}?reason=book')`. After signing in the
  router goes Home and pushes it. Leaving the gate calls `.take()` to drop it.
  Guest state is `guestSessionProvider`; sign-in flips `authSessionProvider`.

## Sample data and adding a feature

Until the backend exists the UI runs on sample data (`SAMPLE_DATA=true`,
`AppConfig.useSampleData`). Each feature:

```text
features/shop/
  domain/entities/, domain/repositories/shop_repository.dart   interface
  data/repositories/sample_shop_repository.dart                in memory
  data/repositories/shop_repository_impl.dart                  when the API exists
  presentation/providers/shop_providers.dart                   picks one
  presentation/pages/, widgets/, viewmodels/
  shop_routes.dart
```

```dart
final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => SampleShopRepository(),
);
```

Follow `features/auth/data/repositories/sample_auth_repository.dart`:

- Mirror the matching `server/*.js` and `data/*.js`: same rules, same data, same
  error codes. Return `ApiResult`.
- `await sampleDelay()` (`core/sample/sample_support.dart`) in every call.
- Fail with `sampleError('slot_taken')` or `sampleValidation({'phone': 'phone'})`.
  Their messages are string keys (`t:err_slot_taken`), worded in the member's
  language by `localizedAppMessage`, which toasts already use; field errors too:
  `localizedAppMessage(context, errors['phone']!.first)`.
- Keep sample state in one instance held by the provider; never reach into
  another feature's repository (depend on its interface via its provider).

Sample auth takes `noor@example.com` or `5512 3456`, password `cleany123`, and
the code `2580`.

## Comparing against the prototype

Screenshots at 390x844, DPR 2, the same state on both sides:

1. Prototype: `npm i playwright-core` in a scratch folder, launch system Chrome
   (`executablePath`) with `viewport {390, 844}`, `deviceScaleFactor: 2`,
   `isMobile: true`, `locale: 'ar'` for Arabic, and open
   `file:///Users/mac/Downloads/cleany-app-v1.7/app/index.html`. Headless Chrome
   windows can't go under 500px, hence the emulation. `getBoundingClientRect`
   and `getComputedStyle` give exact numbers to check.
2. Flutter: a temporary widget test that loads `assets/fonts/*` with `FontLoader`,
   sets `tester.view.physicalSize = Size(780, 1688)`, `devicePixelRatio = 2`,
   wraps the page in a `RepaintBoundary`, and writes `toImage(pixelRatio: 2)` to
   a PNG. `precacheImage` inside `tester.runAsync` first, or photos stay blank.
   Delete it afterwards. Or use the iPhone 17 simulator.

Compare side by side, in both languages. Then check motion on the simulator: a
widget test can't show it.
