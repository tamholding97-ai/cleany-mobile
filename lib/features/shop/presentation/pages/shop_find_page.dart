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
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_find_provider.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/store_parts.dart';

/// Screens 7–10, search. From the Shop page it covers every store: a
/// store's name shows that store, its items and the other stores; a
/// product shows each store that sells it with its items. From a store
/// (or one of its categories) it covers only that store (or category),
/// two to a row. A line under the box says what is being searched.
class ShopFindPage extends ConsumerStatefulWidget {
  const ShopFindPage({super.key, this.store, this.category, this.q});

  final String? store, category, q;

  @override
  ConsumerState<ShopFindPage> createState() => _ShopFindPageState();
}

class _ShopFindPageState extends ConsumerState<ShopFindPage> {
  late final _controller = TextEditingController(text: widget.q ?? '');
  final _focus = FocusNode();
  Timer? _debounce;
  late String _q = (widget.q ?? '').trim();

  @override
  void initState() {
    super.initState();
    if (_q.isEmpty) {
      Future<void>.delayed(const Duration(milliseconds: 380), () {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String v) {
    setState(() {});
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

  void _openStore(String id) {
    _keep();
    context.pushTo(AppRoutes.shopStoreOf(id));
  }

  void _openProduct(ShopProduct p, StoreRef? store) {
    _keep();
    // Inside its store: the store's page under the product, so back lands
    // there. Already in that store (or one shop): the product alone.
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
    final type = context.type;
    final front = ref.watch(shopStorefrontProvider(widget.store));
    final cat = widget.category == null
        ? null
        : ref
              .watch(shopStoreProvider)
              .value
              ?.catalog
              .categoryOf(widget.category!);
    final scope = cat != null
        ? l.msSearchingIn(fmt.l(cat.name))
        : front != null
        ? l.msSearchingIn(fmt.l(front.name))
        : l.msSearchingAll;
    final placeholder = cat != null
        ? l.msSearchIn(fmt.l(cat.name))
        : front != null
        ? l.msSearchIn(fmt.l(front.name))
        : l.msSearchAllPh;
    final typed = _q.length >= 2;
    final sab = MediaQuery.paddingOf(context).bottom;
    final count = ref.watch(shopStoreProvider).value?.cart.count ?? 0;
    return Screen(
      children: [
        AppNavBar(title: l.msSearchT, titleAlways: true),
        Expanded(
          child: Stack(
            children: [
              AppScroll(
                expanded: false,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 0),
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
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      kGutter + 4,
                      8,
                      kGutter,
                      0,
                    ),
                    child: Text(
                      scope,
                      style: type.bodyFont(
                        size: 12.5,
                        height: type.baseHeight,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ),
                  if (!typed)
                    _Recent(
                      hint: _q.isNotEmpty ? l.msTypeMore : null,
                      onUse: _use,
                    )
                  else
                    _Results(
                      q: _q,
                      store: widget.store,
                      category: widget.category,
                      onStore: _openStore,
                      onProduct: _openProduct,
                      onSuggest: _use,
                    ),
                  const EndSpace(small: true),
                  if (count > 0) const SizedBox(height: 72),
                ],
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: sab + 12,
                child: const StoreCartBar(),
              ),
            ],
          ),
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
          Pad(
            child: ChipsRow(
              children: [
                for (final q in recent)
                  AppChip(
                    label: q,
                    icon: AppIcon.history,
                    onTap: () => onUse(q),
                  ),
              ],
            ),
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
    required this.category,
    required this.onStore,
    required this.onProduct,
    required this.onSuggest,
  });

  final String q;
  final String? store, category;
  final ValueChanged<String> onStore;
  final void Function(ShopProduct p, StoreRef? store) onProduct;
  final ValueChanged<String> onSuggest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = context.fmt;
    final key = (q: q, store: store, category: category);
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
        padding: EdgeInsets.only(top: 18),
        child: SkeletonArea(child: SkeletonProductGrid(count: 4)),
      );
    }
    final stores = ref.watch(shopStoresProvider).value ?? const <Storefront>[];
    if (r.isEmpty) {
      // Suggestions: the stores' own tags, as they send them.
      final tags = <String>{
        for (final s in stores)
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
    // In one store or one category: its products, two to a row.
    if (store != null || category != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 18),
        child: ProductGrid(
          products: [for (final x in r.products) x.product],
          onOpen: (p) => onProduct(p, null),
        ),
      );
    }
    Storefront? frontOf(String? id) =>
        stores.where((s) => s.id == id).firstOrNull;
    // A store typed (screen 7): the store, its items, the other stores.
    if (r.shops.isNotEmpty) {
      final s = r.shops.first;
      final items = [
        for (final x in r.products)
          if (x.store?.id == s.id) x.product,
      ];
      final others = [
        for (final o in stores)
          if (o.id != s.id && o.open) o,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          SecHead(title: l.msStoreH),
          Pad(
            child: StoreRow(
              store: frontOf(s.id) ?? s,
              onOpen: () => onStore(s.id),
              trailing: const Padding(
                padding: EdgeInsetsDirectional.only(start: 8),
                child: Ic(
                  AppIcon.chev,
                  size: 16,
                  color: CustomColors.ink4,
                  flip: true,
                ),
              ),
            ),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 22),
            SecHead(
              title: l.msItemsFrom(fmt.l(s.name)),
              action: l.seeAll,
              onAction: () => onStore(s.id),
            ),
            ProductRail(products: items, onOpen: (p) => onProduct(p, s.ref)),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: 18),
            SecHead(title: l.msOtherMarts),
            Pad(
              child: Column(
                children: [
                  for (var i = 0; i < others.length; i++) ...[
                    if (i > 0) Gaps.y10,
                    StoreRow(
                      store: others[i],
                      onOpen: () => onStore(others[i].id),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    }
    // A product typed (screen 8): every store that sells it.
    final groups = <String, List<ShopProduct>>{};
    final refs = <String, StoreRef>{};
    for (final x in r.products) {
      final id = x.store?.id ?? '';
      (groups[id] ??= []).add(x.product);
      if (x.store != null) refs[id] = x.store!;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 4),
          child: Text(
            l.msFoundIn(groups.length),
            style: context.type.bodyFont(
              size: 13.5,
              height: context.type.baseHeight,
              color: CustomColors.ink3,
            ),
          ),
        ),
        for (final e in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
            child: _StoreHead(
              store: refs[e.key],
              front: frontOf(e.key),
              onOpen: e.key.isEmpty ? null : () => onStore(e.key),
            ),
          ),
          ProductRail(
            products: e.value,
            onOpen: (p) => onProduct(p, refs[e.key]),
          ),
        ],
      ],
    );
  }
}

/// A store over its matching items: logo, name, time and fee, View store.
class _StoreHead extends StatelessWidget {
  const _StoreHead({required this.store, required this.front, this.onOpen});

  final StoreRef? store;
  final Storefront? front;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final s = store;
    if (s == null) return const SizedBox.shrink();
    return Row(
      children: [
        StoreLogo(name: s.name, logo: s.logo, size: 40),
        Gaps.x10,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.fmt.l(s.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodyFont(
                  size: 15,
                  weight: 650,
                  height: 1.25,
                  color: CustomColors.ink,
                ),
              ),
              if (front != null) StoreEtaFee(store: front!),
            ],
          ),
        ),
        if (onOpen != null)
          LinkButton(label: context.l10n.msViewStore, onPressed: onOpen!),
      ],
    );
  }
}
