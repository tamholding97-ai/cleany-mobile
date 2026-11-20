import 'package:flutter/material.dart';

import '../../../../app/providers/payment_methods_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/entities/account_entities.dart';
import '../providers/account_providers.dart';
import '../widgets/booking_text.dart';
import '../widgets/profile_parts.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// `payIconOf`: how it was actually paid, once it is.
AppIcon payIconOf(AccountPayment p) {
  if (p.status == 'paid' && p.paidVia != null) return AppIcon.card;
  return switch (p.method) {
    'online' || 'card_on_site' => AppIcon.card,
    'pay_link' => AppIcon.link,
    _ => AppIcon.cash,
  };
}

/// The prototype's `Payments`.
class PaymentsPage extends ConsumerWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final paymentsAsync = ref.watch(paymentsListProvider);
    final bookingsAsync = ref.watch(accountBookingsProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final paged = paymentsAsync.value;
    final payments = paged?.items;
    final bookings = bookingsAsync.value;
    final catalog = catalogAsync.value;
    final byId = {
      for (final b in bookings ?? const <AccountBooking>[]) b.id: b,
    };
    final ready = payments != null && bookings != null && catalog != null;
    return Screen(
      children: [
        AppNavBar(title: l.paymentsReceipts, titleAlways: true),
        AppScroll(
          onRefresh: () => pullRefresh(context, [paymentsListProvider.future]),
          children: [
            if (!ready &&
                !paymentsAsync.hasError &&
                !bookingsAsync.hasError &&
                !catalogAsync.hasError)
              const SkeletonArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                  child: SkeletonGroup(rows: 4, trail: true),
                ),
              ),
            if (!ready)
              if (failureOf([paymentsAsync, bookingsAsync, catalogAsync])
                  case final e?)
                LoadFailed(error: e),
            if (ready)
              GapColumn(
                gap: 8,
                padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                children: [
                  if (payments.isEmpty)
                    Empty(
                      icon: AppIcon.receipt,
                      title: l.noPaymentsT,
                      body: l.noPaymentsB,
                    )
                  else
                    AppGroup(
                      children: [
                        for (final p in payments)
                          // A Cleany Shop order (QA A9: left out).
                          if (p.shopOrderId case final order?)
                            AppRow(
                              icon: AppIcon.bag,
                              title: l.payShopOrder,
                              subWidget: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text.rich(
                                  TextSpan(
                                    style: type.rowSub,
                                    children: [
                                      TextSpan(
                                        text:
                                            '${fmt.dateYear(p.paidAt ?? p.collectedAt ?? p.createdAt)}'
                                            ' · ',
                                      ),
                                      TextSpan(
                                        text: (p.ref ?? '').replaceAll(
                                          '-',
                                          '‑',
                                        ),
                                        style: CustomTextStyles.tabular(
                                          type.rowSub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              trail: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Money(
                                    p.amount,
                                    exact: true,
                                    style: CustomTextStyles.tabular(
                                      type
                                          .bodyFont(size: 14, weight: 700)
                                          .copyWith(color: CustomColors.ink),
                                    ),
                                  ),
                                  Gaps.y4,
                                  PayPill(status: p.status),
                                ],
                              ),
                              onTap: () =>
                                  context.pushTo(AppRoutes.shopOrderOf(order)),
                            )
                          else if (byId[p.bookingId] case final b?)
                            AppRow(
                              icon: payIconOf(p),
                              title: b.visitShort(fmt),
                              subWidget: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text.rich(
                                  TextSpan(
                                    style: type.rowSub,
                                    children: [
                                      TextSpan(
                                        text:
                                            '${fmt.dateYear(p.paidAt ?? p.collectedAt ?? p.createdAt)}'
                                            ' · '
                                            '${fmt.l(catalog.companyById(b.providerId).name)}'
                                            ' · ',
                                      ),
                                      TextSpan(
                                        text: b.ref.replaceAll('-', '‑'),
                                        style: CustomTextStyles.tabular(
                                          type.rowSub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              trail: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Money(
                                    p.amount,
                                    exact: true,
                                    style: CustomTextStyles.tabular(
                                      type
                                          .bodyFont(size: 14, weight: 700)
                                          .copyWith(color: CustomColors.ink),
                                    ),
                                  ),
                                  Gaps.y4,
                                  PayPill(status: p.status),
                                ],
                              ),
                              onTap: () => context.pushTo(
                                p.receiptNo != null
                                    ? AppRoutes.receiptOf(p.id)
                                    : AppRoutes.bookingOf(p.bookingId),
                              ),
                            ),
                      ],
                    ),
                  if (paged != null && payments.isNotEmpty)
                    LoadMoreFooter.of(
                      paged,
                      onLoadMore: () =>
                          ref.read(paymentsListProvider.notifier).loadMore(),
                    ),
                  // Card details only matter when cards are taken (cash only
                  // for now).
                  if (!ref.watch(cashOnlyProvider))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                      child: Text(
                        l.cardsNote,
                        style: type.tiny.copyWith(color: CustomColors.ink3),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
