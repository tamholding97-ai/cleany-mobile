import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/offline_recovery.dart';
import '../../../../app/providers/boot_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/shell/reveal.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/domain/entities/dashboard_config.dart';
import '../../../catalog/presentation/booking_start.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/catalog_paint.dart';
import '../../../catalog/presentation/widgets/catalog_skeletons.dart';
import '../../../catalog/presentation/widgets/category_grid.dart';
import '../../../catalog/presentation/widgets/company_widgets.dart';
import '../../../shop/presentation/widgets/shop_banner.dart';
import '../../../support/presentation/widgets/contact_sheet.dart';
import '../providers/home_seams.dart';
import '../providers/next_free_times_controller.dart';
import '../widgets/home_hero.dart';
import '../../../catalog/presentation/widgets/negative_top_margin.dart';
import '../../../bookings/presentation/widgets/home_prompts.dart';
import '../widgets/service_show.dart';
import '../widgets/upcoming_card.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../app/providers/refresh_actions.dart';
import '../../../updates/presentation/providers/inbox_providers.dart';

/// The prototype's `Home`.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Timer? _clock, _popup;
  DateTime _now = DateTime.now();
  GoRouter? _router;
  bool _isTop = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncTop());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (!identical(router, _router)) {
      _router?.routerDelegate.removeListener(_syncTop);
      router?.routerDelegate.addListener(_syncTop);
      _router = router;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _popup?.cancel();
    _router?.routerDelegate.removeListener(_syncTop);
    super.dispose();
  }

  bool get _top {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    return path == AppRoutes.homeTab && !_boot;
  }

  bool get _boot => ref.read(bootProvider) == BootPhase.splash;

  /// The pop-up runs when Home is the top screen (`useEffect` on `isTop`).
  void _syncTop() {
    if (!mounted) return;
    final top = _top;
    if (top == _isTop) return;
    _isTop = top;
    _popup?.cancel();
    if (!top) return;
    _popup = Timer(const Duration(milliseconds: 1100), _tryPopup);
  }

  /// Not over the splash: once the app is revealed (tried again until).
  void _tryPopup() {
    if (!mounted || !_isTop) return;
    if (ref.read(bootProvider) != BootPhase.done) {
      _popup = Timer(const Duration(milliseconds: 500), _tryPopup);
      return;
    }
    ref.read(nextFreeTimesControllerProvider).maybeShow(context);
  }

  String _greeting() {
    final h = Fmt.qatar(_now).hour;
    final l = context.l10n;
    if (h >= 5 && h < 12) return l.goodMorning;
    if (h >= 12 && h < 17) return l.goodAfternoon;
    return l.goodEvening;
  }

  void _openSearch() {
    ref.read(searchFocusRequestProvider.notifier).request();
    context.goTab(AppRoutes.searchTab);
  }

  void _openContact() => showContactSheet(context);

  void _signIn() => context.pushTo('${AppRoutes.authGate}?reason=profile');

  void _openAddressPicker() {
    showSheet<void>(
      context,
      label: context.l10n.yourAddresses,
      builder: (context, close) => Consumer(
        builder: (context, ref, _) {
          final l = context.l10n;
          final list = ref.watch(homeAddressesProvider);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHead(title: l.yourAddresses, onClose: () => close()),
              SheetBody(
                gap: 8,
                children: [
                  for (final (i, a) in list.indexed)
                    RadioCard(
                      on: i == 0,
                      icon: a.propertyType == 'villa'
                          ? AppIcon.villa
                          : a.propertyType == 'office'
                          ? AppIcon.office
                          : AppIcon.apartment,
                      title: a.label,
                      sub: a.line,
                      onTap: () {
                        ref.read(homeAddressesProvider.notifier).select(a.id);
                        close();
                        AppToast.show(l.addressSelected);
                      },
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppChip(
                        label: l.addAddress,
                        icon: AppIcon.plus,
                        add: true,
                        onTap: () {
                          close();
                          this.context.pushTo(AppRoutes.addressForm);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(bootProvider, (_, _) => _syncTop());
    final user = ref.watch(currentUserProvider).value;
    final signedIn = user != null;
    final name = user?.name ?? '';
    final firstName = name.isEmpty ? '' : name.split(' ').first;
    final next = ref.watch(upcomingVisitProvider);
    final addresses = ref.watch(homeAddressesProvider);
    final unread = ref.watch(homeUnreadProvider);
    final catalogValue = ref.watch(catalogProvider);
    final configValue = ref.watch(dashboardConfigProvider);
    final catalog = catalogValue.value;
    final config = configValue.value;
    final shop = config?.shop ?? const ShopConfig();
    final shopEnabled = shop.enabled && ref.watch(shopEnabledProvider);
    final showBanner = shopEnabled && shop.homeBanner;
    final hasBookings = ref.watch(hasBookingsProvider);
    final l = context.l10n;
    // Light status icons over the dark hero; dark ones on paper once the
    // hero has scrolled away, or the clock vanishes.
    return ScrolledBuilder(
      threshold: 420,
      builder: (context, pastHero) => Screen(
        bar: pastHero ? StatusBarTone.light : StatusBarTone.hero,
        children: [
          AppScroll(
            onRefresh: () => pullRefresh(
              context,
              [
                catalogProvider.future,
                dashboardConfigProvider.future,
                inboxStoreProvider.future,
              ],
              also: [
                () => refreshBookings(context),
                () => refreshAddresses(context),
              ],
            ),
            children: [
              HomeHero(
                signedIn: signedIn,
                known:
                    ref.watch(visitorKnownProvider) &&
                    !(signedIn &&
                        ref.watch(bookingAddressesProvider).isLoading),
                address: addresses.isEmpty ? null : addresses.first,
                firstName: firstName,
                greeting: _greeting(),
                unread: unread,
                shopOn: shopEnabled,
                onNotifications: () => context.pushTo(AppRoutes.notifications),
                onContact: _openContact,
                onAddress: _openAddressPicker,
                onSignIn: _signIn,
                onSearch: _openSearch,
              ),
              if (next != null && catalog != null)
                NegativeTopMargin(
                  margin: 42,
                  child: Reveal(
                    index: 5,
                    child: Pad(
                      child: UpcomingCard(
                        visit: next,
                        catalog: catalog,
                        onOpen: () =>
                            context.pushTo(AppRoutes.bookingOf(next.id)),
                      ),
                    ),
                  ),
                ),
              if (showBanner)
                Padding(
                  padding: EdgeInsets.only(top: next == null ? 18 : 16),
                  child: Reveal(
                    index: 6,
                    child: const Pad(child: ShopBanner()),
                  ),
                ),
              if (catalog != null) ...[
                Padding(
                  padding: EdgeInsets.only(
                    top: next == null && !showBanner ? 30 : 26,
                  ),
                  child: Reveal(
                    index: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SecHead(
                          eyebrow: l.showE,
                          title: l.showT,
                          action: l.seeAll,
                          onAction: () => context.pushTo(AppRoutes.categories),
                        ),
                        ServiceShow(
                          slides: _slides(catalog),
                          onOpen: (x) => x.isCleaning
                              ? context.pushTo(AppRoutes.serviceOf(x.id))
                              : startQuoteBooking(context, x.id),
                        ),
                      ],
                    ),
                  ),
                ),
                if (config == null && configValue.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 28),
                    child: SkeletonArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [SkeletonSecHead(), SkeletonGrid(count: 6)],
                      ),
                    ),
                  )
                else if (config != null && config.visibleCategories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Reveal(
                      index: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SecHead(eyebrow: l.catsE, title: l.catsT),
                          CategoryGrid(
                            catalog: catalog,
                            keys: config.visibleCategories,
                            onOpen: (k) =>
                                context.pushTo(AppRoutes.kitCategoryOf(k)),
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: Reveal(
                    index: 9,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SecHead(
                          eyebrow: l.featuredE,
                          title: l.featuredT,
                          action: l.seeAll,
                          onAction: () => context.pushTo(AppRoutes.companies),
                        ),
                        _CompanyRail(catalog: catalog),
                      ],
                    ),
                  ),
                ),
              ],
              // Offline at start: the shared error with Retry, not an
              // empty Home (QA).
              if (catalog == null &&
                  !catalogValue.isLoading &&
                  catalogValue.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: AppError(
                    error: catalogValue.error,
                    onRetry: () => retryFailed(
                      ProviderScope.containerOf(context, listen: false),
                    ),
                  ),
                ),
              if (catalog == null && catalogValue.isLoading)
                Padding(
                  padding: EdgeInsets.only(
                    top: next == null && !showBanner ? 30 : 26,
                  ),
                  child: const _HomeSkeleton(),
                ),
              if (signedIn) const HomeRatePrompt(),
              // The server's first-booking offer only.
              if (!hasBookings && (catalog?.policy.firstBookingPct ?? 0) > 0)
                Pad(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: _PromoCard(
                      pct: catalog!.policy.firstBookingPct!,
                      // The offer's own first category (the server's).
                      onBook: () => startBooking(
                        context,
                        category: catalog.policy.firstBookingCategories
                            .where((k) => catalog.kitCat(k) != null)
                            .firstOrNull,
                      ),
                    ),
                  ),
                ),
              if (signedIn) const HomeBookAgain(),
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 34, kGutter, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Sparkle(size: 14),
                    Gaps.x8,
                    Flexible(
                      child: Text(
                        l.companyLine,
                        textAlign: TextAlign.center,
                        style: context.type.bodyFont(
                          size: 11.5,
                          color: CustomColors.ink4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const EndSpace(),
            ],
          ),
        ],
      ),
    );
  }

  List<ShowSlide> _slides(Catalog catalog) => [
    for (final s in catalog.homeServices)
      ShowSlide(
        isCleaning: true,
        id: s.id,
        name: s.name,
        img: s.img,
        pos: s.pos,
        rate: catalog.fromRate(s.id),
      ),
    for (final m in catalog.maintenance)
      if (m.img != null && m.img!.isNotEmpty)
        ShowSlide(
          isCleaning: false,
          id: m.id,
          name: m.name,
          img: m.img!,
          pos: m.pos,
        ),
  ];
}

/// The catalogue's sections while it loads: the slideshow, the
/// categories and the featured companies.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonSecHead(),
        SkeletonShow(),
        SizedBox(height: 28),
        SkeletonSecHead(),
        SkeletonGrid(count: 6),
        SizedBox(height: 30),
        SkeletonSecHead(),
        SkeletonCompanyRail(),
      ],
    ),
  );
}

class _CompanyRail extends StatelessWidget {
  const _CompanyRail({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final list = catalog.shownPartners;
    // Room for the cards' shadow, never clipped: a cut shadow left grey
    // wedges in the rounded top corners (owner, 19 Nov).
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 18),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, p) in list.indexed) ...[
              if (i > 0) Gaps.x12,
              CompanyCard(
                company: p,
                stats: catalog.statsOf(p.id),
                delayMs: i * 60,
                onOpen: () => context.pushTo(AppRoutes.companyOf(p.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.pct, required this.onBook});

  final int pct;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final rtl = context.isRtl;
    return CssBox(
      color: CustomColors.night,
      radius: BorderRadius.circular(26),
      clip: true,
      child: Stack(
        children: [
          const Positioned.fill(child: CoTex(opacity: 0.38)),
          const PositionedDirectional(
            top: -8,
            end: -6,
            child: _FloatingSpark(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(l.promoFirstE, onDark: true),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
                    child: Text(
                      l.promoFirstT(pct),
                      style: type.displayFont(
                        size: rtl ? 23 : 26,
                        weight: 700,
                        em: rtl ? 0 : -0.025,
                        height: rtl ? 1.35 : 1.1,
                        color: CustomColors.nightFg,
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    l.promoFirstB,
                    style: type.bodyFont(
                      size: 14,
                      color: CustomColors.nightFg2,
                    ),
                  ),
                ),
                Gaps.y16,
                AppButton(
                  label: l.bookNow,
                  size: ButtonSize.sm,
                  iconEnd: AppIcon.arrow,
                  onPressed: onBook,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingSpark extends StatefulWidget {
  const _FloatingSpark();

  @override
  State<_FloatingSpark> createState() => _FloatingSparkState();
}

class _FloatingSparkState extends State<_FloatingSpark>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      final t = _c.value;
      final p = Curves.easeInOut.transform(t < 0.5 ? t * 2 : 2 - t * 2);
      return Transform.translate(
        offset: Offset(0, 6 * p),
        child: Transform.rotate(
          angle: 10 * p * 3.14159265358979 / 180,
          child: child,
        ),
      );
    },
    child: const Sparkle(size: 64),
  );
}
