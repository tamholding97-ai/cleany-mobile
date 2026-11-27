import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/riverpod/pagination_mixin.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../widgets/shop_parts.dart';
import '../widgets/store_parts.dart';

/// What the grid shows: a name/tag search, Big brands only or every store.
typedef StoresQuery = ({String q, bool bigBrand});

/// The stores, a page at a time (`GET /shop/stores?q=&bigBrand=&page=`,
/// C176). A server that answers a plain list is one page, searched here.
class StoresGridList extends AsyncNotifier<PaginatedState<Storefront>>
    with PaginationMixin<Storefront> {
  StoresGridList(this.query);

  final StoresQuery query;

  @override
  int get pageSize => 20;

  @override
  Future<PaginatedState<Storefront>> build() {
    ref.watch(shopDeliveryAddressProvider);
    return firstPage();
  }

  @override
  Future<ApiResult<Paged<Storefront>>> fetchPage(int page) async {
    final r = await ref
        .read(shopRepositoryProvider)
        .storesPage(
          address: ref.read(shopDeliveryAddressProvider),
          q: query.q.length >= 2 ? query.q : null,
          bigBrand: query.bigBrand,
          page: page,
          pageSize: pageSize,
        );
    return r.map(
      (p) => Paged(
        items: p.items,
        total: p.total,
        page: p.page,
        hasMore: p.hasMore,
      ),
    );
  }
}

final storesGridProvider = AsyncNotifierProvider.autoDispose
    .family<StoresGridList, PaginatedState<Storefront>, StoresQuery>(
      StoresGridList.new,
    );

/// "See all": the stores two to a row, with a search at the top, read a
/// page at a time as it scrolls. [bigBrand]: Big brands near you only.
class ShopStoresGridPage extends ConsumerStatefulWidget {
  const ShopStoresGridPage({super.key, this.bigBrand = false, this.title});

  final bool bigBrand;
  final String? title;

  @override
  ConsumerState<ShopStoresGridPage> createState() => _GridState();
}

class _GridState extends ConsumerState<ShopStoresGridPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _typed(String v) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _q = v.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title =
        widget.title ?? (widget.bigBrand ? l.msBigBrands : l.msAllShops);
    final key = (q: _q.length >= 2 ? _q : '', bigBrand: widget.bigBrand);
    final async = ref.watch(storesGridProvider(key));
    final st = async.value;
    return Screen(
      children: [
        AppNavBar(title: title, titleAlways: true),
        AppScroll(
          onRefresh: () async {
            ref.invalidate(storesGridProvider(key));
            await ref.read(storesGridProvider(key).future);
          },
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 12),
              child: AppTextInput(
                controller: _search,
                icon: AppIcon.search,
                height: 50,
                radius: 16,
                placeholder: l.msSearchStoresPh,
                textInputAction: TextInputAction.search,
                onChanged: _typed,
                trailing: _search.text.isEmpty
                    ? null
                    : PressScale(
                        scale: 1,
                        semanticLabel: l.searchClear,
                        onTap: () {
                          _search.clear();
                          _debounce?.cancel();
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
            if (st == null && async.hasError && !async.isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: AppError(
                  error: async.error,
                  onRetry: () => ref.invalidate(storesGridProvider(key)),
                ),
              )
            else if (st == null)
              const SkeletonArea(
                child: SkeletonGrid(
                  count: 6,
                  columns: 2,
                  gap: 12,
                  tile: Skeleton(height: 196, radius: 20),
                ),
              )
            else if (st.items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
                child: Empty(
                  icon: AppIcon.store,
                  title: key.q.isEmpty ? l.msEmptyT : l.msNoResultsT(key.q),
                  body: key.q.isEmpty ? l.msEmptyB : null,
                ),
              )
            else ...[
              Pad(child: _Grid(stores: st.items)),
              LoadMoreFooter(
                hasMore: st.hasMore,
                isLoadingMore: st.isLoadingMore,
                failed: st.loadMoreFailed,
                onLoadMore: () =>
                    ref.read(storesGridProvider(key).notifier).loadMore(),
              ),
            ],
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.stores});

  final List<Storefront> stores;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final w = (box.maxWidth - gap) / 2;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final s in stores)
            SizedBox(
              width: w,
              child: StoreTile(
                store: s,
                onOpen: s.deliversHere == false
                    ? null
                    : () => context.pushTo(AppRoutes.shopStoreOf(s.id)),
              ),
            ),
        ],
      );
    },
  );
}

/// A store in the grid: logo, name, branch · distance, time and fee, the
/// offer; closed (or not delivering here) dimmed, as in the list.
class StoreTile extends ConsumerWidget {
  const StoreTile({super.key, required this.store, required this.onOpen});

  final Storefront store;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = context.type;
    final fmt = context.fmt;
    final l = context.l10n;
    final s = store;
    final now = shopNow(ref);
    final open = storeOpenAt(s, now);
    final hours = storeHoursLine(context, s, now);
    final away = s.deliversHere == false;
    final closed = !open || away;
    final branch = storeBranchLine(context, s);
    return Semantics(
      button: true,
      enabled: onOpen != null,
      label: fmt.l(s.name),
      child: PressScale(
        scale: 0.97,
        onTap: onOpen,
        child: CssBox(
          color: closed ? CustomColors.paper2 : CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(20)),
          shadows: closed
              ? const [CssShadow.line(CustomColors.line)]
              : cardShadows,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StoreLogo(name: s.name, logo: s.logo, size: 48, dim: closed),
                  const Spacer(),
                  if (!open)
                    OfferBadge(label: l.msClosed, closed: true)
                  else if (s.offer case final o? when !away)
                    Flexible(child: OfferBadge(label: fmt.l(o.label))),
                ],
              ),
              Gaps.y10,
              Text(
                fmt.l(s.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.bodyFont(
                  size: 15,
                  weight: 650,
                  height: 1.25,
                  color: closed ? CustomColors.ink3 : CustomColors.ink,
                ),
              ),
              if (branch != null)
                Text(
                  branch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.bodyFont(
                    size: 12,
                    height: 1.3,
                    color: CustomColors.ink3,
                  ),
                ),
              Gaps.y6,
              if (away)
                Text(
                  l.msNotHere,
                  maxLines: 2,
                  style: type.bodyFont(
                    size: 12,
                    weight: 600,
                    height: 1.3,
                    color: CustomColors.warn,
                  ),
                )
              else if (!open)
                Text(
                  hours?.text ?? l.msClosed,
                  maxLines: 2,
                  style: type.bodyFont(
                    size: 12,
                    weight: 600,
                    height: 1.3,
                    color: CustomColors.ink2,
                  ),
                )
              else ...[
                StoreEtaFee(store: s),
                if (hours case final h?)
                  Text(
                    h.text,
                    maxLines: 1,
                    style: type.bodyFont(
                      size: 12,
                      weight: 600,
                      height: 1.3,
                      color: h.color,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
