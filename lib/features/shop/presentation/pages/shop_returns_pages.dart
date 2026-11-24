import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../bookings/presentation/widgets/booking_api_parts.dart'
    show RemoteFilesCard;
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../widgets/store_parts.dart';

/// The return form's choices (`GET /shop/returns/reasons`).
final shopReturnReasonsProvider = FutureProvider.autoDispose<ReturnReasons>((
  ref,
) async {
  final r = await ref.watch(shopRepositoryProvider).returnReasons();
  return r.when(success: (x) => x, error: (e) => throw e);
});

/// The customer's returns, newest first.
final shopReturnsProvider = FutureProvider.autoDispose<List<ShopReturn>>((
  ref,
) async {
  final r = await ref.watch(shopRepositoryProvider).returns();
  return r.when(success: (x) => x, error: (e) => throw e);
});

final shopReturnProvider = FutureProvider.autoDispose
    .family<ShopReturn, String>((ref, id) async {
      final r = await ref.watch(shopRepositoryProvider).returnOf(id);
      return r.when(success: (x) => x, error: (e) => throw e);
    });

/// A return's status as a pill: the server's words.
class ReturnPill extends StatelessWidget {
  const ReturnPill({super.key, required this.ret});

  final ShopReturn ret;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (ret.status) {
      'accepted' || 'refunded' => (CustomColors.okSoft, CustomColors.ok),
      'rejected' => (CustomColors.errSoft, CustomColors.err),
      'escalated' => (CustomColors.infoSoft, CustomColors.info),
      'cancelled' => (CustomColors.paper2, CustomColors.ink3),
      _ => (CustomColors.warnSoft, CustomColors.warn),
    };
    return CssBox(
      color: bg,
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        ret.statusLabel ?? ret.status,
        style: context.type.bodyFont(
          size: 12,
          weight: 650,
          height: 1.25,
          color: fg,
        ),
      ),
    );
  }
}

/// "Return items": which items (up to what can still be returned), why,
/// photos (camera or gallery, up to the server's most) and a note.
class ShopReturnFormPage extends ConsumerStatefulWidget {
  const ShopReturnFormPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ShopReturnFormPage> createState() => _ReturnFormState();
}

class _ReturnFormState extends ConsumerState<ShopReturnFormPage> {
  final _qty = <String, int>{};
  final _note = TextEditingController();
  String? _reason;
  List<String> _photos = const [];
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// What still stops the request (no item, no reason, a photo the
  /// reason needs); null: it can go.
  String? _problem(ReturnReasons? reasons) {
    final l = context.l10n;
    final reason = reasons?.reasons.where((r) => r.key == _reason).firstOrNull;
    return !_qty.values.any((n) => n > 0)
        ? l.rtPickItems
        : reason == null
        ? l.rtPickReason
        : reason.photoRequired && _photos.isEmpty
        ? l.rtPhotosNeeded
        : null;
  }

  /// A change: the error shown goes once it's fixed (or names what's
  /// still missing).
  void _change(VoidCallback f, ReturnReasons? reasons) => setState(() {
    f();
    if (_err != null) _err = _problem(reasons);
  });

  Future<void> _send(ReturnReasons reasons) async {
    final l = context.l10n;
    final items = [
      for (final e in _qty.entries)
        if (e.value > 0) (productId: e.key, qty: e.value),
    ];
    final reason = reasons.reasons.where((r) => r.key == _reason).firstOrNull;
    final err = _problem(reasons);
    if (err != null) {
      setState(() => _err = err);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final note = _note.text.trim();
    final r = await ref
        .read(shopRepositoryProvider)
        .createReturn(
          widget.orderId,
          reason: reason!.key,
          items: items,
          photos: _photos,
          note: note.isEmpty ? null : note,
        );
    if (!mounted) return;
    r.when(
      success: (ret) {
        AppToast.show(l.rtSent, icon: AppIcon.checkCircle);
        ref.invalidate(shopReturnsProvider);
        unawaited(ref.read(shopStoreProvider.notifier).refresh());
        context.replaceTo(AppRoutes.shopReturnOf(ret.id));
      },
      error: (e) {
        final m = context.shopError(e);
        AppToast.error(m);
        setState(() {
          _busy = false;
          _err = m;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) => ShopGate(
    skeleton: (context) =>
        ShopSkeletons.list(context, context.l10n.rtReturnItems),
    builder: (context, data) {
      final l = context.l10n;
      final fmt = context.fmt;
      final type = context.type;
      final o = data.orderOf(widget.orderId);
      final reasons = ref.watch(shopReturnReasonsProvider);
      if (o == null) {
        return ShopNotFound(icon: AppIcon.bag, title: l.spOrderNone);
      }
      final rs = reasons.value;
      return Screen(
        children: [
          AppNavBar(title: l.rtReturnItems, titleAlways: true),
          AppScroll(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (o.returnUntil case final until?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Note(
                          icon: AppIcon.calendar,
                          text: l.rtUntil(fmt.dayMonth(until)),
                        ),
                      ),
                    Text(l.rtWhich, style: type.h3),
                    Gaps.y10,
                    for (final i in o.items) ...[
                      _ItemPick(
                        item: i,
                        value: _qty[i.id] ?? 0,
                        max: i.returnable ?? i.qty,
                        onChanged: (n) => _change(() => _qty[i.id] = n, rs),
                      ),
                      Gaps.y8,
                    ],
                    Gaps.y12,
                    Text(l.rtWhy, style: type.h3),
                    Gaps.y10,
                    if (rs == null && reasons.hasError)
                      AppError(
                        error: reasons.error,
                        onRetry: () =>
                            ref.invalidate(shopReturnReasonsProvider),
                      )
                    else if (rs == null)
                      const SkeletonArea(
                        child: SkeletonList(
                          count: 3,
                          gap: 8,
                          item: SkeletonCard(leading: 0),
                        ),
                      )
                    else ...[
                      for (final r in rs.reasons) ...[
                        RadioCard(
                          on: r.key == _reason,
                          title: r.label,
                          onTap: () => _change(() => _reason = r.key, rs),
                        ),
                        Gaps.y8,
                      ],
                      Gaps.y12,
                      Text(l.rtPhotos, style: type.h3),
                      Gaps.y10,
                      PhotoPicker(
                        value: _photos,
                        max: rs.photosMax,
                        onChanged: (v) => _change(() => _photos = v, rs),
                      ),
                    ],
                    Gaps.y16,
                    Field(
                      label: l.rtNote,
                      child: AppTextArea(controller: _note, maxLength: 500),
                    ),
                    if (_err != null) ...[Gaps.y12, FormError(message: _err)],
                  ],
                ),
              ),
              const EndSpace(small: true),
            ],
          ),
          BottomBar(
            children: [
              Expanded(
                child: AppButton(
                  block: true,
                  loading: _busy,
                  label: l.rtSubmit,
                  onPressed: rs == null ? null : () => _send(rs),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _ItemPick extends StatelessWidget {
  const _ItemPick({
    required this.item,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final OrderItem item;
  final int value, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final type = context.type;
    return Opacity(
      opacity: max > 0 ? 1 : 0.5,
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(18)),
        shadows: cardShadows,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ArtTile(
              category: item.category,
              width: 48,
              height: 48,
              radius: const BorderRadius.all(Radius.circular(12)),
              padding: const EdgeInsets.all(4),
              child: ProductArt(art: item.art, photo: item.photo),
            ),
            Gaps.x10,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fmt.l(item.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.rowTitle,
                  ),
                  Text(
                    '${fmt.l(item.size)} · ×${item.qty}',
                    style: type.rowSub,
                  ),
                ],
              ),
            ),
            if (max > 0)
              QtyStep(
                value: value,
                max: max,
                small: true,
                onChanged: onChanged,
              ),
          ],
        ),
      ),
    );
  }
}

/// The customer's returns.
class ShopReturnsPage extends ConsumerWidget {
  const ShopReturnsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(shopReturnsProvider);
    final list = async.value;
    return Screen(
      children: [
        AppNavBar(title: l.rtMyReturns, titleAlways: true),
        AppScroll(
          onRefresh: () => pullRefresh(context, [shopReturnsProvider.future]),
          children: [
            if (list == null && async.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: AppError(
                  error: async.error,
                  onRetry: () => ref.invalidate(shopReturnsProvider),
                ),
              )
            else if (list == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: SkeletonArea(
                  child: SkeletonList(
                    count: 3,
                    gap: 8,
                    item: SkeletonCard(leading: 44, leadingRadius: 12),
                  ),
                ),
              )
            else if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 30, kGutter, 0),
                child: Empty(
                  icon: AppIcon.undo,
                  title: l.rtNoneT,
                  body: l.rtNoneB,
                ),
              )
            else
              Pad(
                child: Column(
                  children: [
                    for (final r in list) ...[
                      _ReturnRow(
                        ret: r,
                        onTap: () =>
                            context.pushTo(AppRoutes.shopReturnOf(r.id)),
                      ),
                      Gaps.y10,
                    ],
                  ],
                ),
              ),
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

class _ReturnRow extends StatelessWidget {
  const _ReturnRow({required this.ret, required this.onTap});

  final ShopReturn ret;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final r = ret;
    return PressScale(
      scale: 0.985,
      onTap: onTap,
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(20)),
        shadows: cardShadows,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (r.store case final s?)
              StoreLogo(name: s.name, logo: s.logo, size: 42)
            else
              const CssBox(
                width: 42,
                height: 42,
                color: CustomColors.goldSoft,
                radius: BorderRadius.all(Radius.circular(12)),
                alignment: Alignment.center,
                child: Ic(AppIcon.undo, size: 20, color: CustomColors.goldInk),
              ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.rtReturnRef(r.ref), style: type.rowTitle),
                  Text(
                    [
                      if (r.orderRef != null) l.spOrderRef(r.orderRef!),
                      ?r.reasonLabel,
                    ].join(' · '),
                    style: type.rowSub,
                  ),
                  Gaps.y6,
                  ReturnPill(ret: r),
                ],
              ),
            ),
            if (r.refundTotal case final m?)
              Money(m, exact: true, style: type.rowTitle),
          ],
        ),
      ),
    );
  }
}

/// One return: its status, the money back, the shop's and Cleany's
/// answers, the items and photos, its steps; Escalate (within its days)
/// and Cancel when the server allows them.
class ShopReturnPage extends ConsumerStatefulWidget {
  const ShopReturnPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ShopReturnPage> createState() => _ReturnPageState();
}

class _ReturnPageState extends ConsumerState<ShopReturnPage> {
  bool _busy = false;

  Future<void> _escalate() async {
    final l = context.l10n;
    final note = TextEditingController();
    final ok = await showSheet<bool>(
      context,
      label: l.rtEscalate,
      builder: (context, close) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: l.rtEscalate, onClose: () => close(false)),
          SheetBody(
            gap: 10,
            children: [
              Field(
                label: l.rtEscalateNote,
                child: AppTextArea(controller: note, maxLength: 500),
              ),
              AppButton(
                block: true,
                variant: ButtonVariant.ink,
                label: l.rtEscalate,
                onPressed: () => close(true),
              ),
            ],
          ),
        ],
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (ok != true || !mounted) return;
    await _act(
      () => ref
          .read(shopRepositoryProvider)
          .escalateReturn(widget.id, note: text.isEmpty ? null : text),
      l.rtEscalated,
    );
  }

  Future<void> _cancel() async {
    final l = context.l10n;
    final ok = await showConfirm(
      context,
      title: l.rtCancelT,
      message: l.rtCancelB,
      confirmLabel: l.rtCancel,
      cancelLabel: l.rtKeep,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _act(
      () => ref.read(shopRepositoryProvider).cancelReturn(widget.id),
      l.rtCancelled,
    );
  }

  Future<void> _act(Future<dynamic> Function() call, String done) async {
    setState(() => _busy = true);
    final r = await call();
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.errorOrNull case final e?) {
      AppToast.error(context.shopError(e));
      return;
    }
    AppToast.show(done);
    ref
      ..invalidate(shopReturnProvider(widget.id))
      ..invalidate(shopReturnsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final async = ref.watch(shopReturnProvider(widget.id));
    final r = async.value;
    if (r == null) {
      if (async.hasError && !async.isLoading) {
        return Screen(
          children: [
            const AppNavBar(),
            Expanded(
              child: AppError(
                error: async.error,
                onRetry: () => ref.invalidate(shopReturnProvider(widget.id)),
              ),
            ),
          ],
        );
      }
      return ShopSkeletons.list(context, l.rtMyReturns);
    }
    return Screen(
      children: [
        AppNavBar(title: l.rtReturnRef(r.ref), titleAlways: true),
        AppScroll(
          onRefresh: () =>
              pullRefresh(context, [shopReturnProvider(widget.id).future]),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          [
                            if (r.orderRef != null) l.spOrderRef(r.orderRef!),
                            ?r.reasonLabel,
                          ].join(' · '),
                          style: type.rowSub,
                        ),
                      ),
                      ReturnPill(ret: r),
                    ],
                  ),
                  if (r.refundTotal case final m?) ...[
                    Gaps.y12,
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(l.rtMoneyBack, style: type.h3),
                              ),
                              Money(m, exact: true, style: type.h3),
                            ],
                          ),
                          if (r.refundMethod == 'cash')
                            Text(l.rtMoneyCash, style: type.rowSub),
                          if ((r.refundFee ?? 0) > 0)
                            Text(
                              l.rtDeliveryBack(fmt.money(r.refundFee!)),
                              style: type.rowSub,
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (r.driverName case final name?) ...[
                    Gaps.y12,
                    Note(icon: AppIcon.truck, text: l.rtCollector(name)),
                  ],
                  if (r.shopReason != null || r.shopAccepted != null) ...[
                    Gaps.y12,
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.rtShopDecision, style: type.rowSub),
                          Text(
                            r.shopReason ?? r.statusLabel ?? r.status,
                            style: type.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (r.escalated) ...[
                    Gaps.y12,
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.rtCleanyDecision, style: type.rowSub),
                          Text(
                            r.cleanyDecision ?? l.rtWithCleany,
                            style: type.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (r.items.isNotEmpty) ...[
                    Gaps.y12,
                    _Card(
                      child: Column(
                        children: [
                          for (final i in r.items)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${i.qty} × ${i.name}',
                                      style: type.body,
                                    ),
                                  ),
                                  if (i.total case final t?)
                                    Money(t, exact: true, style: type.body),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (r.photos.isNotEmpty) ...[
                    Gaps.y12,
                    RemoteFilesCard(title: l.rtPhotos, files: r.photos),
                  ],
                  if (r.history.isNotEmpty) ...[
                    Gaps.y12,
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.rtUpdates, style: type.h3),
                          Gaps.y8,
                          for (final h in r.history)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(h.label, style: type.body),
                                  ),
                                  Text(context.when(h.at), style: type.rowSub),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (r.canEscalate) ...[
                    Gaps.y16,
                    if (r.escalateUntil case final until?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          l.rtEscalateUntil(fmt.dayMonth(until)),
                          style: type.rowSub,
                        ),
                      ),
                    AppButton(
                      block: true,
                      variant: ButtonVariant.ink,
                      icon: AppIcon.shield,
                      label: l.rtEscalate,
                      loading: _busy,
                      onPressed: _escalate,
                    ),
                  ],
                  if (r.canCancel) ...[
                    Gaps.y8,
                    AppButton(
                      block: true,
                      variant: ButtonVariant.soft,
                      icon: AppIcon.xcircle,
                      label: l.rtCancel,
                      loading: _busy,
                      onPressed: _cancel,
                    ),
                  ],
                ],
              ),
            ),
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(20)),
    shadows: cardShadows,
    padding: const EdgeInsets.all(14),
    child: child,
  );
}
