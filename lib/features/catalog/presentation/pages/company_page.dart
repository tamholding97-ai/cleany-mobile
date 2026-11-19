import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/kit_entities.dart';
import '../booking_start.dart';
import '../providers/catalog_providers.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/catalog_paint.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/company_widgets.dart';
import '../widgets/negative_top_margin.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `Company` (/companies/:id).
class CompanyPage extends StatefulWidget {
  const CompanyPage({super.key, required this.id, this.tab});

  final String id;
  final String? tab;

  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  late String _tab = widget.tab ?? 'services';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: (context) =>
          CatalogSkeletons.hero(MediaQuery.paddingOf(context).top + 178),
      builder: (context, catalog) {
        final fmt = context.fmt;
        final p = catalog.companyById(widget.id);
        final st = catalog.statsOf(p.id);
        final listed = catalog.listingOf(p.id);
        final max = listed?.maxServices ?? 0;
        final allowed = max > 0
            ? catalog.coTypes(p.id).take(max).toSet()
            : null;
        final cats = catalog
            .coCats(p.id)
            .where(
              (c) =>
                  allowed == null || c.types.any((x) => allowed.contains(x.k)),
            )
            .toList();
        final from = p.fromRate;
        void book(String? category) =>
            startBooking(context, providerId: p.id, category: category);
        return ScrolledBuilder(
          threshold: 150,
          builder: (context, scrolled) => Screen(
            bar: scrolled ? StatusBarTone.light : StatusBarTone.hero,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppScroll(
                      onRefresh: () =>
                          pullRefresh(context, [catalogProvider.future]),
                      children: [
                        _CoHero(company: p),
                        _CoHead(
                          catalog: catalog,
                          company: p,
                          stats: st,
                          listed: listed,
                        ),
                        // No ratings or jobs yet (the API has none so far).
                        if (st.reviews > 0 || st.jobs > 0)
                          Pad(
                            child: _CoStats(company: p, stats: st),
                          ),
                        if (p.promo != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              kGutter,
                              14,
                              kGutter,
                              0,
                            ),
                            child: _CoOffer(catalog: catalog, company: p),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            20,
                            kGutter,
                            0,
                          ),
                          child: Seg<String>(
                            value: _tab,
                            onChanged: (v) => setState(() => _tab = v),
                            options: [
                              SegOption(value: 'services', label: l.coServices),
                              if (st.reviews > 0)
                                SegOption(value: 'reviews', label: l.coReviews),
                              SegOption(value: 'about', label: l.coAbout),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            16,
                            kGutter,
                            0,
                          ),
                          child: FadeUp(
                            key: ValueKey(_tab),
                            duration: const Duration(milliseconds: 450),
                            child: switch (_tab) {
                              'reviews' => _ReviewsTab(company: p, stats: st),
                              'about' => _AboutTab(
                                catalog: catalog,
                                company: p,
                              ),
                              _ => _ServicesTab(
                                catalog: catalog,
                                company: p,
                                listed: listed,
                                allowed: allowed,
                                cats: cats,
                                onBook: book,
                              ),
                            },
                          ),
                        ),
                        Gaps.y24,
                      ],
                    ),
                    BottomBar(
                      children: [
                        BottomBarSummary(
                          label: from != null ? l.fromLabel : l.coQuoteOnly,
                          value: from != null
                              ? l.rateShort(fmt.money(from))
                              : (inspectionLabel(
                                      context,
                                      catalogSiteVisitFee(context),
                                    ) ??
                                    l.freeInspection),
                        ),
                        AppButton(
                          label: l.book,
                          iconEnd: AppIcon.arrow,
                          onPressed: cats.isEmpty
                              ? null
                              : () => book(
                                  cats.length == 1 ? cats.first.k : null,
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
                AppNavBar(
                  over: true,
                  glass: true,
                  title: fmt.l(p.name),
                  scrolled: scrolled,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CoHero extends StatelessWidget {
  const _CoHero({required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final sat = MediaQuery.paddingOf(context).top;
    final p = company;
    final c1 = Color(p.color);
    return SizedBox(
      height: sat + 178,
      child: CssBox(
        gradient: CssLinearGradient(
          angle: 140,
          colors: [c1, Color(p.color2)],
          stops: const [0, 1],
        ),
        clip: true,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            if (p.hasCover)
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.12, end: 1),
                  duration: const Duration(milliseconds: 1600),
                  curve: Motion.ease,
                  builder: (context, s, child) =>
                      Transform.scale(scale: s, child: child),
                  child: coCoverImage(p),
                ),
              )
            else
              CoCover(
                company: p,
                glyph: PositionedDirectional(
                  bottom: -70,
                  end: -36,
                  child: coGlyph(p, 270, const Color(0x24FFFFFF)),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: CssLinearGradient(
                  angle: 180,
                  colors: [
                    Color(0x990F0B08),
                    Color(0x240F0B08),
                    Color(0x000F0B08),
                  ],
                  stops: [0, 0.38, 0.56],
                ),
              ),
            ),
            if (p.hasCover)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: CssLinearGradient(
                    angle: 0,
                    colors: [cssAlpha(c1, 62), c1.withValues(alpha: 0)],
                    stops: const [0, 0.46],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoHead extends StatelessWidget {
  const _CoHead({
    required this.catalog,
    required this.company,
    required this.stats,
    required this.listed,
  });

  final Catalog catalog;
  final Company company;
  final CompanyStats stats;
  final CompanyListing? listed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final p = company;
    return NegativeTopMargin(
      margin: 38,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CssBox(
              width: 76,
              height: 76,
              radius: BorderRadius.circular(76 * 0.3),
              shadows: const [
                CssShadow(spread: 4, color: CustomColors.paper),
                CssShadow(
                  y: 12,
                  blur: 26,
                  spread: -12,
                  color: Color(0x8C17120E),
                ),
              ],
              child: coMarkOf(p, 76),
            ),
            Gaps.y12,
            BalancedText(fmt.l(p.name), style: type.h1),
            if (listed?.featured == true)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _FeaturedPill(label: l.coFeatured),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                fmt.l(p.tagline),
                style: type.body.copyWith(color: CustomColors.ink2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 14,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // No reviews yet: no empty rating (it left a gap before
                  // "In Qatar since", QA r2).
                  if (stats.reviews > 0)
                    Rating(value: stats.rating, count: stats.reviews),
                  Text(
                    p.since != 0 ? '${l.coSince} ${p.since}' : l.coGroup,
                    style: type.small.copyWith(color: CustomColors.ink3),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in p.badges)
                    if (catalog.badges[k] case final badge?)
                      _CoBadge(k: k, badge: badge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedPill extends StatelessWidget {
  const _FeaturedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => CssBox(
    height: 26,
    color: CustomColors.goldSoft,
    radius: BorderRadius.circular(Radii.pill),
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Ic(AppIcon.crown, size: 14, color: CustomColors.goldInk),
        Gaps.x6,
        Text(
          label,
          style: context.type.bodyFont(
            size: 12.5,
            weight: 600,
            height: context.type.baseHeight,
            color: CustomColors.goldInk,
          ),
        ),
      ],
    ),
  );
}

class _CoBadge extends StatelessWidget {
  const _CoBadge({required this.k, required this.badge});

  final String k;
  final CompanyBadge badge;

  @override
  Widget build(BuildContext context) {
    final inhouse = k == 'inhouse';
    final fg = inhouse ? CustomColors.goldInk : CustomColors.ink2;
    return CssBox(
      height: 27,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: inhouse ? CustomColors.goldSoft : CustomColors.card,
      radius: BorderRadius.circular(Radii.pill),
      shadows: [
        CssShadow.line(inhouse ? CustomColors.goldLine : CustomColors.line2),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          badge.icon == 'sparkle'
              ? const Sparkle(size: 12)
              : Ic(
                  appIconOf(badge.icon),
                  size: 14,
                  color: k == 'eco' ? CustomColors.ok : CustomColors.goldInk,
                ),
          const SizedBox(width: 5),
          Text(
            context.fmt.l(badge.label),
            style: context.type.bodyFont(
              size: 12,
              weight: 600,
              height: context.type.baseHeight,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoStats extends StatelessWidget {
  const _CoStats({required this.company, required this.stats});

  final Company company;
  final CompanyStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final jobs = stats.jobs.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    // Only what there is a number for (the API has no jobs or response
    // times yet).
    final items = [
      if (stats.reviews > 0) (stats.rating.toStringAsFixed(1), l.coRating),
      if (stats.jobs > 0) ('$jobs+', l.coJobs),
      if (company.response > 0) (l.coConfirmsV(company.response), l.coConfirms),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(20),
        shadows: Shadows.sh1,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (v, k)) in items.indexed)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : const BorderDirectional(
                              start: BorderSide(color: CustomColors.line),
                            ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          v,
                          maxLines: 1,
                          softWrap: false,
                          style: type.displayFont(
                            size: 18,
                            weight: 650,
                            tabular: true,
                            height: type.baseHeight,
                            color: CustomColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          k,
                          textAlign: TextAlign.center,
                          style: type.bodyFont(
                            size: 11.5,
                            color: CustomColors.ink3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoOffer extends StatelessWidget {
  const _CoOffer({required this.catalog, required this.company});

  final Catalog catalog;
  final Company company;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final promo = company.promo!;
    return CssBox(
      color: CustomColors.goldSoft,
      radius: BorderRadius.circular(16),
      shadows: const [CssShadow.line(CustomColors.goldLine)],
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        children: [
          const Ic(AppIcon.tag, size: 18, color: CustomColors.goldInk),
          Gaps.x10,
          Expanded(
            child: Text(
              l.coOffer(
                promo.pct,
                catalog
                    .promoTypes(company.id)
                    .map((k) => fmt.l(catalog.typeOf(k)!.type.name))
                    .join(l.listSep),
              ),
              style: context.type.bodyFont(
                size: 14,
                weight: 600,
                color: CustomColors.goldInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicesTab extends StatelessWidget {
  const _ServicesTab({
    required this.catalog,
    required this.company,
    required this.listed,
    required this.allowed,
    required this.cats,
    required this.onBook,
  });

  final Catalog catalog;
  final Company company;
  final CompanyListing? listed;
  final Set<String>? allowed;
  final List<KitCategory> cats;
  final ValueChanged<String?> onBook;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (listed == null)
          Note(icon: AppIcon.pause, text: l.coNotListed)
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              l.coCatHint,
              style: type.small.copyWith(color: CustomColors.ink3),
            ),
          ),
          for (final c in cats) ...[
            Gaps.y10,
            _CatOffer(
              catalog: catalog,
              company: company,
              category: c,
              allowed: allowed,
              onTap: () => onBook(c.k),
            ),
          ],
        ],
      ],
    );
  }
}

class _CatOffer extends StatelessWidget {
  const _CatOffer({
    required this.catalog,
    required this.company,
    required this.category,
    required this.allowed,
    required this.onTap,
  });

  final Catalog catalog;
  final Company company;
  final KitCategory category;
  final Set<String>? allowed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final c = category;
    final offered = allowed ?? catalog.coTypes(company.id).toSet();
    final types = c.types.where((x) => offered.contains(x.k)).toList();
    final from = c.family == 'cleaning'
        ? catalog.catFrom(c.k, company.id)
        : null;
    final promoT = catalog.promoTypes(company.id);
    final promo =
        company.promo != null && types.any((x) => promoT.contains(x.k))
        ? company.promo!.pct
        : 0;
    final look = catalog.lookOf(c.k);
    final tint = look == null ? const Color(0xFFB38446) : Color(look.tint);
    return PressScaleArea(
      onTap: onTap,
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(20),
        shadows: Shadows.sh1,
        padding: const EdgeInsets.all(12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CssBox(
                width: 54,
                height: 54,
                radius: BorderRadius.circular(15),
                color: cssMix(tint, 12, CustomColors.card),
                alignment: Alignment.center,
                child: Ic(appIconOf(look?.icon), size: 24, color: tint),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fmt.l(c.name), style: type.rowTitle),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        types.map((x) => fmt.l(x.name)).join(l.listSep),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.rowSub,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        from != null
                            ? l.bfRateFrom(fmt.money(from))
                            : c.family == 'cleaning'
                            ? l.bfByQuote
                            : quoteFlowText(context, l.bfQuoteFree),
                        style: type.bodyFont(
                          size: 12.5,
                          weight: 650,
                          color: CustomColors.goldInk,
                        ),
                      ),
                    ),
                    if (promo > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: CssBox(
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          color: CustomColors.goldSoft,
                          radius: BorderRadius.circular(Radii.pill),
                          child: Text(
                            l.coOfferCat(promo),
                            style: type.bodyFont(
                              size: 11.5,
                              weight: 650,
                              height: 22 / 11.5,
                              color: CustomColors.goldInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Gaps.x12,
              const Center(
                child: Ic(
                  AppIcon.chev,
                  size: 16,
                  color: CustomColors.ink4,
                  flip: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewsTab extends ConsumerWidget {
  const _ReviewsTab({required this.company, required this.stats});

  final Company company;
  final CompanyStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final async = ref.watch(companyReviewsProvider(company.id));
    final page = async.value;
    final reviews = page?.items ?? const <CompanyReview>[];
    final loading = async.isLoading && !async.hasValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LineBox(
          color: CustomColors.card,
          radius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            children: [
              Text(
                stats.rating.toStringAsFixed(1),
                style: type.displayFont(
                  size: 42,
                  weight: 700,
                  em: -0.03,
                  height: 1,
                  tabular: true,
                  color: CustomColors.ink,
                ),
              ),
              Gaps.x16,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stars(value: stats.rating.round(), size: 17),
                  Gaps.y4,
                  Text(
                    l.coRatingBased(
                      stats.reviews.toString().replaceAllMapped(
                        RegExp(r'\B(?=(\d{3})+$)'),
                        (_) => ',',
                      ),
                    ),
                    style: type.tiny.copyWith(color: CustomColors.ink3),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (loading)
          for (var i = 0; i < 3; i++) ...[
            Gaps.y12,
            const SkeletonArea(
              child: SkeletonCard(
                leading: 34,
                leadingRadius: 17,
                lines: 3,
                radius: 18,
                padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              ),
            ),
          ]
        else ...[
          for (final r in reviews) ...[Gaps.y12, _ReviewItem(review: r)],
          if (page != null && reviews.isNotEmpty)
            LoadMoreFooter.of(
              page,
              onLoadMore: () => ref
                  .read(companyReviewsProvider(company.id).notifier)
                  .loadMore(),
            ),
        ],
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({required this.review});

  final CompanyReview review;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final r = review;
    final name = fmt.l(r.name);
    // A review's own words, as one run: an English review keeps its
    // full stop at its end in Arabic (QA B #16).
    final text = iso(fmt.l(r.text));
    return LineBox(
      color: CustomColors.card,
      radius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    CssBox(
                      width: 34,
                      height: 34,
                      radius: BorderRadius.circular(17),
                      color: CustomColors.paper3,
                      alignment: Alignment.center,
                      child: Text(
                        name.isEmpty ? '' : name.characters.first,
                        style: type.bodyFont(
                          size: 14,
                          weight: 700,
                          height: 1,
                          color: CustomColors.ink2,
                        ),
                      ),
                    ),
                    Gaps.x8,
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: name,
                              children: [
                                if (r.own)
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: _OwnBadge(label: l.coYourReview),
                                  ),
                              ],
                            ),
                            style: type.body.weight(600),
                          ),
                          Text(
                            context.ago(r.at),
                            style: type.tiny.copyWith(color: CustomColors.ink3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Stars(value: r.rating, size: 13),
            ],
          ),
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                text,
                style: type.small.copyWith(color: CustomColors.ink2),
              ),
            ),
        ],
      ),
    );
  }
}

class _OwnBadge extends StatelessWidget {
  const _OwnBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8),
    child: CssBox(
      color: CustomColors.goldSoft,
      radius: BorderRadius.circular(Radii.pill),
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 7),
      child: Text(
        label,
        style: context.type.bodyFont(
          size: 11,
          weight: 650,
          height: context.type.baseHeight,
          color: CustomColors.goldInk,
        ),
      ),
    ),
  );
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.catalog, required this.company});

  final Catalog catalog;
  final Company company;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final p = company;
    final policy = catalog.policy;
    final apiMode = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(useApiProvider);
    final inhouse = p.badges.contains('inhouse');
    final hours = p.hoursLabel.isNotEmpty
        ? twelveHourText(fmt, p.hoursLabel)
        : Catalog.isCleany(p.id)
        ? serviceHoursText(fmt, catalog.hours)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fmt.l(p.about).isNotEmpty) ...[
          Text(
            fmt.l(p.about),
            style: type.body.copyWith(color: CustomColors.ink2),
          ),
          Gaps.y16,
        ],
        AppGroup(
          children: [
            // The company's own badges (the API's names); the sample's
            // wording in sample mode.
            if (apiMode)
              for (final k in p.badges)
                if (catalog.badges[k] case final b?)
                  AppRow(
                    icon: AppIcon.sealFill,
                    iconTone: IconTone.gold,
                    title: fmt.l(b.label),
                    child: null,
                  ),
            if (!apiMode)
              AppRow(
                icon: inhouse ? null : AppIcon.sealFill,
                iconTone: IconTone.gold,
                title: inhouse && catalog.badges['inhouse'] != null
                    ? fmt.l(catalog.badges['inhouse']!.label)
                    : l.coCheckedT,
                sub: inhouse ? l.coInhouseB : l.coCheckedB,
                child: null,
              ),
            AppRow(
              icon: AppIcon.calSlash,
              title: l.coChangesT,
              // api_rem C39/C71: the hours and the fee only when the
              // server has them; the booking's own policy has the exact
              // ones.
              sub: Catalog.isCleany(p.id)
                  ? policy.rescheduleMinHours != null
                        ? l.coChangesCleany(policy.rescheduleMinHours!)
                        : l.coChangesCleanyNoHours
                  : policy.rescheduleMinHours != null &&
                        policy.freeCancelHours != null &&
                        policy.lateCancelFeePct != null
                  ? l.coChangesPartner(
                      policy.rescheduleMinHours!,
                      policy.freeCancelHours!,
                      policy.lateCancelFeePct!,
                    )
                  : l.coChangesPartnerNoHours,
            ),
            // The company's own hours and areas (the API's; Cleany's
            // hours are the booking hours); none: not shown.
            if (hours != null || !apiMode)
              AppRow(
                icon: AppIcon.clock,
                title: l.coHours,
                sub: hours ?? l.coHoursV,
              ),
            if (p.areas.isNotEmpty || !apiMode)
              AppRow(
                icon: AppIcon.map,
                title: l.coAreas,
                sub: p.areas.isNotEmpty
                    ? p.areas.join(context.isRtl ? '، ' : ', ')
                    : l.coAreasV,
              ),
            if (fmt.l(p.languages).isNotEmpty)
              AppRow(
                icon: AppIcon.translate,
                title: l.coLanguages,
                sub: fmt.l(p.languages),
              ),
          ],
        ),
      ],
    );
  }
}

/// `:active { transform: scale(.985) }` without a haptic, for a row in a
/// list.
class PressScaleArea extends StatelessWidget {
  const PressScaleArea({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: child,
  );
}

/// Service hours by weekday (the API's `booking.hours`) as one line, the
/// days with the same hours together, Saturday first:
/// `Sat – Thu 8:00 AM – 8:00 PM · Fri 1:00 PM – 8:00 PM`. Null when there
/// are none.
String? serviceHoursText(Fmt fmt, KitHours hours) {
  const order = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];
  // 14 Nov 2026 is a Saturday; noon in Qatar.
  DateTime day(int i) => DateTime.utc(2026, 11, 14 + i, 9);
  String? clock(String hm) {
    final parts = hm.split(':');
    final h = int.tryParse(parts.first);
    final m = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (h == null || m == null) return null;
    return fmt.time(
      DateTime.utc(2026, 1, 1, h, m).subtract(const Duration(hours: 3)),
    );
  }

  String? range(List<String>? r) {
    if (r == null || r.length < 2) return null;
    final a = clock(r[0]), b = clock(r[1]);
    return a == null || b == null ? null : '$a – $b';
  }

  final groups = <({int from, int to, String text})>[];
  for (final (i, k) in order.indexed) {
    final text = range(hours.days[k]);
    if (text == null) continue;
    final last = groups.isEmpty ? null : groups.last;
    if (last != null && last.to == i - 1 && last.text == text) {
      groups[groups.length - 1] = (from: last.from, to: i, text: text);
    } else {
      groups.add((from: i, to: i, text: text));
    }
  }
  if (groups.isEmpty) return null;
  return [
    for (final g in groups)
      g.from == g.to
          ? '${fmt.weekdayTiny(day(g.from))} ${g.text}'
          : '${fmt.weekdayTiny(day(g.from))} – ${fmt.weekdayTiny(day(g.to))} '
                '${g.text}',
  ].join(' · ');
}

/// The server's hours text with its 24-hour times in the app's 12-hour
/// form ("Every day 08:00–20:00" → "Every day 8:00 AM–8:00 PM", QA B #18).
String twelveHourText(Fmt fmt, String text) => text.replaceAllMapped(
  RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b'),
  (m) => fmt.time(
    DateTime.utc(
      2026,
      1,
      1,
      int.parse(m[1]!),
      int.parse(m[2]!),
    ).subtract(const Duration(hours: 3)),
  ),
);
