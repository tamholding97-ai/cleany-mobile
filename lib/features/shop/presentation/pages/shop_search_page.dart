import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_search_provider.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';

/// `ShopSearch`: the shop's own search bar.
class ShopSearchPage extends ConsumerStatefulWidget {
  const ShopSearchPage({super.key});

  @override
  ConsumerState<ShopSearchPage> createState() => _ShopSearchPageState();
}

class _ShopSearchPageState extends ConsumerState<ShopSearchPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _q = '';

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 380), () {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShopGate(
    skeleton: ShopSkeletons.products,
    builder: (context, data) {
      final l = context.l10n;
      final typed = _q.trim().isNotEmpty;
      final r = searchShop(_q, catalog: data.catalog);
      void openCat(String k) => context.pushTo(AppRoutes.shopCategoryOf(k));
      void openProduct(ShopProduct p) =>
          context.pushTo(AppRoutes.productOf(p.id));
      return Screen(
        children: [
          AppNavBar(title: l.spSearchT, titleAlways: true),
          AppScroll(
            onRefresh: () => refreshShop(context),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
                child: AppTextInput(
                  controller: _controller,
                  focusNode: _focus,
                  icon: AppIcon.search,
                  height: 52,
                  radius: 16,
                  placeholder: l.spSearchPh,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _q = v),
                  trailing: _q.isEmpty
                      ? null
                      : PressScale(
                          scale: 1,
                          semanticLabel: l.searchClear,
                          onTap: () {
                            _controller.clear();
                            setState(() => _q = '');
                          },
                          child: const CssBox(
                            width: 30,
                            height: 30,
                            color: CustomColors.paper2,
                            radius: pillR,
                            alignment: Alignment.center,
                            child: Ic(
                              AppIcon.close,
                              size: 15,
                              color: CustomColors.ink2,
                            ),
                          ),
                        ),
                ),
              ),
              if (!typed) ...[
                const SizedBox(height: 22),
                Pad(child: BkLabel(l.spByCat)),
                CategoryTiles(
                  categories: data.catalog.categories,
                  onOpen: openCat,
                ),
              ] else if (r.products.isNotEmpty || r.shopCats.isNotEmpty) ...[
                Gaps.y18,
                if (r.shopCats.isNotEmpty) ...[
                  Pad(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BkLabel(l.spCategories),
                        CssBox(
                          color: CustomColors.card,
                          radius: const BorderRadius.all(
                            Radius.circular(Radii.lg),
                          ),
                          border: Border.all(color: CustomColors.line),
                          shadows: Shadows.sh1,
                          clip: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < r.shopCats.length; i++)
                                _CategoryRow(
                                  key: ValueKey(r.shopCats[i]),
                                  category: data.catalog.categoryOf(
                                    r.shopCats[i],
                                  )!,
                                  divider: i > 0,
                                  onTap: () => openCat(r.shopCats[i]),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (r.products.isNotEmpty) Gaps.y20,
                ],
                if (r.products.isNotEmpty) ...[
                  Pad(child: BkLabel(l.spProducts)),
                  ProductGrid(
                    products: [
                      for (final id in r.products) data.catalog.productOf(id)!,
                    ],
                    onOpen: openProduct,
                  ),
                ],
              ] else
                Pad(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Empty(
                      icon: AppIcon.search,
                      title: l.searchNoneT(_q.trim()),
                      body: l.spSearchNoneB,
                    ),
                  ),
                ),
              const EndSpace(small: true),
            ],
          ),
        ],
      );
    },
  );
}

/// `.sr-row` for a category.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.category,
    required this.divider,
    required this.onTap,
  });

  final ShopCategory category;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    return FillPress(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(
          border: divider
              ? const Border(top: BorderSide(color: CustomColors.line))
              : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Row(
          children: [
            ArtTile(
              category: category.key,
              width: 44,
              height: 44,
              radius: const BorderRadius.all(Radius.circular(12)),
              child: SceneArt(categoryKey: category.key),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmt.l(category.name), style: type.rowTitle),
                  const SizedBox(height: 2),
                  Text(fmt.l(category.desc), style: type.rowSub),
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
