import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/offline_recovery.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../catalog/presentation/booking_start.dart';
import '../providers/bookings_list_providers.dart';
import '../widgets/booking_parts.dart';
import '../widgets/bookings_skeletons.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../../app/providers/refresh_actions.dart';

/// The Bookings tab: Upcoming, Active, Past.
class BookingsPage extends ConsumerStatefulWidget {
  const BookingsPage({super.key});

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  String? _tab;

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final data = ref.watch(bookingDataProvider);
    final known = ref.watch(visitorKnownProvider);
    // What it waits on failed (offline start: the catalogue, then the
    // repository): the shared error, not a shimmer for ever (QA).
    final failed = data == null ? bookingLoadError(ref) : null;
    // Only the open tab is read (`GET /bookings?tab=`); the badges are the
    // server's `counts`, which every page brings.
    final counts = data?.repo.tabCounts;
    final cur = _tab ?? ((counts?['active'] ?? 0) > 0 ? 'active' : 'upcoming');
    final tabs = {if (signedIn) cur: ref.watch(bookingsTabProvider(cur))};
    final l = context.l10n;
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(back: false, title: l.tabBookings, scrolled: scrolled),
          if (!signedIn && known)
            _guest(context)
          else if (failed != null)
            AppScroll(
              onRefresh: () => refreshBookings(context),
              children: [
                LargeTitleFlush(l.tabBookings),
                AppError(
                  error: failed,
                  onRetry: () => retryFailed(
                    ProviderScope.containerOf(context, listen: false),
                  ),
                ),
              ],
            )
          else if (data == null || !known)
            AppScroll(
              onRefresh: () => refreshBookings(context),
              children: [
                LargeTitleFlush(l.tabBookings),
                const BookingsListSkeleton(),
              ],
            )
          else
            AppScroll(
              onRefresh: () => refreshBookings(context),
              children: [
                NowTicker(
                  every: const Duration(minutes: 1),
                  builder: (context) =>
                      _body(context, data, cur, tabs[cur], counts),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _guest(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return AppScroll(
      onRefresh: () => refreshBookings(context),
      children: [
        LargeTitleFlush(l.tabBookings),
        Gaps.y18,
        Pad(
          child: FadeUp(
            duration: const Duration(milliseconds: 400),
            child: CssBox(
              color: CustomColors.card,
              radius: const BorderRadius.all(Radius.circular(26)),
              border: Border.all(color: CustomColors.line),
              shadows: Shadows.sh1,
              padding: const EdgeInsets.fromLTRB(21, 27, 21, 21),
              child: Column(
                children: [
                  CssBox(
                    width: 64,
                    height: 64,
                    color: CustomColors.goldSoft,
                    radius: const BorderRadius.all(Radius.circular(22)),
                    shadows: const [CssShadow.line(CustomColors.goldLine)],
                    alignment: Alignment.center,
                    child: const Ic(
                      AppIcon.bookings,
                      size: 30,
                      color: CustomColors.goldInk,
                    ),
                  ),
                  Gaps.y10,
                  Text(
                    l.guestBookingsT,
                    textAlign: TextAlign.center,
                    style: type.h3,
                  ),
                  Gaps.y10,
                  Text(
                    l.guestBookingsB,
                    textAlign: TextAlign.center,
                    style: type.small.copyWith(color: CustomColors.ink3),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      block: true,
                      iconEnd: AppIcon.arrow,
                      label: l.signInOrCreate,
                      onPressed: () {
                        ref
                            .read(pendingLinkProvider.notifier)
                            .keep(AppRoutes.bookingsTab);
                        context.pushTo('${AppRoutes.authGate}?reason=bookings');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Gaps.y14,
        Pad(
          child: AppButton(
            block: true,
            variant: ButtonVariant.soft,
            iconEnd: AppIcon.arrow,
            label: l.browseServices,
            onPressed: () => startBooking(context),
          ),
        ),
        const EndSpace(),
      ],
    );
  }

  /// Each tab is its own paged list (`GET /bookings?tab=`): the open one,
  /// its next page as it scrolls down; the badges are the server's
  /// [counts] per tab.
  Widget _body(
    BuildContext context,
    BookingData data,
    String cur,
    AsyncValue<PaginatedState<Booking>>? async,
    Map<String, int>? counts,
  ) {
    final l = context.l10n;
    // Not read yet: a skeleton, not "no bookings".
    if (async == null || (!async.hasValue && !async.hasError)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LargeTitleFlush(l.tabBookings),
          const BookingsListSkeleton(),
        ],
      );
    }
    int? count(String k) {
      final n = counts?[k];
      return n == null || n == 0 ? null : n;
    }

    final page = async.value;
    // The freshest copy of each row (its detail may have come in since).
    final list = [
      for (final b in page?.items ?? const <Booking>[])
        data.repo.peek(b.id) ?? b,
    ];
    final error = async.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LargeTitleFlush(l.tabBookings),
        Gaps.y14,
        Pad(
          child: Seg<String>(
            value: cur,
            onChanged: (v) => setState(() => _tab = v),
            options: [
              SegOption(
                value: 'upcoming',
                label: l.bkTabUpcoming,
                count: count('upcoming'),
              ),
              SegOption(
                value: 'active',
                label: l.bkTabActive,
                count: count('active'),
              ),
              SegOption(
                value: 'past',
                label: l.bkTabPast,
                count: count('past'),
              ),
            ],
          ),
        ),
        Gaps.y18,
        Pad(
          child: Column(
            key: ValueKey(cur),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: page == null
                ? [
                    AppError(
                      message: error is AppException
                          ? error.message
                          : l.somethingWentWrong,
                      onRetry: () => ref.invalidate(bookingsTabProvider(cur)),
                    ),
                  ]
                : list.isEmpty
                ? [
                    Empty(
                      icon: cur == 'active' ? AppIcon.walk : AppIcon.sparkle,
                      title: context.t('no_${cur}_t'),
                      body: context.t('no_${cur}_b'),
                      action: cur == 'active'
                          ? null
                          : AppButton(
                              size: ButtonSize.md,
                              icon: AppIcon.search,
                              label: l.searchT,
                              onPressed: () =>
                                  context.goTab(AppRoutes.searchTab),
                            ),
                    ),
                  ]
                : [
                    for (final (i, b) in list.indexed) ...[
                      if (i > 0) Gaps.y12,
                      FadeUp(
                        key: ValueKey(b.id),
                        duration: const Duration(milliseconds: 450),
                        // The first page staggers in; later ones at once.
                        delay: Duration(milliseconds: i < 20 ? i * 40 : 0),
                        child: BookingCard(b: b, data: data),
                      ),
                    ],
                    LoadMoreFooter.of(
                      page,
                      onLoadMore: () => ref
                          .read(bookingsTabProvider(cur).notifier)
                          .loadMore(),
                    ),
                  ],
          ),
        ),
        const EndSpace(),
      ],
    );
  }
}
