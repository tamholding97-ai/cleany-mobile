import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/booking_start.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../domain/entities/inbox_entities.dart';
import '../notification_target.dart';
import '../providers/inbox_providers.dart';
import '../widgets/feed_card.dart';
import '../widgets/notif_text.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `Notifications`: the bell's two parts.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key, this.part});

  final String? part;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  String? _tab;
  String _filter = 'all';

  /// `useNow(60000)`: keeps "5 min ago" honest while the page is open.
  late final Timer _tick = Timer.periodic(
    const Duration(minutes: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  void _open(AppNotification n) {
    ref.read(inboxStoreProvider.notifier).read(n.id);
    // The same target as a tapped push (`push_tap_provider.dart`).
    final to = notificationTarget(n);
    if (to != null) {
      to.tab ? context.goTab(to.location) : context.pushTo(to.location);
    } else if (n.kind.startsWith('promo') || n.kind == 'welcome') {
      startBooking(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final inbox = ref.watch(inboxStoreProvider);
    final state = inbox.value;
    if (state == null) {
      if (!inbox.isLoading) {
        // Offline: the shared error with Retry, not an empty page (QA).
        return inbox.hasError
            ? LoadFailedScreen(error: inbox.error!, title: l.notificationsT)
            : const Screen(children: [AppNavBar()]);
      }
      return PageSkeleton(
        title: l.notificationsT,
        sub: false,
        children: const [
          Padding(
            padding: EdgeInsets.only(top: 14),
            child: SkeletonChips(widths: [52, 96, 80, 88]),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(kGutter, 22, kGutter, 8),
            child: Skeleton(width: 70, height: 11, radius: 6),
          ),
          SkeletonList(
            count: 5,
            gap: 8,
            item: SkeletonCard(
              leading: 40,
              padding: EdgeInsets.fromLTRB(17, 15, 15, 15),
            ),
          ),
        ],
      );
    }
    // No feed (none showing now): the notifications on their own.
    final tab = !state.hasFeed
        ? 'notifs'
        : _tab ??=
              widget.part ??
              (!signedIn || (state.unread == 0 && state.fresh > 0)
                  ? 'updates'
                  : 'notifs');
    Widget tabs() => Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
      child: Seg<String>(
        value: tab,
        onChanged: (v) => setState(() => _tab = v),
        options: [
          SegOption(
            value: 'notifs',
            label: l.inboxNotifs,
            count: state.unread > 0 ? state.unread : null,
          ),
          SegOption(
            value: 'updates',
            label: l.inboxUpdates,
            count: state.fresh > 0 ? state.fresh : null,
          ),
        ],
      ),
    );
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) {
        final markAll = tab == 'notifs' && signedIn && state.unread > 0
            ? LinkButton(
                label: l.markAllRead,
                fontSize: 13.5,
                onPressed: () =>
                    ref.read(inboxStoreProvider.notifier).readAll(),
              )
            : null;
        return Screen(
          children: [
            AppNavBar(
              title: l.notificationsT,
              scrolled: scrolled,
              right: scrolled ? markAll : null,
            ),
            AppScroll(
              onRefresh: () =>
                  pullRefresh(context, [inboxStoreProvider.future]),
              children: [
                PageTitle(l.notificationsT, trailing: markAll),
                if (state.hasFeed) tabs(),
                if (tab == 'updates')
                  _UpdatesFeed(state: state)
                else if (!signedIn)
                  const _GuestNotifs()
                else
                  _Inbox(
                    state: state,
                    filter: _filter,
                    onFilter: (v) => setState(() => _filter = v),
                    onOpen: _open,
                  ),
                if (tab == 'updates' || signedIn) const EndSpace(small: true),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _GuestNotifs extends ConsumerWidget {
  const _GuestNotifs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
      child: FadeUp(
        duration: const Duration(milliseconds: 400),
        child: CssBox(
          color: CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(26)),
          border: Border.all(color: CustomColors.line),
          shadows: Shadows.sh1,
          padding: const EdgeInsets.fromLTRB(21, 27, 21, 21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CssBox(
                  width: 64,
                  height: 64,
                  color: CustomColors.goldSoft,
                  radius: const BorderRadius.all(Radius.circular(22)),
                  shadows: const [CssShadow.line(CustomColors.goldLine)],
                  alignment: Alignment.center,
                  child: const Ic(
                    AppIcon.bell,
                    size: 30,
                    color: CustomColors.goldInk,
                  ),
                ),
              ),
              Gaps.y10,
              Text(l.guestNotifsT, textAlign: TextAlign.center, style: type.h3),
              Gaps.y10,
              Text(
                l.guestNotifsB,
                textAlign: TextAlign.center,
                style: type.small.copyWith(color: CustomColors.ink3),
              ),
              const SizedBox(height: 16),
              AppButton(
                block: true,
                iconEnd: AppIcon.arrow,
                label: l.signInOrCreate,
                onPressed: () => askToSignIn(
                  context,
                  ref,
                  path: AppRoutes.notifications,
                  reason: 'notifications',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Inbox extends ConsumerWidget {
  const _Inbox({
    required this.state,
    required this.filter,
    required this.onFilter,
    required this.onOpen,
  });

  final InboxState state;
  final String filter;
  final ValueChanged<String> onFilter;
  final ValueChanged<AppNotification> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bookings = ref.watch(accountBookingsProvider).value ?? const [];
    final catalog = ref.watch(catalogProvider).value;
    final all = state.items;
    final list = all
        .where((n) => filter == 'all' || n.category == filter)
        .toList();
    final today = Fmt.qatarDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    bool isOn(AppNotification n, DateTime d) => Fmt.qatarDay(n.at) == d;
    final groups = <(String, List<AppNotification>)>[
      (l.today, list.where((n) => isOn(n, today)).toList()),
      (l.yesterday, list.where((n) => isOn(n, yesterday)).toList()),
      (
        l.earlier,
        list.where((n) => Fmt.qatarDay(n.at).isBefore(yesterday)).toList(),
      ),
    ].where((g) => g.$2.isNotEmpty).toList();
    final filters = [
      'all',
      'bookings',
      if (all.any((n) => n.kind.startsWith('shop_'))) 'shop',
      'support',
      'offers',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 2),
          child: ChipsRow(
            scroll: true,
            bleed: false,
            children: [
              for (final k in filters)
                AppChip(
                  label: context.t('nf_$k'),
                  on: filter == k,
                  onTap: () => onFilter(k),
                ),
            ],
          ),
        ),
        if (groups.isEmpty)
          Empty(icon: AppIcon.bell, title: l.noUpdatesT, body: l.noUpdatesB)
        else
          for (final g in groups)
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupLabel(g.$1),
                  GapColumn(
                    gap: 8,
                    padding: const EdgeInsets.symmetric(horizontal: kGutter),
                    children: [
                      for (final n in g.$2)
                        _NotifRow(
                          n: n,
                          text: describeNotif(
                            context,
                            n,
                            bookings: bookings,
                            catalog: catalog,
                          ),
                          onTap: () => onOpen(n),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        // Older notifications, page by page as the end comes into view.
        if (all.isNotEmpty)
          _More(
            cursor: state.itemsPage,
            onLoadMore: () =>
                ref.read(inboxStoreProvider.notifier).loadMoreNotifs(),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.pushTo(AppRoutes.notifPrefs),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Ic(AppIcon.bell, size: 14, color: CustomColors.ink),
                    Gaps.x4,
                    Text(
                      l.manageNotifications,
                      style: context.type.linkBtn.copyWith(
                        color: CustomColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// `.notif`. Its padding is physical in the CSS: 16 on the left in both
/// directions, while the unread dot follows the reading direction.
class _NotifRow extends StatelessWidget {
  const _NotifRow({required this.n, required this.text, required this.onTap});

  final AppNotification n;
  final NotifText text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final unread = !n.read;
    final (bg, fg) = switch (n.category) {
      'bookings' => (CustomColors.infoSoft, CustomColors.info),
      'offers' => (CustomColors.goldSoft, CustomColors.goldInk),
      'support' => (CustomColors.okSoft, CustomColors.ok),
      _ => (CustomColors.paper2, CustomColors.ink2),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        children: [
          CssBox(
            color: unread ? const Color(0xFFFFFAF0) : CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(
              color: unread ? const Color(0x61C9A86A) : CustomColors.line,
            ),
            padding: const EdgeInsets.fromLTRB(17, 15, 15, 15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CssBox(
                  width: 40,
                  height: 40,
                  color: bg,
                  radius: const BorderRadius.all(Radius.circular(13)),
                  alignment: Alignment.center,
                  child: Ic(text.icon, size: 20, color: fg),
                ),
                Gaps.x12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              text.title,
                              style: type.bodyFont(
                                size: 14.5,
                                weight: 600,
                                height: 1.3,
                                color: CustomColors.ink,
                              ),
                            ),
                          ),
                          Gaps.x10,
                          Text(
                            context.ago(n.at),
                            style: type.tiny.copyWith(color: CustomColors.ink3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text.body,
                        style: type.bodyFont(
                          size: 13.5,
                          height: 1.45,
                          color: CustomColors.ink2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (unread)
            PositionedDirectional(
              start: 5,
              top: 0,
              bottom: 0,
              child: Center(
                child: Semantics(
                  label: context.l10n.unread,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: CustomColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// `UpdatesFeed`: offers, news and tips.
class _UpdatesFeed extends ConsumerStatefulWidget {
  const _UpdatesFeed({required this.state});

  final InboxState state;

  @override
  ConsumerState<_UpdatesFeed> createState() => _UpdatesFeedState();
}

class _UpdatesFeedState extends ConsumerState<_UpdatesFeed> {
  String _filter = 'all';

  /// Items newer than the last visit keep "New" while the list is open.
  late final DateTime _seenAt = widget.state.feedSeenAt;
  Timer? _mark;

  @override
  void initState() {
    super.initState();
    _seenAt;
    _mark = Timer(
      const Duration(milliseconds: 900),
      () => ref.read(inboxStoreProvider.notifier).markFeedSeen(),
    );
  }

  @override
  void dispose() {
    _mark?.cancel();
    super.dispose();
  }

  void _run(FeedItem item) {
    switch (item.ctaKind) {
      case 'company':
        context.pushTo(AppRoutes.companyOf(item.ctaId!));
      case 'category':
        // The API links a form category (`deep_cleaning`); the sample a
        // group of them.
        final id = item.ctaId!;
        final kit = ref.read(catalogProvider).value?.kitCat(id) != null;
        context.pushTo(
          kit ? AppRoutes.kitCategoryOf(id) : AppRoutes.categoryOf(id),
        );
      case 'url':
        unawaited(safeLaunch(item.ctaId!));
      case 'none':
        break;
      default:
        startBooking(context);
    }
  }

  /// An item with no photo that opens a category: the category's photo
  /// from the API (never the app's own pictures).
  static ({String img, String? pos})? _linkPhoto(
    Catalog? catalog,
    FeedItem item,
  ) {
    if (item.img != null || item.ctaKind != 'category') return null;
    final look = catalog?.kitCat(item.ctaId ?? '')?.look;
    final img = look?.img;
    if (img == null || !img.startsWith('http')) return null;
    return (img: img, pos: look!.pos);
  }

  @override
  Widget build(BuildContext context) {
    final Catalog? catalog = ref.watch(catalogProvider).value;
    final items = widget.state.feed
        .where((f) => _filter == 'all' || f.item.kind == _filter)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 2),
          child: ChipsRow(
            scroll: true,
            bleed: false,
            children: [
              for (final k in const ['all', 'offer', 'news', 'tip'])
                AppChip(
                  label: context.t('fk_$k'),
                  on: _filter == k,
                  onTap: () => setState(() => _filter = k),
                ),
            ],
          ),
        ),
        KeyedSubtree(
          key: ValueKey(_filter),
          child: GapColumn(
            gap: 16,
            padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
            children: [
              for (var i = 0; i < items.length; i++)
                FadeUp(
                  duration: const Duration(milliseconds: 450),
                  delay: Duration(milliseconds: i < 20 ? i * 50 : 0),
                  child: FeedCard(
                    item: items[i].item,
                    at: items[i].at,
                    isNew: items[i].item.isNew ?? items[i].at.isAfter(_seenAt),
                    company: items[i].item.providerId == null || catalog == null
                        ? null
                        : catalog.companyById(items[i].item.providerId!),
                    linkPhoto: _linkPhoto(catalog, items[i].item),
                    onOpen: () => _run(items[i].item),
                  ),
                ),
            ],
          ),
        ),
        if (widget.state.feed.isNotEmpty)
          _More(
            cursor: widget.state.feedPage,
            onLoadMore: () =>
                ref.read(inboxStoreProvider.notifier).loadMoreFeed(),
          ),
      ],
    );
  }
}

/// The end of a list in the inbox: the next page when it's in view, a
/// spinner while it loads, Retry after a failure.
class _More extends StatelessWidget {
  const _More({required this.cursor, required this.onLoadMore});

  final PageCursor cursor;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: kGutter),
    child: LoadMoreFooter(
      hasMore: cursor.hasMore,
      isLoadingMore: cursor.isLoadingMore,
      failed: cursor.loadMoreFailed,
      onLoadMore: onLoadMore,
    ),
  );
}
