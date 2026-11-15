import 'package:flutter/material.dart';

import '../../../../app/providers/api_mode_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import '../widgets/booking_parts.dart';
import '../widgets/bookings_skeletons.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `/receipts/:id`; the id is the payment's.
class ReceiptPage extends ConsumerWidget {
  const ReceiptPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    final p = data?.repo.paymentById(id);
    final b = p == null ? null : data!.repo.bookingOfPayment(p);
    final l = context.l10n;
    if (data == null || (p == null && !data.repo.loaded)) {
      // `list()` starts the first read, payments come with it.
      data?.repo.list();
      return BookingDetailSkeleton(title: l.receipt);
    }
    if (p == null || b == null) {
      return Screen(
        children: [
          const AppNavBar(),
          Empty(title: l.notFound),
        ],
      );
    }
    final type = context.type;
    final fmt = context.fmt;
    final paidAt = msToDate(p.paidAt ?? p.collectedAt ?? p.createdAt);
    final refunded = p.refunds
        .where((r) => r.status == 'done')
        .fold<double>(0, (s, r) => s + r.amount);
    // Everything paid for the visit (the server's `money.collected`: QA r4
    // 100 + 20 + 30 showed 30), else this payment.
    final collected = b.money?.collected;
    final paid = collected != null && collected > 0 ? collected : p.amount;
    final net = paid - refunded;
    final price = b.price;
    final hasCard = p.card?.last4 != null;
    final team = data.repo
        .teamOf(b)
        .where((e) => e.id == p.collectedBy)
        .map((e) => fmt.l(e.name))
        .firstOrNull;
    Widget monoV(String s) => Builder(
      builder: (context) =>
          Text(s, style: mono(DefaultTextStyle.of(context).style)),
    );
    return Screen(
      children: [
        AppNavBar(title: l.receipt, sub: p.receiptNo, titleAlways: true),
        AppScroll(
          onRefresh: () => refreshBookings(context),
          children: [
            Pad(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CustomPaint(
                  foregroundPainter: const _ReceiptEdge(),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CssBox(
                      color: CustomColors.card,
                      radius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      shadows: Shadows.sh2,
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Logo(height: 34, tone: LogoTone.ink),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(l.receipt, style: context.tinyMuted),
                                  Text(
                                    p.receiptNo ?? '',
                                    style: mono(
                                      context.tinyMuted
                                          .weight(700)
                                          .copyWith(color: CustomColors.ink),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          _Dashed(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 22, 0, 18),
                              child: Column(
                                children: [
                                  Text(
                                    refunded > 0
                                        ? l.amountAfterRefund
                                        : l.amountPaid,
                                    style: context.tinyMuted,
                                  ),
                                  Gaps.y6,
                                  Money(
                                    net < 0 ? 0 : net,
                                    exact: true,
                                    style: type.displayFont(
                                      size: 36,
                                      weight: 700,
                                      em: -0.03,
                                      color: CustomColors.ink,
                                    ),
                                  ),
                                  Gaps.y6,
                                  PayPill(status: p.status),
                                ],
                              ),
                            ),
                          ),
                          _Dashed(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  KV(
                                    k: l.date,
                                    v: '${fmt.dateYear(paidAt)} · ${fmt.time(paidAt)}',
                                  ),
                                  // Each cash collection when it was paid
                                  // in parts (QA A9).
                                  if (p.parts.length > 1) ...[
                                    KV(
                                      k: l.rcptPaidParts(p.parts.length),
                                      v: '',
                                    ),
                                    for (final x in p.parts)
                                      KV(
                                        k:
                                            '${fmt.dateYear(msToDate(x.at))} · '
                                            '${fmt.time(msToDate(x.at))}',
                                        child: Money(x.amount, exact: true),
                                      ),
                                  ],
                                  KV(k: l.bookingRef, child: monoV(b.ref)),
                                  KV(
                                    k: l.providedBy,
                                    v: companyName(context, data, b),
                                  ),
                                  KV(
                                    k: l.paymentMethod,
                                    v: hasCard
                                        ? '${p.card!.brand} •••• ${p.card!.last4}'
                                        : isAfterVisit(p.method)
                                        ? laterLabel(context, p.method)
                                        : l.paidOnline,
                                  ),
                                  if (p.txn != null)
                                    KV(k: l.transaction, child: monoV(p.txn!)),
                                  if (p.collectedAt != null)
                                    KV(k: l.collectedLabel, v: team ?? ''),
                                ],
                              ),
                            ),
                          ),
                          _Dashed(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      visitName(context, data.catalog, b),
                                      style: context.strong,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      b.tentative
                                          ? whenFull(context, b)
                                          : '${fmt.dateLong(b.startAt)} · '
                                                '${fmt.timeRange(b.startAt, b.endAt)}',
                                      style: context.tinyMuted,
                                    ),
                                  ),
                                  if (price != null)
                                    if (price.kind == 'estimate')
                                      EstimateLines(price: price, settled: true)
                                    else ...[
                                      PriceLines(
                                        price: price,
                                        catalog: data.catalog,
                                      ),
                                      if (price.supplies != 0)
                                        KV(
                                          k: l.kvSuppliesShort,
                                          child: Money(
                                            price.supplies,
                                            exact: true,
                                          ),
                                        ),
                                      if (price.discount != null)
                                        KV(
                                          k: context.t(
                                            'kv_discount_${price.discount!.kind}',
                                            {'pct': price.discount!.pct},
                                          ),
                                          kind: KvKind.discount,
                                          v: '−${fmt.money(price.discount!.amount, exact: true)}',
                                        ),
                                      if (price.tax != 0)
                                        KV(
                                          k: l.kvTax,
                                          child: Money(price.tax, exact: true),
                                        ),
                                      KV(
                                        k: price.kind == 'quote'
                                            ? l.bfQuoteTotal
                                            : price.lines.length > 1
                                            ? l.totalVisit
                                            : l.total,
                                        kind: KvKind.total,
                                        child: Money(price.total, exact: true),
                                      ),
                                    ],
                                  if (b.customer?.type == 'business' &&
                                      (b.customer?.company ?? '').isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        (b.customer!.taxNumber).isNotEmpty
                                            ? l.bfCompanyLine(
                                                b.customer!.company,
                                                b.customer!.taxNumber,
                                              )
                                            : b.customer!.company,
                                        style: context.tinyMuted,
                                      ),
                                    ),
                                  if (refunded > 0)
                                    KV(
                                      k: l.refunded,
                                      kind: KvKind.discount,
                                      v: '−${fmt.money(refunded, exact: true)}',
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            // The receipt's own seller (the API's); the
                            // sample's office in sample mode.
                            child:
                                ref.watch(useApiProvider) &&
                                    p.receiptNo != null &&
                                    !p.receiptRead
                                // The seller while the receipt loads.
                                ? const Center(
                                    child: SizedBox(
                                      width: 180,
                                      child: SkeletonLines(
                                        lines: 2,
                                        height: 10,
                                      ),
                                    ),
                                  )
                                : ref.watch(useApiProvider)
                                ? _Foot(
                                    via: false,
                                    seller: p.sellerName == null
                                        ? null
                                        : fmt.l(p.sellerName),
                                    lines: [?p.sellerAddress, ?p.sellerPhone],
                                  )
                                : _Foot(
                                    via: b.providerId != 'cleany',
                                    seller: 'Cleany Facility Services W.L.L.',
                                    lines: [
                                      fmt.l(supportAddress),
                                      '$supportPhone · $supportEmail',
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.via, required this.seller, required this.lines});

  final bool via;
  final String? seller;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final s = type.bodyFont(
      size: 12,
      height: type.baseHeight,
      color: CustomColors.ink3,
    );
    return Column(
      children: [
        if (via) ...[
          Text(context.l10n.bookedVia, textAlign: TextAlign.center, style: s),
          const SizedBox(height: 2),
        ],
        if (seller != null)
          Text(
            seller!,
            textAlign: TextAlign.center,
            style: s.weight(700).copyWith(color: CustomColors.ink2),
          ),
        for (final line in lines) ...[
          const SizedBox(height: 2),
          Text(line, textAlign: TextAlign.center, style: s),
        ],
      ],
    );
  }
}

/// `.rc-sec`'s dashed bottom rule.
class _Dashed extends StatelessWidget {
  const _Dashed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: const _DashBottom(), child: child);
}

class _DashBottom extends CustomPainter {
  const _DashBottom();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = CustomColors.line2
      ..strokeWidth = 1;
    final y = size.height - 0.5;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _DashBottom oldDelegate) => false;
}

/// `.receipt::after`: the torn paper edge.
class _ReceiptEdge extends CustomPainter {
  const _ReceiptEdge();

  @override
  void paint(Canvas canvas, Size size) {
    const h = 10.0;
    final top = size.height - h;
    final paint = Paint()..color = CustomColors.card;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, top, size.width, h));
    final hole = Path()..fillType = PathFillType.evenOdd;
    hole.addRect(Rect.fromLTWH(0, top, size.width, h));
    for (double x = 10; x < size.width + 20; x += 20) {
      hole.addOval(Rect.fromCircle(center: Offset(x, top + 10), radius: 7.25));
    }
    canvas.drawPath(hole, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ReceiptEdge oldDelegate) => false;
}
