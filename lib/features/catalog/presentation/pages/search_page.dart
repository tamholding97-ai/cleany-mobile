import 'dart:async';

import '../../../../app/providers/api_mode_provider.dart';

import 'package:flutter/material.dart';

import '../../../../core/widgets/load_failed.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/boot_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../shop/presentation/providers/shop_search_provider.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/dashboard_config.dart';
import '../../domain/entities/search_results.dart';
import '../../domain/services/catalog_search.dart';
import '../booking_start.dart';
import '../providers/catalog_providers.dart';
import '../widgets/category_grid.dart';
import '../widgets/company_widgets.dart';
import '../widgets/search_widgets.dart';
import '../widgets/catalog_paint.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `Search`.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  String _q = '';
  Timer? _focusTimer;

  @override
  void dispose() {
    _focusTimer?.cancel();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(String q) {
    _input.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    setState(() => _q = q);
  }

  void _save() {
    ref.read(catalogActivityProvider.notifier).searched(_q);
    // Against the API the server keeps Recent searches (and trending).
    final remote = ref.read(searchRemoteProvider);
    final q = _q.trim();
    if (remote == null || q.length < 2) return;
    unawaited(
      remote
          .record(q.length > 60 ? q.substring(0, 60) : q)
          .then((_) => ref.invalidate(searchHomeProvider))
          .catchError((Object _) {}),
    );
  }

  void _openService(SearchService x) {
    _save();
    if (x.cleany) {
      startBooking(context, category: x.category, types: [x.k]);
    } else {
      context.pushTo(AppRoutes.kitCategoryOf(x.category));
    }
  }

  void _openCat(String k) {
    _save();
    context.pushTo(AppRoutes.kitCategoryOf(k));
  }

  void _openCo(String id) {
    _save();
    context.pushTo(AppRoutes.companyOf(id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(searchFocusRequestProvider, (_, _) {
      _focusTimer?.cancel();
      _focusTimer = Timer(const Duration(milliseconds: 380), () {
        if (mounted) _focus.requestFocus();
      });
    });
    final l = context.l10n;
    final type = context.type;
    final config = ref.watch(dashboardConfigProvider).value;
    final shopOn = ref.watch(shopEnabledProvider);
    final server = ref.watch(searchHomeProvider).value;
    final recents = ref.watch(searchRemoteProvider) != null
        ? <String>[for (final r in server?.recent ?? const []) r.query]
        : ref.watch(catalogActivityProvider).searches;
    final catalogValue = ref.watch(catalogProvider);
    final catalog = catalogValue.value;
    final engine = ref.watch(catalogSearchProvider).value;
    final q = _q.trim();
    final typed = q.isNotEmpty;
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(back: false, title: l.searchT, scrolled: scrolled),
          AppScroll(
            onRefresh: () => pullRefresh(context, [
              catalogProvider.future,
              dashboardConfigProvider.future,
              searchHomeProvider.future,
            ]),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
                child: Text(l.searchT, style: type.largeTitle),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 0),
                child: AppTextInput(
                  controller: _input,
                  focusNode: _focus,
                  icon: AppIcon.search,
                  height: 52,
                  placeholder: shopOn ? l.searchPhShop : l.searchPh,
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.text,
                  onChanged: (v) => setState(() => _q = v),
                  onSubmitted: (_) {
                    _save();
                    _focus.unfocus();
                  },
                  trailing: _q.isEmpty
                      ? null
                      : AppIconButton(
                          icon: AppIcon.close,
                          label: l.searchClear,
                          variant: IconButtonVariant.soft,
                          size: 30,
                          iconSize: 15,
                          color: CustomColors.ink2,
                          onPressed: () {
                            _set('');
                            _focus.requestFocus();
                          },
                        ),
                ),
              ),
              if (catalog == null)
                loadingOr(failureOf([catalogValue]), const _BrowseSkeleton())
              else if (!typed)
                _Browse(
                  catalog: catalog,
                  config: config,
                  recents: recents,
                  popular: <String>{
                    ...?server?.trending,
                    ...?server?.popular,
                  }.take(8).toList(),
                  samplePopular: !ref.watch(useApiProvider),
                  onPick: _set,
                  onCat: _openCat,
                )
              else if (engine != null)
                _Results(
                  query: q,
                  results: engine.search(q),
                  catalog: catalog,
                  shopOn: shopOn,
                  onService: _openService,
                  onCat: _openCat,
                  onCompany: _openCo,
                  onSave: _save,
                ),
              const EndSpace(),
            ],
          ),
        ],
      ),
    );
  }
}

/// [_Browse] while the catalogue loads: the popular searches' chips,
/// then the category grid.
class _BrowseSkeleton extends StatelessWidget {
  const _BrowseSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(kGutter, 20, kGutter, 12),
          child: Skeleton(width: 110, height: 12, radius: 6),
        ),
        SkeletonChips(widths: [96, 120, 84, 132, 72]),
        Padding(
          padding: EdgeInsets.fromLTRB(kGutter, 26, kGutter, 12),
          child: Skeleton(width: 140, height: 12, radius: 6),
        ),
        SkeletonGrid(count: 6),
      ],
    ),
  );
}

class _Browse extends ConsumerWidget {
  const _Browse({
    required this.catalog,
    required this.config,
    required this.recents,
    this.popular = const [],
    this.samplePopular = false,
    required this.onPick,
    required this.onCat,
  });

  final Catalog catalog;
  final DashboardConfig? config;
  final List<String> recents;

  /// The server's trending and popular searches; empty: the app's own.
  final List<String> popular;

  /// The prototype's suggestions when there are none (sample mode only).
  final bool samplePopular;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onCat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ar = context.fmt.isAr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BkLabel(
                  l.searchRecent,
                  trail: LinkButton(
                    label: l.searchRecentClear,
                    fontSize: 13,
                    onPressed: () {
                      ref
                          .read(catalogActivityProvider.notifier)
                          .clearSearches();
                      final remote = ref.read(searchRemoteProvider);
                      if (remote == null) return;
                      unawaited(
                        remote
                            .clearRecent()
                            .then((_) => ref.invalidate(searchHomeProvider))
                            .catchError((Object _) {}),
                      );
                    },
                  ),
                ),
                ChipsRow(
                  children: [
                    for (final x in recents)
                      AppChip(
                        label: x,
                        icon: AppIcon.history,
                        onTap: () => onPick(x),
                      ),
                  ],
                ),
              ],
            ),
          ),
        // None from the server (offline, or none yet): no empty heading.
        if (popular.isNotEmpty || samplePopular)
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BkLabel(l.searchPopular),
                ChipsRow(
                  children: [
                    if (popular.isNotEmpty)
                      for (final x in popular)
                        AppChip(
                          label: x,
                          icon: AppIcon.pulse,
                          onTap: () => onPick(x),
                        )
                    else if (samplePopular)
                      for (final (en, arabic) in popularSearches)
                        AppChip(
                          label: ar ? arabic : en,
                          icon: AppIcon.pulse,
                          onTap: () => onPick(ar ? arabic : en),
                        ),
                  ],
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: kGutter),
                child: BkLabel(l.searchBrowse),
              ),
              CategoryGrid(
                catalog: catalog,
                keys: config?.visibleCategories ?? const [],
                onOpen: onCat,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({
    required this.query,
    required this.results,
    required this.catalog,
    required this.shopOn,
    required this.onService,
    required this.onCat,
    required this.onCompany,
    required this.onSave,
  });

  final String query;
  final SearchResults results;
  final Catalog catalog;
  final bool shopOn;
  final ValueChanged<SearchService> onService;
  final ValueChanged<String> onCat;
  final ValueChanged<String> onCompany;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = context.fmt;
    final hits = shopOn
        ? (ref.watch(shopSearchProvider(query)).value ?? const [])
        : const <ShopSearchHit>[];
    final products = hits.where((h) => !h.isCategory).toList();
    final shopCats = hits.where((h) => h.isCategory).toList();
    if (results.total + hits.length == 0) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(kGutter, 10, kGutter, 0),
        child: Empty(
          icon: AppIcon.search,
          title: l.searchNoneT(query),
          body: l.searchNoneB,
        ),
      );
    }
    Widget section(String label, Widget child) => Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [BkLabel(label), child],
      ),
    );
    Widget group(List<Widget> rows) => LineBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(Radii.lg)),
      shadows: Shadows.sh1,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const AppDivider(),
            rows[i],
          ],
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (results.services.isNotEmpty)
            section(
              l.searchServices,
              group([
                for (final x in results.services)
                  _serviceRow(context, x, l, fmt),
              ]),
            ),
          if (results.categories.isNotEmpty)
            section(
              l.searchCategories,
              group([
                for (final k in results.categories)
                  SrRow(
                    icon: catalog.lookOf(k)?.icon ?? 'sparkle',
                    tint: catalog.lookOf(k) == null
                        ? null
                        : Color(catalog.lookOf(k)!.tint),
                    title: fmt.l(catalog.kitCat(k)?.name),
                    sub: providersLine(context, catalog, k),
                    onOpen: () => onCat(k),
                  ),
              ]),
            ),
          if (results.companies.isNotEmpty)
            section(
              l.searchCompanies,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, id) in results.companies.indexed) ...[
                    if (i > 0) Gaps.y10,
                    CompanyRow(
                      company: catalog.companyById(id),
                      stats: catalog.statsOf(id),
                      onOpen: () => onCompany(id),
                    ),
                  ],
                ],
              ),
            ),
          if (products.isNotEmpty)
            section(
              l.searchProducts,
              group([
                for (final h in products)
                  SrRow(
                    icon: 'package',
                    title: h.name,
                    sub: h.subtitle,
                    onOpen: () {
                      onSave();
                      context.pushTo(AppRoutes.productOf(h.id));
                    },
                  ),
              ]),
            ),
          if (shopCats.isNotEmpty)
            section(
              l.searchShopCats,
              group([
                for (final h in shopCats)
                  SrRow(
                    icon: 'store',
                    title: h.name,
                    sub: h.subtitle,
                    onOpen: () {
                      onSave();
                      context.pushTo(AppRoutes.shopCategoryOf(h.id));
                    },
                  ),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _serviceRow(
    BuildContext context,
    SearchService x,
    dynamic l,
    Fmt fmt,
  ) {
    final ty = catalog.typeOf(x.k)!;
    final rate = x.cleany ? catalog.typeRate('cleany', x.k) : null;
    final String how = x.cleany
        ? (rate != null ? l.bfRate(fmt.money(rate)) : l.bfByQuote)
        : l.searchByPartners(x.partners.length);
    final look = catalog.lookOf(x.category);
    return SrRow(
      icon: catalog.typeIcon(x.k),
      tint: look == null ? null : Color(look.tint),
      title: fmt.l(ty.type.name),
      sub: '${fmt.l(ty.cat.name)} · $how',
      onOpen: () => onService(x),
    );
  }
}
