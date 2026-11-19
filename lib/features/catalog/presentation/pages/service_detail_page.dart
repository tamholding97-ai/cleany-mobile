import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/services/kit_windows.dart';
import '../booking_start.dart';
import '../providers/catalog_providers.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/company_widgets.dart';
import '../widgets/negative_top_margin.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `ServiceDetail` (/services/:id).
class ServiceDetailPage extends ConsumerStatefulWidget {
  const ServiceDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends ConsumerState<ServiceDetailPage> {
  final _scroll = ValueNotifier<double>(0);
  bool _viewed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _noteViewed(Catalog catalog) {
    if (_viewed) return;
    _viewed = true;
    final k = catalog.serviceKit(widget.id);
    if (k == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(catalogActivityProvider.notifier).viewed(k.$1, type: k.$2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: (_) => CatalogSkeletons.hero(390),
      builder: (context, catalog) {
        _noteViewed(catalog);
        final fmt = context.fmt;
        final type = context.type;
        final s = catalog.serviceById(widget.id) ?? catalog.services.first;
        final cleany = catalog.cleany;
        final st = catalog.statsOf('cleany');
        final next = ref.watch(earliestWindowProvider(s.id)).value;
        final windows = KitWindows(catalog.windows, catalog.hours);
        final nextText = next == null
            ? ''
            : '${context.relDay(KitWindows.dayNoon(next.day))} · '
                  '${windows.text(next.day, next.window, fmt.isAr)}';
        final policy = catalog.policy;
        final rate = catalog.fromRate(s.id);
        return ScrolledBuilder(
          threshold: 250,
          builder: (context, scrolled) => Screen(
            bar: scrolled ? StatusBarTone.light : StatusBarTone.hero,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (n) {
                          if (n.metrics.axis == Axis.vertical) {
                            _scroll.value = n.metrics.pixels;
                          }
                          return false;
                        },
                        child: AppScroll(
                          onRefresh: () =>
                              pullRefresh(context, [catalogProvider.future]),
                          expanded: false,
                          children: [
                            SizedBox(
                              height: 390,
                              child: Stack(
                                fit: StackFit.expand,
                                clipBehavior: Clip.hardEdge,
                                children: [
                                  ValueListenableBuilder<double>(
                                    valueListenable: _scroll,
                                    builder: (context, y, child) {
                                      final dy =
                                          y.clamp(-1 << 30, 360.0) * 0.35;
                                      final grow = 1 + (y < 0 ? -y : 0) / 600;
                                      return Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..translateByDouble(0, dy, 0, 1)
                                          ..scaleByDouble(grow, grow, 1, 1),
                                        child: child,
                                      );
                                    },
                                    child: Photo(src: s.img, pos: s.pos),
                                  ),
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: CssLinearGradient(
                                        angle: 180,
                                        colors: [
                                          Color(0x730F0B08),
                                          Color(0x000F0B08),
                                          Color(0x000F0B08),
                                          Color(0x4D0F0B08),
                                        ],
                                        stops: [0, 0.28, 0.7, 1],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _SdBody(
                              catalog: catalog,
                              s: s,
                              cleany: cleany,
                              st: st,
                              nextText: nextText,
                              hasNext: next != null,
                              onNext: next == null
                                  ? null
                                  : () => startServiceBooking(
                                      context,
                                      s.id,
                                      date: next.day,
                                      window: next.window,
                                    ),
                              rate: rate,
                              policy: policy,
                              l: l,
                              type: type,
                            ),
                            Gaps.y24,
                          ],
                        ),
                      ),
                    ),
                    BottomBar(
                      children: [
                        if (rate > 0)
                          BottomBarSummary(
                            label: l.fromLabel,
                            value: fmt.money(rate * s.minHours),
                          ),
                        AppButton(
                          label: l.bookService,
                          iconEnd: AppIcon.arrow,
                          onPressed: () => startServiceBooking(context, s.id),
                        ),
                      ],
                    ),
                  ],
                ),
                AppNavBar(
                  over: true,
                  glass: true,
                  title: fmt.l(s.name),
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

class _SdBody extends StatelessWidget {
  const _SdBody({
    required this.catalog,
    required this.s,
    required this.cleany,
    required this.st,
    required this.nextText,
    required this.hasNext,
    required this.onNext,
    required this.rate,
    required this.policy,
    required this.l,
    required this.type,
  });

  final Catalog catalog;
  final CatalogService s;
  final Company cleany;
  final CompanyStats st;
  final String nextText;
  final bool hasNext;
  final VoidCallback? onNext;
  final int rate;
  final CatalogPolicy policy;
  final dynamic l;
  final dynamic type;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final ty = context.type;
    final ll = context.l10n;
    Widget h2(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 12),
      child: BalancedText(text, style: ty.h2),
    );
    return NegativeTopMargin(
      margin: 38,
      child: CssBox(
        color: CustomColors.paper,
        radius: const BorderRadius.vertical(top: Radius.circular(30)),
        padding: const EdgeInsets.fromLTRB(kGutter, 26, kGutter, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Eyebrow(s.kind == 'business' ? ll.businessService : ll.homeService),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BalancedText(fmt.l(s.name), style: ty.h1),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                fmt.l(s.short),
                style: ty.body.size(15.5).copyWith(color: CustomColors.ink2),
              ),
            ),
            // The API's price only; without one, nothing of the app's own.
            if (rate > 0)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: CssBox(
                  color: CustomColors.card,
                  radius: BorderRadius.circular(22),
                  border: Border.all(color: CustomColors.line),
                  shadows: Shadows.sh1,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ll.fromLabel,
                              style: ty.small.copyWith(
                                color: CustomColors.ink3,
                              ),
                            ),
                            GoldText(
                              fmt.money(rate),
                              style: ty.displayFont(
                                size: 36,
                                weight: 700,
                                em: -0.035,
                                height: 1.05,
                                color: CustomColors.ink,
                              ),
                            ),
                            Text(
                              ll.perHourCleaner,
                              style: ty.small.copyWith(
                                color: CustomColors.ink3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _Fact(
                              icon: AppIcon.timer,
                              text: ll.minHours(s.minHours),
                            ),
                            // api_rem C71: no team size in the API yet.
                            if (policy.maxCleaners case final n?) ...[
                              Gaps.y6,
                              _Fact(
                                icon: AppIcon.users,
                                text: ll.cleanersRange(n),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: PressScale(
                scale: 1,
                haptic: false,
                onTap: onNext,
                child: CssBox(
                  color: CustomColors.paper2,
                  radius: BorderRadius.circular(16),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 14,
                  ),
                  child: Row(
                    children: [
                      const Ic(
                        AppIcon.calendar,
                        size: 15,
                        color: CustomColors.goldInk,
                      ),
                      Gaps.x10,
                      Expanded(
                        child: hasNext
                            ? Text.rich(
                                TextSpan(
                                  style: ty.small,
                                  children: [
                                    TextSpan(text: '${ll.nextAvailable}: '),
                                    TextSpan(
                                      text: nextText,
                                      style: ty.small.weight(700),
                                    ),
                                  ],
                                ),
                              )
                            : Text(
                                catalog.hours.daysAhead > 0
                                    ? ll.noneAvailable(catalog.hours.daysAhead)
                                    : ll.noneAvailableNoDays,
                                style: ty.small,
                              ),
                      ),
                      if (hasNext) ...[
                        Gaps.x10,
                        const Ic(
                          AppIcon.chev,
                          size: 16,
                          color: CustomColors.ink4,
                          flip: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: PressScale(
                scale: 0.985,
                haptic: false,
                onTap: () => context.pushTo(AppRoutes.companyOf('cleany')),
                child: CssBox(
                  color: CustomColors.card,
                  radius: BorderRadius.circular(18),
                  shadows: Shadows.sh1,
                  border: Border.all(color: CustomColors.line),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      coMarkOf(cleany, 40),
                      Gaps.x12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(ll.providedBy, style: ty.rowSub),
                            ),
                            Text(fmt.l(cleany.name), style: ty.rowTitle),
                          ],
                        ),
                      ),
                      Rating(value: st.rating),
                      Gaps.x8,
                      const Ic(
                        AppIcon.chev,
                        size: 16,
                        color: CustomColors.ink4,
                        flip: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (fmt.l(s.desc).isNotEmpty) ...[
              h2(ll.aboutService),
              Text(
                fmt.l(s.desc),
                style: ty.body.copyWith(color: CustomColors.ink2),
              ),
            ],
            if (s.included.isNotEmpty) h2(ll.whatsIncluded),
            for (final (i, x) in s.included.indexed) ...[
              if (i > 0) Gaps.y12,
              _IncRow(
                leading: const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Sparkle(size: 14),
                ),
                text: fmt.l(x),
                color: null,
              ),
            ],
            if (s.excluded.isNotEmpty) h2(ll.notIncluded),
            for (final (i, x) in s.excluded.indexed) ...[
              if (i > 0) Gaps.y12,
              _IncRow(
                leading: const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Ic(AppIcon.close, size: 16, color: CustomColors.ink4),
                ),
                text: fmt.l(x),
                color: CustomColors.ink2,
              ),
            ],
            h2(ll.goodToKnow),
            AppGroup(
              children: [
                AppRow(
                  icon: AppIcon.plusCircle,
                  iconTone: IconTone.gold,
                  title: ll.gtkMultiT,
                  sub: policy.maxVisitHours != null
                      ? ll.gtkMultiB(policy.maxVisitHours!)
                      : ll.gtkMultiBNoMax,
                ),
                AppRow(
                  icon: AppIcon.package,
                  iconTone: IconTone.gold,
                  title: ll.gtkSuppliesT,
                  sub: policy.suppliesRate != null
                      ? ll.gtkSuppliesB(fmt.money(policy.suppliesRate!))
                      : ll.gtkSuppliesBNoRate,
                ),
                // Who does it: Cleany's own badges (the API's names) only.
                if ([
                      for (final k in cleany.badges)
                        if (catalog.badges[k] case final b?) fmt.l(b.label),
                    ].where((s) => s.trim().isNotEmpty).toList()
                    case final badges when badges.isNotEmpty)
                  AppRow(
                    icon: AppIcon.shield,
                    iconTone: IconTone.gold,
                    title: ll.gtkPartnerT(fmt.l(cleany.name)),
                    sub: badges.join(' · '),
                  ),
                AppRow(
                  icon: AppIcon.calendar,
                  iconTone: IconTone.gold,
                  title: ll.gtkCancelT,
                  // api_rem C39/C71: no reschedule hours in the API yet.
                  sub: policy.rescheduleMinHours != null
                      ? ll.gtkCancelB(policy.rescheduleMinHours!)
                      : ll.gtkCancelBNoHours,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final AppIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Ic(icon, size: 13, color: CustomColors.goldInk),
      Gaps.x6,
      Flexible(
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.type.bodyFont(size: 13, color: CustomColors.ink2),
        ),
      ),
    ],
  );
}

class _IncRow extends StatelessWidget {
  const _IncRow({
    required this.leading,
    required this.text,
    required this.color,
  });

  final Widget leading;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      leading,
      Gaps.x12,
      Expanded(
        child: Text(
          text,
          style: context.type.bodyFont(
            size: 15,
            height: 1.45,
            color: color ?? CustomColors.ink,
          ),
        ),
      ),
    ],
  );
}
