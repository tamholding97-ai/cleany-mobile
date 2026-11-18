import 'package:flutter/material.dart';

import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/catalog.dart';
import '../booking_start.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/catalog_paint.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../providers/catalog_providers.dart';

/// The prototype's `Category` (/categories/:id, and /maintenance as its
/// alias): one group of Cleany Services, each category with its types.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return CatalogGate(
      skeleton: CatalogSkeletons.category,
      builder: (context, catalog) {
        final fmt = context.fmt;
        final type = context.type;
        final l = context.l10n;
        final c = catalog.groupById(id);
        final cleaning = c.id == 'cleaning';
        return ScrolledBuilder(
          threshold: 40,
          builder: (context, scrolled) => Screen(
            children: [
              AppNavBar(title: fmt.l(c.name), scrolled: scrolled),
              AppScroll(
                onRefresh: () => pullRefresh(context, [catalogProvider.future]),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CatIc(
                          icon: c.icon,
                          tint: Color(c.tint),
                          size: 64,
                          radius: 20,
                          fontSize: 30,
                          bottom: 14,
                        ),
                        Text(fmt.l(c.name), style: type.largeTitle),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            cleaning ? l.catCleaningSub : fmt.l(c.sub),
                            style: type.body.copyWith(color: CustomColors.ink3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: Note(
                      icon: cleaning ? AppIcon.plusCircle : AppIcon.seal,
                      tone: NoteTone.gold,
                      text: cleaning ? l.catCleaningNote : l.catMaintNote,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, k) in c.kit.indexed) ...[
                          if (i > 0) Gaps.y14,
                          _CatBlock(catalog: catalog, k: k),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 22, kGutter, 0),
                    child: CleanyRow(
                      catalog: catalog,
                      onOpen: () =>
                          context.pushTo(AppRoutes.companyOf('cleany')),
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

class _CatBlock extends StatelessWidget {
  const _CatBlock({required this.catalog, required this.k});

  final Catalog catalog;
  final String k;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final kc = catalog.kitCat(k)!;
    final look = catalog.lookOf(k);
    final tint = look == null ? const Color(0xFF4A3824) : Color(look.tint);
    final from = kc.family == 'cleaning' ? catalog.catFrom(k) : null;
    return FadeUp(
      duration: const Duration(milliseconds: 450),
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(22),
        shadows: Shadows.sh1,
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FillPress(
              onTap: () => startBooking(context, category: k),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 10),
                child: Row(
                  children: [
                    if (look?.img != null)
                      Photo(
                        src: look!.img!,
                        pos: look.pos,
                        width: 64,
                        height: 64,
                        radius: BorderRadius.circular(17),
                      )
                    else
                      TintTile(
                        icon: look?.icon ?? 'sparkle',
                        tint: tint,
                        size: 64,
                        radius: BorderRadius.circular(17),
                        fontSize: 26,
                      ),
                    Gaps.x12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(fmt.l(kc.name), style: type.rowTitle),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(fmt.l(kc.desc), style: type.rowSub),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              from != null
                                  ? l.bfRateFrom(fmt.money(from))
                                  : kc.family == 'cleaning'
                                  ? l.bfByQuote
                                  : quoteFlowText(context, l.bfQuoteFree),
                              style: type.bodyFont(
                                size: 12.5,
                                weight: 650,
                                color: CustomColors.goldInk,
                              ),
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final x in kc.types.where((t) => !t.partnerOnly))
                    _SmallChip(
                      label: fmt.l(x.name),
                      onTap: () =>
                          startBooking(context, category: k, types: [x.k]),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.cat-block-types .chip`.
class _SmallChip extends StatelessWidget {
  const _SmallChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    child: AppChip(label: label, compact: true, onTap: onTap),
  );
}
