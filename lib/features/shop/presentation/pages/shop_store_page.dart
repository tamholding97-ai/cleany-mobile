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
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/store_parts.dart';

/// One shop of several: its cover and card, its categories as tabs that
/// stay under the bar, and its products. The basket bar floats at the
/// bottom. A closed shop can be browsed and filled; ordering waits.
class ShopStorePage extends ConsumerStatefulWidget {
  const ShopStorePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ShopStorePage> createState() => _ShopStorePageState();
}

class _ShopStorePageState extends ConsumerState<ShopStorePage> {
  late final ShopStoreStack _stack = ref.read(shopStoreStackProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Not while the tree builds: on the next microtask.
    Future.microtask(() => _stack.enter(widget.id));
  }

  @override
  void dispose() {
    final stack = _stack;
    final id = widget.id;
    Future.microtask(() => stack.leave(id));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(shopStoresProvider);
    final front = ref.watch(shopStorefrontProvider(widget.id));
    if (stores.hasValue && front == null) {
      // A link to a shop that isn't (or is no longer) listed.
      final l = context.l10n;
      return ShopNotFound(
        icon: AppIcon.store,
        title: l.msEmptyT,
        body: l.msNoMatchB,
        actionLabel: l.msAllShops,
        onAction: () => context.goTab(AppRoutes.shopTab),
      );
    }
    if (front == null) return ShopSkeletons.store(context);
    return ShopGate(
      skeleton: ShopSkeletons.store,
      builder: (context, data) => _StoreView(store: front, data: data),
    );
  }
}

class _StoreView extends ConsumerStatefulWidget {
  const _StoreView({required this.store, required this.data});

  final Storefront store;
  final ShopData data;

  @override
  ConsumerState<_StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends ConsumerState<_StoreView> {
  final _scroll = ScrollController();
  final _tabsKey = GlobalKey();
  final _sectionKeys = <String, GlobalKey>{};
  final _chipKeys = <String, GlobalKey>{};
  bool _scrolled = false;
  bool _pinned = false;
  String? _active;

  static const _tabsH = 52.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _barH => MediaQuery.paddingOf(context).top + 54;

  double? _topOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  void _onScroll() {
    final cover = _coverH(context);
    final scrolled = _scroll.offset > cover - _barH - 20;
    final tabsTop = _topOf(_tabsKey);
    final pinned = tabsTop != null && tabsTop <= _barH;
    String? active;
    for (final e in _sectionKeys.entries) {
      final top = _topOf(e.value);
      if (top != null && top <= _barH + _tabsH + 12) active = e.key;
    }
    if (scrolled != _scrolled || pinned != _pinned || active != _active) {
      final moved = active != _active;
      setState(() {
        _scrolled = scrolled;
        _pinned = pinned;
        _active = active;
      });
      if (moved && active != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final chip = _chipKeys[active]?.currentContext;
          if (chip != null && chip.mounted) {
            Scrollable.ensureVisible(
              chip,
              alignment: 0.5,
              duration: const Duration(milliseconds: 250),
              curve: Motion.ease,
            );
          }
        });
      }
    }
  }

  void _jump(String key) {
    final top = _topOf(_sectionKeys[key]!);
    if (top == null) return;
    final target = (_scroll.offset + top - _barH - _tabsH - 4).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Motion.ease,
    );
  }

  static double _coverH(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 170;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final data = widget.data;
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final cat = data.catalog;
    final sat = MediaQuery.paddingOf(context).top;
    final sab = MediaQuery.paddingOf(context).bottom;
    final coverH = _coverH(context);
    final sections = [
      for (final c in cat.categories)
        if (cat.products.where((p) => p.category == c.key).toList()
            case final ps when ps.isNotEmpty)
          (category: c, products: ps),
    ];
    for (final x in sections) {
      _sectionKeys.putIfAbsent(x.category.key, GlobalKey.new);
      _chipKeys.putIfAbsent(x.category.key, GlobalKey.new);
    }
    final best = [
      for (final p in cat.products)
        if (p.best) p,
    ];
    final open = s.open && cat.open;
    final mine = data.cart.store?.id == s.id;
    final count = data.cart.count;

    Widget tabs({required bool pinned}) => SizedBox(
      height: _tabsH,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: kGutter, vertical: 8),
        itemCount: sections.length,
        separatorBuilder: (_, _) => Gaps.x8,
        itemBuilder: (context, i) {
          final k = sections[i].category.key;
          return AppChip(
            key: pinned ? _chipKeys[k] : null,
            label: fmt.l(sections[i].category.name),
            on: (_active ?? sections.first.category.key) == k,
            onTap: () => _jump(k),
          );
        },
      ),
    );

    return Screen(
      children: [
        Expanded(
          child: Stack(
            children: [
              AppScroll(
                expanded: false,
                controller: _scroll,
                onRefresh: () => refreshShop(context),
                children: [
                  SizedBox(
                    height: coverH - 26,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: coverH,
                      maxHeight: coverH,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          StoreCover(cover: s.cover, dim: !open),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: CssLinearGradient(
                                angle: 180,
                                colors: [Color(0x3317120E), Color(0x0017120E)],
                                stops: [0, 0.5],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  CssBox(
                    color: CustomColors.paper,
                    radius: const BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.translate(
                              offset: const Offset(0, -30),
                              child: StoreLogo(
                                name: s.name,
                                logo: s.logo,
                                size: 68,
                                ring: true,
                              ),
                            ),
                            Gaps.x14,
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Text(
                                  fmt.l(s.name),
                                  style: type.displayFont(
                                    size: 24,
                                    weight: 650,
                                    em: -0.02,
                                    height: 1.15,
                                    color: CustomColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (s.tagline != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              fmt.l(s.tagline),
                              style: type.bodyFont(
                                size: 14,
                                height: type.baseHeight,
                                color: CustomColors.ink3,
                              ),
                            ),
                          ),
                        StoreMeta(store: s),
                        if ((s.freeOver ?? 0) > 0 && (s.deliveryFee ?? 0) > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              l.msFreeOver(fmt.money(s.freeOver!)),
                              style: type.bodyFont(
                                size: 13,
                                weight: 600,
                                height: type.baseHeight,
                                color: CustomColors.goldInk,
                              ),
                            ),
                          ),
                        if (!open) ...[Gaps.y12, _ClosedNote(store: s)],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: _SearchIn(
                      label: l.msSearchIn(fmt.l(s.name)),
                      onTap: () => context.pushTo(AppRoutes.shopFindIn(s.id)),
                    ),
                  ),
                  if (sections.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Opacity(
                        key: _tabsKey,
                        opacity: _pinned ? 0 : 1,
                        child: tabs(pinned: false),
                      ),
                    )
                  else
                    SizedBox(key: _tabsKey, height: 8),
                  if (best.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SecHead(title: l.spBest),
                    ProductRail(
                      products: best,
                      onOpen: (p) => context.pushTo(AppRoutes.productOf(p.id)),
                    ),
                  ],
                  for (final x in sections) ...[
                    SizedBox(key: _sectionKeys[x.category.key], height: 22),
                    SecHead(title: fmt.l(x.category.name)),
                    ProductGrid(
                      products: x.products,
                      onOpen: (p) => context.pushTo(AppRoutes.productOf(p.id)),
                    ),
                  ],
                  const EndSpace(small: true),
                  if (count > 0) const SizedBox(height: 80),
                ],
              ),
              // The tabs, kept under the bar once they scroll up to it.
              PositionedDirectional(
                top: sat + 54,
                start: 0,
                end: 0,
                child: IgnorePointer(
                  ignoring: !_pinned,
                  child: AnimatedOpacity(
                    opacity: _pinned && sections.length > 1 ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: CssBox(
                      color: const Color(0xF2FAF7F2),
                      shadows: const [
                        CssShadow(y: 1, color: CustomColors.line),
                      ],
                      child: tabs(pinned: true),
                    ),
                  ),
                ),
              ),
              AppNavBar(
                over: true,
                glass: true,
                scrolled: _scrolled,
                title: fmt.l(s.name),
                right: CartButton(count: count, glass: !_scrolled),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: sab + 12,
                child: StoreCartBar(key: ValueKey(mine)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A closed shop: browse and fill the basket; ordering opens later.
class _ClosedNote extends StatelessWidget {
  const _ClosedNote({required this.store});

  final Storefront store;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = context.fmt.l(store.name);
    final at = store.opensAt;
    return CssBox(
      color: CustomColors.warnSoft,
      radius: const BorderRadius.all(Radius.circular(16)),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Ic(AppIcon.moon, size: 18, color: CustomColors.warn),
          Gaps.x10,
          Expanded(
            child: Text(
              at == null
                  ? l.msClosedNoteNoTime(name)
                  : l.msClosedNote(name, storeOpensText(context, at)),
              style: context.type.bodyFont(
                size: 13,
                height: context.type.baseHeight,
                color: CustomColors.warn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchIn extends StatelessWidget {
  const _SearchIn({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        height: 46,
        color: CustomColors.paper2,
        radius: const BorderRadius.all(Radius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            const Ic(AppIcon.search, size: 18, color: CustomColors.ink3),
            Gaps.x10,
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodyFont(
                  size: 14.5,
                  height: context.type.baseHeight,
                  color: CustomColors.ink3,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
