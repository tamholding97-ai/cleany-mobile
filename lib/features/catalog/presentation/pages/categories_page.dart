import 'package:flutter/material.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/catalog.dart';
import '../booking_start.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/catalog_paint.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../providers/catalog_providers.dart';

/// The prototype's `Categories` (/categories): Cleany Services.
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: CatalogSkeletons.categories,
      builder: (context, catalog) {
        final fmt = context.fmt;
        final cl = catalog.groups[0];
        final mt = catalog.groups[1];
        return ScrolledBuilder(
          threshold: 40,
          builder: (context, scrolled) => Screen(
            children: [
              AppNavBar(title: l.cleanyServices, scrolled: scrolled),
              AppScroll(
                onRefresh: () => pullRefresh(context, [catalogProvider.future]),
                children: [
                  _Title(title: l.cleanyServices, sub: l.cleanyServicesSub),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _GroupHead(
                          icon: 'broom',
                          tint: Color(cl.tint),
                          title: fmt.l(cl.name),
                          sub: l.catCleaningSub,
                          onAll: () =>
                              context.pushTo(AppRoutes.categoryOf('cleaning')),
                        ),
                        for (final (i, k) in cl.kit.indexed) ...[
                          if (i > 0) Gaps.y10,
                          _CleanCatRow(
                            catalog: catalog,
                            k: k,
                            onBook: () => startBooking(context, category: k),
                            onOpen: () =>
                                context.pushTo(AppRoutes.kitCategoryOf(k)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 26, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _GroupHead(
                          icon: 'wrench',
                          tint: Color(mt.tint),
                          title: fmt.l(mt.name),
                          sub: fmt.l(mt.sub),
                          onAll: () => context.pushTo(
                            AppRoutes.categoryOf('maintenance'),
                          ),
                        ),
                        _MaintGrid(catalog: catalog, keys: mt.kit),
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

class _Title extends StatelessWidget {
  const _Title({required this.title, required this.sub});

  final String title, sub;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.type.largeTitle),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            sub,
            style: context.type.body.copyWith(color: CustomColors.ink3),
          ),
        ),
      ],
    ),
  );
}

class _GroupHead extends StatelessWidget {
  const _GroupHead({
    required this.icon,
    required this.tint,
    required this.title,
    required this.sub,
    required this.onAll,
  });

  final String icon;
  final Color tint;
  final String title, sub;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CatIc(icon: icon, tint: tint, size: 42, radius: 14, fontSize: 21),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: type.h3),
                // An inline `.tiny`: its lines keep the parent's line box.
                Text(
                  sub,
                  style: type.tiny.copyWith(
                    color: CustomColors.ink3,
                    height: type.baseSize * type.baseHeight / 12,
                  ),
                ),
              ],
            ),
          ),
          Gaps.x12,
          LinkButton(label: context.l10n.seeAll, onPressed: onAll),
        ],
      ),
    );
  }
}

class _CleanCatRow extends StatelessWidget {
  const _CleanCatRow({
    required this.catalog,
    required this.k,
    required this.onBook,
    required this.onOpen,
  });

  final Catalog catalog;
  final String k;
  final VoidCallback onBook, onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final c = catalog.kitCat(k)!;
    final look = catalog.lookOf(k);
    final from = catalog.catFrom(k);
    return LineBox(
      color: CustomColors.card,
      radius: BorderRadius.circular(20),
      shadows: Shadows.sh1,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Photo(
            src: look?.img ?? 'svc-regular',
            pos: look?.pos,
            width: 54,
            height: 54,
            radius: BorderRadius.circular(15),
          ),
          Gaps.x12,
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmt.l(c.name), style: type.rowTitle),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      fmt.l(c.desc),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: type.rowSub,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      from != null
                          ? l.bfRateFrom(fmt.money(from))
                          : l.bfByQuote,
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
          ),
          Gaps.x12,
          AppButton(
            label: l.book,
            size: ButtonSize.sm,
            variant: ButtonVariant.ink,
            onPressed: onBook,
          ),
        ],
      ),
    );
  }
}

class _MaintGrid extends StatelessWidget {
  const _MaintGrid({required this.catalog, required this.keys});

  final Catalog catalog;
  final List<String> keys;

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[];
    for (var i = 0; i < keys.length; i += 2) {
      rows.add(keys.sublist(i, i + 2 > keys.length ? keys.length : i + 2));
    }
    return Column(
      children: [
        for (final (ri, row) in rows.indexed) ...[
          if (ri > 0) Gaps.y12,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) Gaps.x12,
                  Expanded(
                    child: i < row.length
                        ? _MaintCard(catalog: catalog, k: row[i])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MaintCard extends StatelessWidget {
  const _MaintCard({required this.catalog, required this.k});

  final Catalog catalog;
  final String k;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final l = context.l10n;
    final c = catalog.kitCat(k)!;
    final look = catalog.lookOf(k);
    final tint = look == null ? const Color(0xFF4A3824) : Color(look.tint);
    final ph = SizedBox(
      height: 120,
      child: look?.img != null
          ? Photo(src: look!.img!, pos: look.pos)
          : TintTile(icon: look?.icon ?? 'sparkle', tint: tint, size: null),
    );
    return PressScale(
      scale: 0.98,
      onTap: () => context.pushTo(AppRoutes.kitCategoryOf(k)),
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(22),
        shadows: Shadows.sh1,
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ph,
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Text(
                fmt.l(c.name),
                style: type.bodyFont(
                  size: 14.5,
                  weight: 600,
                  height: 1.3,
                  color: CustomColors.ink,
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l.freeInspection,
                      style: type.bodyFont(
                        size: 12.5,
                        weight: 600,
                        color: CustomColors.goldInk,
                      ),
                    ),
                  ),
                  Gaps.x4,
                  const Ic(
                    AppIcon.arrow,
                    size: 14,
                    color: CustomColors.goldInk,
                    flip: true,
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
