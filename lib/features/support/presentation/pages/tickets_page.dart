import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../profile/domain/entities/account_entities.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../domain/entities/support_entities.dart';
import '../providers/support_providers.dart';
import '../widgets/ticket_parts.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `Tickets`.
class TicketsPage extends ConsumerWidget {
  const TicketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The request types' names (the titles) rebuild the page when in.
    ref.watch(supportRequestTypesProvider);
    final l = context.l10n;
    final async = ref.watch(supportStoreProvider);
    final page = async.value;
    final list = page?.items;
    final bookings = ref.watch(accountBookingsProvider).value ?? const [];
    return Screen(
      children: [
        AppNavBar(
          title: l.myRequests,
          titleAlways: true,
          right: AppIconButton(
            icon: AppIcon.plus,
            label: l.sendRequest,
            onPressed: () => context.pushTo(AppRoutes.newTicket),
          ),
        ),
        AppScroll(
          onRefresh: () => pullRefresh(context, [supportStoreProvider.future]),
          children: [
            if (list == null && async.isLoading)
              const SkeletonArea(
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: SkeletonList(
                    count: 3,
                    gap: 8,
                    item: SkeletonCard(leading: 0, lines: 3),
                  ),
                ),
              ),
            if (list == null)
              if (failureOf([async]) case final e?) LoadFailed(error: e),
            if (list != null)
              GapColumn(
                gap: 8,
                padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                children: [
                  if (list.isEmpty)
                    Empty(
                      icon: AppIcon.chat,
                      title: l.noRequestsT,
                      body: l.noRequestsB,
                    )
                  else ...[
                    for (final t in list)
                      _TicketCard(ticket: t, bookings: bookings),
                    LoadMoreFooter.of(
                      page!,
                      onLoadMore: () =>
                          ref.read(supportStoreProvider.notifier).loadMore(),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// `.ticket-card`.
class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.bookings});

  final Ticket ticket;
  final List<AccountBooking> bookings;

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final type = context.type;
    final muted = type.small.copyWith(color: CustomColors.ink3);
    final b = bookings.where((x) => x.id == t.bookingId).firstOrNull;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.pushTo(AppRoutes.ticketOf(t.id)),
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: CustomColors.line),
        shadows: Shadows.sh1,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t.ref,
                  style: CustomTextStyles.tabular(
                    type.tiny.copyWith(color: CustomColors.ink3),
                  ),
                ),
                TicketPill(status: t.status),
              ],
            ),
            Gaps.y6,
            Text(ticketTitle(context, t), style: type.body.weight(600)),
            Text(
              '${context.fmt.dayMonth(t.createdAt)}'
              '${b != null ? ' · ${b.ref}' : ''}'
              '${t.shopOrderRef != null ? ' · ${t.shopOrderRef}' : ''}',
              style: muted,
            ),
            if (t.hasReply)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  context.l10n.tkNewReply,
                  style: type.tiny
                      .weight(700)
                      .copyWith(color: CustomColors.goldInk),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
