import 'package:flutter/material.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../booking_start.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/company_widgets.dart';
import '../widgets/catalog_paint.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../providers/catalog_providers.dart';

/// The prototype's `Services` (/services).
class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: CatalogSkeletons.services,
      builder: (context, catalog) {
        final type = context.type;
        final list = catalog.services
            .where((s) => _filter == 'all' || s.kind == _filter)
            .toList();
        return ScrolledBuilder(
          threshold: 40,
          builder: (context, scrolled) => Screen(
            children: [
              AppNavBar(title: l.servicesT, scrolled: scrolled),
              AppScroll(
                onRefresh: () => pullRefresh(context, [catalogProvider.future]),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.servicesT, style: type.largeTitle),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            l.servicesSub,
                            style: type.body.copyWith(color: CustomColors.ink3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: Seg<String>(
                      value: _filter,
                      onChanged: (v) => setState(() => _filter = v),
                      options: [
                        SegOption(value: 'all', label: l.fAll),
                        SegOption(value: 'home', label: l.fHome),
                        SegOption(value: 'business', label: l.fBusiness),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, s) in list.indexed) ...[
                          if (i > 0) Gaps.y16,
                          _SvcBig(catalog: catalog, s: s),
                        ],
                        Gaps.y16,
                        _MultiCta(
                          max: catalog.policy.maxVisitHours,
                          onTap: () => startBooking(context),
                        ),
                        Gaps.y16,
                        _MtTeaser(catalog: catalog),
                      ],
                    ),
                  ),
                  const EndSpace(small: true),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SvcBig extends StatelessWidget {
  const _SvcBig({required this.catalog, required this.s});

  final Catalog catalog;
  final CatalogService s;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final cleany = catalog.cleany;
    void open() => context.pushTo(AppRoutes.serviceOf(s.id));
    return LineBox(
      color: CustomColors.card,
      radius: BorderRadius.circular(26),
      shadows: Shadows.sh1,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: open,
            child: SizedBox(
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Photo(src: s.img, pos: s.pos),
                  PositionedDirectional(
                    top: 10,
                    start: 10,
                    child: Glass(
                      blur: 8,
                      radius: BorderRadius.circular(Radii.pill),
                      child: CssBox(
                        height: 26,
                        color: const Color(0xE6FAF7F2),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        child: Text(
                          l.fromRate(fmt.money(catalog.fromRate(s.id))),
                          style: type.bodyFont(
                            size: 12,
                            weight: 600,
                            height: 1,
                            color: CustomColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: open,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fmt.l(s.name), style: type.h3.size(18)),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          fmt.l(s.short),
                          style: type.small.copyWith(color: CustomColors.ink3),
                        ),
                      ),
                    ],
                  ),
                ),
                Gaps.y10,
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Ic(
                          AppIcon.timer,
                          size: 16,
                          color: CustomColors.goldInk,
                        ),
                        Gaps.x6,
                        Text(
                          l.minHours(s.minHours),
                          style: type.bodyFont(
                            size: 13,
                            color: CustomColors.ink2,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CssBox(
                          radius: BorderRadius.circular(22 * 0.3),
                          shadows: const [
                            CssShadow(spread: 2, color: CustomColors.card),
                          ],
                          child: coMarkOf(cleany, 22),
                        ),
                        Gaps.x6,
                        Text(
                          l.byCleany,
                          style: type.bodyFont(
                            size: 13,
                            color: CustomColors.ink2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Gaps.y10,
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      AppButton(
                        label: l.book,
                        size: ButtonSize.sm,
                        variant: ButtonVariant.ink,
                        iconEnd: AppIcon.arrow,
                        onPressed: () => startServiceBooking(context, s.id),
                      ),
                      Gaps.x8,
                      AppButton(
                        label: l.details,
                        size: ButtonSize.sm,
                        variant: ButtonVariant.ghost,
                        onPressed: open,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MultiCta extends StatelessWidget {
  const _MultiCta({required this.max, required this.onTap});

  /// The longest visit (the server's `maxVisitHours`); null: not said.

  final int? max;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return PressScale(
      scale: 0.985,
      onTap: onTap,
      child: CssBox(
        color: CustomColors.goldSoft,
        radius: BorderRadius.circular(22),
        shadows: const [CssShadow.line(CustomColors.goldLine)],
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CssBox(
              width: 46,
              height: 46,
              radius: BorderRadius.circular(15),
              gradient: CustomColors.champBtn,
              alignment: Alignment.center,
              child: const Ic(
                AppIcon.plusCircle,
                size: 23,
                color: Color(0xFF2A1E12),
              ),
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.multiCtaT, style: type.rowTitle),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      max != null ? l.multiCtaB(max!) : l.multiCtaBNoMax,
                      style: type.rowSub,
                    ),
                  ),
                ],
              ),
            ),
            Gaps.x14,
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink4,
              flip: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _MtTeaser extends StatelessWidget {
  const _MtTeaser({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final imgs = [
      for (final m in catalog.maintenance)
        if (m.img case final img? when img.isNotEmpty) img,
    ].take(3).toList();
    // The quoted services' own names (the API's), not a fixed list.
    final names = [for (final m in catalog.maintenance) context.fmt.l(m.name)];
    // The first group beyond the hourly ones.
    final group = catalog.groups
        .where((g) => !g.kit.any((k) => catalog.catFrom(k) != null))
        .firstOrNull;
    return PressScale(
      scale: 1,
      haptic: false,
      onTap: group == null
          ? null
          : () => context.pushTo(AppRoutes.categoryOf(group.id)),
      child: CssBox(
        color: CustomColors.paper2,
        radius: BorderRadius.circular(24),
        shadows: const [CssShadow.line(CustomColors.line)],
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 44 + (imgs.length - 1) * 28,
              height: 58,
              child: Stack(
                children: [
                  for (final (i, img) in imgs.indexed)
                    PositionedDirectional(
                      start: i * 28.0,
                      child: CssBox(
                        radius: BorderRadius.circular(14),
                        shadows: const [
                          CssShadow(spread: 2, color: CustomColors.paper2),
                        ],
                        child: Photo(
                          src: img,
                          width: 44,
                          height: 58,
                          radius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(l.beyondCleaning),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(l.maintenanceServices, style: type.h3),
                  ),
                  Text(
                    names.take(4).join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(color: CustomColors.ink3),
                  ),
                ],
              ),
            ),
            Gaps.x14,
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink4,
              flip: true,
            ),
          ],
        ),
      ),
    );
  }
}
