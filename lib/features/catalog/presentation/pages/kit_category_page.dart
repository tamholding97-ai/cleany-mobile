import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/kit_entities.dart';
import '../booking_start.dart';
import '../providers/catalog_providers.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/company_widgets.dart';
import '../widgets/search_widgets.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `KitCategory` (/kit-categories/:key): Cleany's services
/// of a booking category, then the partner companies that offer it.
class KitCategoryPage extends ConsumerStatefulWidget {
  const KitCategoryPage({super.key, required this.categoryKey});

  final String categoryKey;

  @override
  ConsumerState<KitCategoryPage> createState() => _KitCategoryPageState();
}

class _KitCategoryPageState extends ConsumerState<KitCategoryPage> {
  bool _viewed = false;

  void _noteViewed(Catalog catalog) {
    if (_viewed || catalog.kitCat(widget.categoryKey) == null) return;
    _viewed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(catalogActivityProvider.notifier).viewed(widget.categoryKey);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: (_) => CatalogSkeletons.hero(300),
      builder: (context, catalog) {
        _noteViewed(catalog);
        final fmt = context.fmt;
        final k = widget.categoryKey;
        final c = catalog.kitCat(k);
        if (c == null) {
          return Screen(
            children: [
              const AppNavBar(),
              Expanded(
                child: Center(child: Empty(title: l.notFound)),
              ),
            ],
          );
        }
        final type = context.type;
        final rtl = context.isRtl;
        final look = catalog.lookOf(k);
        final tint = look == null ? const Color(0xFF4A3824) : Color(look.tint);
        final cleany = catalog.cleany;
        final st = catalog.statsOf('cleany');
        final offered = catalog.coTypes('cleany').toSet();
        final types = c.types.where((x) => offered.contains(x.k)).toList();
        final partners = catalog.partnersOf(k);
        final from = c.family == 'cleaning' ? catalog.catFrom(k) : null;
        void book(String providerId, [String? typeK]) => startBooking(
          context,
          providerId: providerId,
          category: k,
          types: typeK == null ? const [] : [typeK],
        );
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
                        SizedBox(
                          height: 300,
                          child: CssBox(
                            color: CustomColors.night,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (look?.img != null)
                                  Photo(src: look!.img!, pos: look.pos)
                                else
                                  TintTile(
                                    icon: look?.icon ?? 'sparkle',
                                    tint: tint,
                                    size: null,
                                    fontSize: 64,
                                  ),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: CssLinearGradient(
                                      angle: 180,
                                      colors: [
                                        Color(0x590F0B08),
                                        Color(0x000F0B08),
                                        Color(0xE00F0B08),
                                      ],
                                      stops: [0, 0.3, 1],
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  start: kGutter,
                                  end: kGutter,
                                  bottom: 20,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Eyebrow(
                                        fmt.l(catalog.families[c.family]),
                                        onDark: true,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          0,
                                          6,
                                          0,
                                          4,
                                        ),
                                        child: Text(
                                          fmt.l(c.name),
                                          style: type
                                              .display(rtl ? 28 : 32)
                                              .copyWith(
                                                height: rtl ? 1.3 : 1.05,
                                                color: CustomColors.white,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        fmt.l(c.desc),
                                        style: type.bodyFont(
                                          size: 14,
                                          color: const Color(0xCCFFFFFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            16,
                            kGutter,
                            0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _KcPrice(family: c.family, from: from),
                              Gaps.y20,
                              Row(
                                children: [
                                  coMarkOf(cleany, 34),
                                  Gaps.x12,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.kcFromCleany,
                                          style: type.rowTitle,
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Rating(value: st.rating),
                                            Gaps.x8,
                                            Flexible(
                                              child: Text(
                                                l.kcTypes(types.length),
                                                style: type.tiny.copyWith(
                                                  color: CustomColors.ink3,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Gaps.x12,
                                  AppButton(
                                    label: l.kcBookCleany,
                                    size: ButtonSize.sm,
                                    variant: ButtonVariant.ink,
                                    onPressed: () => book('cleany'),
                                  ),
                                ],
                              ),
                              Gaps.y10,
                              for (final (i, x) in types.indexed) ...[
                                if (i > 0) Gaps.y8,
                                _KcType(
                                  catalog: catalog,
                                  type: x,
                                  onTap: () => book('cleany', x.k),
                                ),
                              ],
                              Gaps.y20,
                              BkLabel(
                                l.kcFromPartners,
                                trail: partners.isEmpty
                                    ? null
                                    : Text(
                                        '${partners.length}',
                                        style: type.bodyFont(
                                          size: 13,
                                          weight: 500,
                                          color: CustomColors.ink3,
                                        ),
                                      ),
                              ),
                              if (partners.isEmpty)
                                Note(text: l.kcPartnersNone)
                              else
                                for (final (i, p) in partners.indexed) ...[
                                  if (i > 0) Gaps.y10,
                                  CompanyRow(
                                    company: p,
                                    stats: catalog.statsOf(p.id),
                                    sub: c.types
                                        .where(
                                          (x) => catalog
                                              .coTypes(p.id)
                                              .contains(x.k),
                                        )
                                        .map((x) => fmt.l(x.name))
                                        .join(l.listSep),
                                    onOpen: () => context.pushTo(
                                      AppRoutes.companyOf(p.id),
                                    ),
                                  ),
                                ],
                            ],
                          ),
                        ),
                        const EndSpace(small: true),
                      ],
                    ),
                  ],
                ),
                AppNavBar(
                  over: true,
                  glass: true,
                  title: fmt.l(c.name),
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

class _KcPrice extends StatelessWidget {
  const _KcPrice({required this.family, required this.from});

  final String family;
  final int? from;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final text = from != null
        ? l.kcPriceEst(fmt.money(from!))
        : family == 'facility'
        ? l.kcPriceSurvey
        : quoteFlowText(context, l.kcPriceQuote);
    return CssBox(
      color: CustomColors.goldSoft,
      radius: BorderRadius.circular(16),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        children: [
          from != null
              ? const Sparkle(size: 15)
              : Ic(
                  family == 'facility' ? AppIcon.buildings : AppIcon.seal,
                  size: 18,
                  color: CustomColors.goldInk,
                ),
          Gaps.x10,
          Expanded(
            child: Text(
              text,
              style: context.type.bodyFont(
                size: 13.5,
                height: 1.45,
                color: const Color(0xFF5D461F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KcType extends StatelessWidget {
  const _KcType({
    required this.catalog,
    required this.type,
    required this.onTap,
  });

  final Catalog catalog;
  final KitType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final t = context.type;
    final rate = catalog.typeRate('cleany', type.k);
    return PressScale(
      scale: 0.985,
      haptic: false,
      onTap: onTap,
      child: CssBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(18),
        shadows: const [CssShadow.line(CustomColors.line2)],
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
          children: [
            CssBox(
              width: 40,
              height: 40,
              color: CustomColors.paper2,
              radius: BorderRadius.circular(12),
              alignment: Alignment.center,
              child: Ic(
                appIconOf(catalog.typeIcon(type.k)),
                size: 20,
                color: CustomColors.ink2,
              ),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmt.l(type.name), style: t.rowTitle),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      rate != null ? l.bfRate(fmt.money(rate)) : l.bfByQuote,
                      style: t.rowSub,
                    ),
                  ),
                ],
              ),
            ),
            Gaps.x12,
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
