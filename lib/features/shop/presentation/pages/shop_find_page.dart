import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_find_provider.dart';
import '../providers/shop_providers.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/store_parts.dart';

/// Search across the shops (or within [store]): recent searches until two
/// letters are typed, then shops and products, each product with its
/// shop. A product opens inside its shop.
class ShopFindPage extends ConsumerStatefulWidget {
  const ShopFindPage({super.key, this.store});

  final String? store;

  @override
  ConsumerState<ShopFindPage> createState() => _ShopFindPageState();
}

class _ShopFindPageState extends ConsumerState<ShopFindPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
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
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _q = v.trim());
    });
  }

  void _use(String q) {
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    _debounce?.cancel();
    setState(() => _q = q.trim());
  }

  void _keep() =>
      unawaited(ref.read(shopRecentSearchesProvider.notifier).add(_q));

  void _openStore(Storefront s) {
    _keep();
    context.pushTo(AppRoutes.shopStoreOf(s.id));
  }

  void _openProduct(ShopProduct p, StoreRef? store) {
    _keep();
    // Inside its shop: the shop's page under the product, so back lands
    // there. Already in that shop (or one shop): the product alone.
    final here = ref.read(shopCurrentStoreProvider);
    if (store != null && store.id != here && ref.read(shopMultiStoreProvider)) {
      context.pushTo(AppRoutes.shopStoreOf(store.id));
    }
    context.pushTo(AppRoutes.productOf(p.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final front = ref.watch(shopStorefrontProvider(widget.store));
    final placeholder = front == null
        ? l.msSearchPh
        : l.msSearchIn(fmt.l(front.name));
    final typed = _q.length >= 2;
    return Screen(
      children: [
        AppNavBar(title: l.msSearchT, titleAlways: true),
        AppScroll(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
              child: AppTextInput(
                controller: _controller,
                focusNode: _focus,
                icon: AppIcon.search,
                height: 52,
                radius: 16,
                placeholder: placeholder,
                textInputAction: TextInputAction.search,
                onChanged: _typed,
                onSubmitted: (v) {
                  _use(v);
                  _keep();
                },
                trailing: _controller.text.isEmpty
                    ? null
                    : PressScale(
                        scale: 1,
                        semanticLabel: l.searchClear,
                        onTap: () {
                          _controller.clear();
                          _use('');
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
            if (!typed)
              _Recent(hint: _q.isNotEmpty ? l.msTypeMore : null, onUse: _use)
            else
              _Results(
                q: _q,
                store: widget.store,
                onStore: _openStore,
                onProduct: _openProduct,
                onSuggest: _use,
              ),
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent({required this.onUse, this.hint});

  final ValueChanged<String> onUse;
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final recent = ref.watch(shopRecentSearchesProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 10, kGutter, 0),
            child: Text(hint!, style: context.type.rowSub),
          ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 18),
          SecHead(
            title: l.msRecent,
            action: l.msClearRecent,
            onAction: () =>
                ref.read(shopRecentSearchesProvider.notifier).clear(),
          ),
          ChipsRow(
            children: [
              for (final q in recent)
                AppChip(label: q, icon: AppIcon.history, onTap: () => onUse(q)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({
    required this.q,
    required this.store,
    required this.onStore,
    required this.onProduct,
    required this.onSuggest,
  });

  final String q;
  final String? store;
  final ValueChanged<Storefront> onStore;
  final void Function(ShopProduct p, StoreRef? store) onProduct;
  final ValueChanged<String> onSuggest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = context.fmt;
    final key = (q: q, store: store);
    final async = ref.watch(shopFindProvider(key));
    final r = async.value;
    if (r == null) {
      if (async.hasError && !async.isLoading) {
        return Padding(
          padding: const EdgeInsets.only(top: 30),
          child: AppError(
            error: async.error,
            onRetry: () => ref.invalidate(shopFindProvider(key)),
          ),
        );
      }
      return const Padding(
        padding: EdgeInsets.only(top: 20),
        child: SkeletonArea(
          child: SkeletonList(
            count: 5,
            gap: 8,
            item: SkeletonCard(leading: 52, leadingRadius: 14),
          ),
        ),
      );
    }
    if (r.isEmpty) {
      // Suggestions: the shops' own tags, as they send them.
      final tags = <String>{
        for (final s
            in ref.watch(shopStoresProvider).value ?? const <Storefront>[])
          for (final t in s.tags) fmt.l(t),
      }.take(8).toList();
      return Padding(
        padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
        child: Empty(
          icon: AppIcon.search,
          title: l.msNoResultsT(q),
          body: tags.isEmpty ? null : l.msNoResultsB,
          action: tags.isEmpty
              ? null
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in tags)
                      AppChip(label: t, onTap: () => onSuggest(t)),
                  ],
                ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.shops.isNotEmpty) ...[
          const SizedBox(height: 18),
          SecHead(title: l.msShops),
          Pad(
            child: _Group(
              children: [
                for (final s in r.shops)
                  _ShopRow(store: s, onTap: () => onStore(s)),
              ],
            ),
          ),
        ],
        if (r.products.isNotEmpty) ...[
          const SizedBox(height: 18),
          SecHead(title: l.msProducts),
          Pad(
            child: _Group(
              children: [
                for (final x in r.products)
                  _ProductRow(
                    product: x.product,
                    store: x.store,
                    onTap: () => onProduct(x.product, x.store),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(Radii.lg)),
    border: Border.all(color: CustomColors.line),
    shadows: Shadows.sh1,
    clip: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: CustomColors.line),
          children[i],
        ],
      ],
    ),
  );
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.store, required this.onTap});

  final Storefront store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FillPress(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        children: [
          Opacity(
            opacity: store.open ? 1 : 0.6,
            child: StoreLogo(name: store.name, logo: store.logo, size: 48),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.fmt.l(store.name), style: context.type.rowTitle),
                const SizedBox(height: 4),
                StoreMeta(store: store, minOrder: false),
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

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.store,
    required this.onTap,
  });

  final ShopProduct product;
  final StoreRef? store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final p = product;
    return FillPress(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Row(
          children: [
            ArtTile(
              category: p.category,
              width: 52,
              height: 52,
              radius: const BorderRadius.all(Radius.circular(14)),
              padding: const EdgeInsets.all(6),
              child: ProductArt(art: p.art, photo: p.photo),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fmt.l(p.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.rowTitle,
                  ),
                  if (fmt.l(p.size).isNotEmpty)
                    Text(fmt.l(p.size), style: type.rowSub),
                  if (store case final s?) ...[
                    const SizedBox(height: 4),
                    StoreLine(store: s, size: 18),
                  ],
                ],
              ),
            ),
            Gaps.x12,
            Money(
              p.price,
              exact: true,
              style: type.bodyFont(
                size: 14,
                weight: 650,
                height: type.baseHeight,
                color: CustomColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
