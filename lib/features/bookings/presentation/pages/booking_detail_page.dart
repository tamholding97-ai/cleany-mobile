import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/app_error.dart';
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
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/domain/services/booking_engine.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../../support/domain/entities/support_entities.dart';
import '../../../support/presentation/providers/support_providers.dart';
import '../widgets/booking_api_parts.dart';
import '../widgets/booking_parts.dart';
import '../widgets/bookings_skeletons.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../app/providers/refresh_actions.dart';

/// A booking: status, quotation, payment and what can still be changed.
class BookingDetailPage extends ConsumerWidget {
  const BookingDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    final b = data?.repo.get(id);
    final l = context.l10n;
    final failed = b == null ? data?.repo.detailError(id) : null;
    // Offline or a server error: the error with Retry, not "not found".
    if (data != null && failed != null && failed.errorCode != 'not_found') {
      return Screen(
        children: [
          const AppNavBar(),
          AppScroll(
            onRefresh: () => data.repo.reload(id),
            children: [
              AppError(error: failed, onRetry: () => data.repo.reload(id)),
            ],
          ),
        ],
      );
    }
    if (data == null || (b == null && data.repo.reading(id))) {
      return const BookingDetailSkeleton();
    }
    if (b == null) {
      return Screen(
        children: [
          const AppNavBar(),
          Empty(title: l.notFound),
        ],
      );
    }
    return NowTicker(
      every: const Duration(seconds: 20),
      builder: (context) => _Detail(b: b, data: data),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.b, required this.data});

  final Booking b;
  final BookingData data;

  void _help(BuildContext context) => context.pushTo(
    Uri(
      path: AppRoutes.newTicket,
      queryParameters: {'bookingId': b.id},
    ).toString(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final lang = context.lang;
    final repo = data.repo;
    final catalog = data.catalog;
    final now = ref.read(bookingClockProvider)();
    final co = catalog.companyById(b.providerId);
    // The booking's own company: an unknown one is never Cleany.
    final cleany = b.providerId == 'cleany';
    final company = companyName(context, data, b);
    final stats = catalog.statsOf(co.id);
    final p = repo.payment(b);
    final due = repo.dueFor(b);
    final review = repo.reviewOf(b);
    final team = repo.teamOf(b);
    final cq = repo.cancelQuote(b);
    final rr = repo.rescheduleRule(b);
    final active = upcomingStatuses.contains(b.status);
    final skipped = b.checklist.where((c) => c.state == 'skipped').toList();
    final tickets = [
      for (final t in ref.watch(supportStoreProvider).value?.items ?? const [])
        if (t.bookingId == b.id) t,
    ];
    final tentative = b.tentative;
    final appTeam = repo.appTeam(b);
    final quoted = b.pricing == 'quote';
    final tech = b.isForm && b.family != 'cleaning';
    final freq = b.isForm ? BK.get(b.form, 'frequency') : null;
    // The API keeps the frequency as the customer's wish (one visit is
    // booked; the company arranges repeats): never shown as booked ones.
    final wish = ref.watch(useApiProvider);
    final repeats = freq != null && freq != 'once';
    final recurring = repeats && !wish;
    final confirming =
        tentative &&
        (b.status == 'quote_accepted' ||
            (b.status == 'received' &&
                (!quoted || b.quote?.status == 'accepted')));
    final names = teamNames(context, data, b);
    final price = b.price;
    final sep = ' · ';
    Widget sub(String s) => RowSub(s);
    final sections = <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            VisitVisual(
              booking: b,
              catalog: catalog,
              width: 84,
              height: 84,
              radius: const BorderRadius.all(Radius.circular(22)),
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(visitName(context, catalog, b), style: type.h1.size(25)),
                  Gaps.y8,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusPill(
                        status: b.status,
                        label: statusTitle(context, b),
                      ),
                      _RefMini(text: b.ref),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // What is still owed (API): paid to the team, no card in the app yet.
      if (b.due != null && !repo.supportsOnlinePayment)
        FadeUp(
          duration: const Duration(milliseconds: 400),
          child: DueCard(due: b.due!),
        )
      else if (due != null)
        FadeUp(
          duration: const Duration(milliseconds: 400),
          child: CssBox(
            color: CustomColors.goldSoft,
            radius: const BorderRadius.all(Radius.circular(20)),
            shadows: const [CssShadow.line(CustomColors.goldLine)],
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RowIc(
                      gold: true,
                      child: Ic(
                        payIcon(due.method),
                        size: 19,
                        color: CustomColors.goldInk,
                      ),
                    ),
                    Gaps.x12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.payDueT, style: context.strong),
                          Text(
                            l.payDueB(fmt.money(due.amount, exact: true)),
                            style: context.smallMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gaps.y12,
                AppButton(
                  block: true,
                  icon: AppIcon.lock,
                  label: l.payDueBtn(fmt.money(due.amount, exact: true)),
                  onPressed: () => openPayDue(context, ref, data, b, due),
                ),
              ],
            ),
          ),
        ),
      if (b.cancelRequest != null) CancelRequestCard(b: b, company: company),
      if (b.status == 'quote_sent') QuoteCard(b: b, data: data, now: now),
      // The site visit as soon as it's booked, then the inspection.
      if (b.siteVisit != null &&
          (b.status == 'quote_sent' || siteVisitStatuses.contains(b.status)))
        SiteVisitCard(
          visit: b.siteVisit!,
          status: b.status,
          fee: b.siteVisitFee,
        ),
      AppCard(
        padding: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BkLabelRow(left: Text(l.status)),
            const SizedBox(height: 2),
            Text(
              b.status == 'in_progress' && b.startedAt != null
                  ? progressText(context, b, now)
                  : b.status == 'confirmed' && !appTeam
                  ? l.bfTeamCompany(company)
                  : statusText(
                      context,
                      b,
                      names: names,
                      time: fmt.time(b.startAt),
                      company: company,
                    ),
              style: context.smallMuted,
            ),
            Gaps.y14,
            BookingTimeline(b: b, data: data),
          ],
        ),
      ),
      if (b.status != 'quote_sent' &&
          b.pricing == 'quote' &&
          b.quote?.status != 'accepted' &&
          (b.quote != null ||
              const ['received', 'reviewing'].contains(b.status) ||
              siteVisitStatuses.contains(b.status)))
        QuoteCard(b: b, data: data, now: now),
      if (team.isNotEmpty)
        AppCard(
          padding: 16,
          child: Row(
            children: [
              // `.avatars`: overlapped by 10, without leaving the gap behind.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, e) in team.indexed)
                    i == team.length - 1
                        ? Avatar(name: fmt.l(e.name), tone: Color(e.tone))
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 30 / 40,
                            child: Avatar(
                              name: fmt.l(e.name),
                              tone: Color(e.tone),
                            ),
                          ),
                ],
              ),
              Gaps.x14,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.map((e) => fmt.l(e.name)).join(l.listSep),
                      style: context.strong,
                    ),
                    Text(
                      [
                        l.teamRole(company),
                        ...{
                          for (final e in team)
                            if ((e.jobTitle ?? '').isNotEmpty)
                              jobTitleText(l, e.jobTitle!),
                        },
                      ].join(sep),
                      style: context.tinyMuted,
                    ),
                  ],
                ),
              ),
              Gaps.x14,
              const Ic(AppIcon.sealFill, size: 22, color: CustomColors.gold),
            ],
          ),
        ),
      AppGroup(
        children: [
          _CompanyRow(
            company: co,
            name: company,
            rating: stats.rating,
            known: catalog.companies.any((c) => c.id == b.providerId),
          ),
          AppRow(
            icon: tentative ? AppIcon.calendar : AppIcon.calCheck,
            title: fmt.dateLong(
              tentative ? BK.dayNoon(b.when!.date) : b.startAt,
            ),
            child: tentative
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sub(
                        l.bfPreferred(
                          BK.windowText(b.when!.date, b.when!.window, lang),
                        ),
                      ),
                      if (b.when!.alt != null)
                        sub(l.bfAltLine(fmt.date(BK.dayNoon(b.when!.alt!)))),
                      if (confirming)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Spinner(
                                size: 11,
                                color: CustomColors.goldInk,
                              ),
                              Gaps.x6,
                              Flexible(
                                child: Text(
                                  l.bfConfirming(company),
                                  style: type.tiny
                                      .weight(600)
                                      .copyWith(color: CustomColors.goldInk),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      b.timeSet == true
                          ? sub(
                              l.bfArrival(
                                fmt.time(b.startAt),
                                hoursText(context, b.hours, genitive: true),
                              ),
                            )
                          : Text(
                              fmt.timeRange(b.startAt, b.endAt),
                              style: mono(type.rowSub),
                            ),
                      if (b.confirmedWhen?.alt == true)
                        sub(l.bfConfirmedAlt(company)),
                    ],
                  ),
          ),
          if (b.lines.length > 1)
            AppRow(
              icon: AppIcon.list,
              title: l.servicesInVisit(b.lines.length),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, x) in b.lines.indexed) ...[
                      if (i > 0) Gaps.y6,
                      Row(
                        children: [
                          Ic(
                            AppIcon.fromName(lineIcon(catalog, x)) ??
                                AppIcon.broom,
                            size: 16,
                            color: CustomColors.goldInk,
                          ),
                          Gaps.x8,
                          Expanded(
                            child: Text(
                              lineName(context, catalog, x),
                              style: type.bodyFont(
                                size: 13.5,
                                height: type.baseHeight,
                                color: CustomColors.ink2,
                              ),
                            ),
                          ),
                          if (!quoted)
                            Text(
                              hoursShortText(context, x.hours),
                              style: type.bodyFont(
                                size: 12.5,
                                weight: 600,
                                height: type.baseHeight,
                                color: CustomColors.ink,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          AppRow(
            icon: tech ? AppIcon.toolbox : AppIcon.users,
            title: quoted
                ? l.bfTimeOnSite(hoursText(context, b.hours, genitive: true))
                : b.lines.length > 1
                ? l.visitOf(hoursText(context, b.hours))
                : hoursText(context, b.hours),
            sub:
                (tech
                    ? fmt.techLabel(b.cleaners)
                    : fmt.cleanersLabel(b.cleaners)) +
                (b.supplies ? '$sep${l.withSupplies}' : '') +
                (repeats
                    ? '$sep${wish ? l.bfFreqWish(BK.optLabel('frequency', freq, lang)) : l.bfRepeats(BK.optLabel('frequency', freq, lang))}'
                    : ''),
          ),
          AppRow(
            icon: AppIcon.pin,
            title: addrLabel(context, b.address),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sub(
                  [
                    addrLine(context, b.address),
                    plateText(
                      l,
                      b.address.zone,
                      b.address.street,
                      b.address.building,
                    ),
                    if (b.address.unit.isNotEmpty) l.unitShort(b.address.unit),
                  ].where((x) => x.isNotEmpty).map(iso).join(sep),
                ),
                if (b.address.map.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: PressScale(
                      scale: 1,
                      haptic: false,
                      onTap: () => safeLaunch(BK.mapUrl(b.address.map)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Ic(
                            AppIcon.map,
                            size: 15,
                            color: CustomColors.goldInk,
                          ),
                          Gaps.x6,
                          Text(
                            l.bfOpenMap,
                            style: type.bodyFont(
                              size: 13,
                              weight: 650,
                              height: type.baseHeight,
                              color: CustomColors.goldInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (b.notes.any)
            AppRow(
              icon: AppIcon.notepad,
              title: l.instructions,
              sub: [
                b.notes.access,
                b.notes.parking,
                b.notes.special,
              ].where((x) => x.isNotEmpty).join(sep),
            ),
        ],
      ),
      // API bookings carry no form answers yet (api_rem C3).
      if (b.isForm && b.form != null) AnswersCard(b: b),
      // Files that didn't go up after the request: why, and Send again
      // while the work hasn't started.
      if (repo.failedUploads(b.id).isNotEmpty)
        FailedUploadsCard(
          failed: repo.failedUploads(b.id),
          canRetry:
              upcomingStatuses.contains(b.status) && b.status != 'in_progress',
          retry: (onUpload) => repo.retryUploads(b.id, onUpload: onUpload),
        ),
      // The request's photos and videos: the server's (private) once
      // they're up, this device's until then.
      if (b.files.isNotEmpty)
        RemoteFilesCard(title: l.bfAttachments, files: b.files)
      else if (b.isForm && b.attachments.any((a) => a.path != null))
        _Attachments(list: b.attachments),
      if (b.siteVisit != null &&
          b.status != 'quote_sent' &&
          !siteVisitStatuses.contains(b.status))
        SiteVisitCard(
          visit: b.siteVisit!,
          status: b.status,
          fee: b.siteVisitFee,
        ),
      if (b.finishPhotos.isNotEmpty)
        RemoteFilesCard(title: l.finishPhotosT, files: b.finishPhotos),
      if (repeats && active)
        Note(
          icon: AppIcon.repeat,
          text: wish ? l.bfFreqWishNote(company) : l.bfRecurringNote(company),
        ),
      if (b.status == 'completed' && b.checklist.any((c) => c.state != 'todo'))
        _Checklist(b: b, skipped: skipped),
      // The money as the server breaks it down, when no payment shows it.
      if (p == null && b.money != null) MoneyCard(b: b),
      if (p != null)
        _PaymentCard(
          b: b,
          p: p,
          catalog: catalog,
          recurring: recurring,
          tentative: tentative,
          price: price,
          collector: team
              .where((e) => e.id == p.collectedBy)
              .map((e) => fmt.l(e.name))
              .join(),
        ),
      if (review != null)
        AppCard(
          padding: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: BkLabelRow(left: Text(l.yourReview))),
                  Stars(value: review.rating),
                ],
              ),
              // The chosen tags, named as `values.reviewTags` names them.
              if (reviewTagNames(
                    review.tags,
                    ref.watch(reviewTagsProvider).value ?? const [],
                    fmt,
                  )
                  case final names when names.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final n in names)
                        AppPill(
                          label: n,
                          background: CustomColors.paper2,
                          foreground: CustomColors.ink2,
                        ),
                    ],
                  ),
                ),
              if (review.comment.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '“${review.comment}”',
                    style: type.body.copyWith(color: CustomColors.ink2),
                  ),
                ),
              if (review.status == 'pending_moderation')
                TinyMuted(
                  l.reviewModeration,
                  margin: const EdgeInsets.only(top: 8),
                ),
            ],
          ),
        ),
      if (tickets.isNotEmpty)
        AppGroup(
          children: [
            for (final t in tickets)
              AppRow(
                icon: AppIcon.chat,
                title: l.requestRef(t.ref),
                sub: context.t('tk_${t.status}'),
                chevron: true,
                onTap: () => context.pushTo(AppRoutes.ticketOf(t.id)),
              ),
          ],
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _spaced(8, [
          if (b.status == 'completed' &&
              review == null &&
              repo.supportsReviews &&
              b.canReview != false)
            AppButton(
              block: true,
              icon: AppIcon.starLine,
              label: l.rateClean,
              onPressed: () => context.pushTo(AppRoutes.rateOf(b.id)),
            ),
          // Rating closes 30 days after the visit (`reviewUntil`).
          if (b.status == 'completed' &&
              review == null &&
              b.canReview == true &&
              b.reviewUntil != null)
            Text(
              l.rateUntil(fmt.date(msToDate(b.reviewUntil!))),
              textAlign: TextAlign.center,
              style: context.tinyMuted,
            ),
          if (active)
            AppButton(
              block: true,
              variant: ButtonVariant.soft,
              icon: AppIcon.calendar,
              label: l.reschedule,
              onPressed: rr.allowed
                  ? () => context.pushTo(AppRoutes.rescheduleOf(b.id))
                  : null,
            ),
          if (active && !cleany && cq.reason != 'quote')
            AppButton(
              block: true,
              variant: ButtonVariant.danger,
              icon: AppIcon.calX,
              label: cq.reason == 'requested' ? l.crSentBtn : l.requestCancel,
              onPressed: cq.allowed
                  ? () => showSheet<void>(
                      context,
                      label: l.crT,
                      builder: (ctx, close) =>
                          CancelRequestSheet(b: b, data: data, close: close),
                    )
                  : null,
            ),
          if (active && !rr.allowed) RescheduleNote(rule: rr, company: company),
          if (const [
            'completed',
            'cancelled',
            'unable',
            'quote_declined',
          ].contains(b.status))
            AppButton(
              block: true,
              variant: ButtonVariant.ink,
              icon: AppIcon.refresh,
              label: l.bookAgain,
              onPressed: () => rebookOf(context, ref, b),
            ),
          AppButton(
            block: true,
            variant: ButtonVariant.ghost,
            icon: AppIcon.chat,
            label: l.reportProblem,
            onPressed: () => _help(context),
          ),
        ]),
      ),
      if (active)
        () {
          // The booking's policy (the server's): the fee only when known.
          final pct = cq.feePct;
          final deadline = cq.deadline == null ? null : msToDate(cq.deadline!);
          // "Can't be cancelled" only when the policy says so.
          final text = !cq.allowed && cq.reason == 'cleany'
              ? l.cleanyNoCancelNote
              : cq.allowed && cq.free && deadline != null
              ? pct != null
                    ? l.policyPartnerFree(company, fmt.dateTime(deadline), pct)
                    : l.policyPartnerFreeNoPct(company, fmt.dateTime(deadline))
              : cq.allowed && pct != null
              ? l.policyPartnerLate(company, pct)
              : cq.allowed && cq.fee > 0
              ? l.crFeeAmount(company, fmt.money(cq.fee, exact: true))
              : '';
          return Text(
            text,
            textAlign: TextAlign.center,
            style: context.tinyMuted,
          );
        }(),
    ];
    return ScrolledBuilder(
      threshold: 60,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(
            title: visitShort(context, catalog, b),
            sub: b.ref,
            scrolled: scrolled,
            right: AppIconButton(
              icon: AppIcon.help,
              label: l.getHelp,
              onPressed: () => _help(context),
            ),
          ),
          AppScroll(
            // This booking is read again at once, past its cache.
            onRefresh: () => pullRefresh(
              context,
              [supportStoreProvider.future],
              also: [() => repo.reload(b.id), () => refreshBookings(context)],
            ),
            children: [
              Pad(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _spaced(20, sections),
                ),
              ),
              const EndSpace(small: true),
            ],
          ),
        ],
      ),
    );
  }
}

List<Widget> _spaced(double gap, List<Widget> c) => [
  for (var i = 0; i < c.length; i++) ...[
    if (i > 0) SizedBox(height: gap),
    c[i],
  ],
];

class _RefMini extends StatelessWidget {
  const _RefMini({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 1,
    semanticLabel: context.l10n.copyRef,
    onTap: () async {
      final copied = context.l10n.copied;
      await Clipboard.setData(ClipboardData(text: text));
      AppToast.show(copied, icon: AppIcon.copy);
    },
    child: CssBox(
      height: 26,
      color: CustomColors.paper2,
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: mono(
              context.type.bodyFont(
                size: 12.5,
                height: context.type.baseHeight,
                color: CustomColors.ink2,
              ),
            ),
          ),
          const SizedBox(width: 5),
          const Ic(AppIcon.copy, size: 13, color: CustomColors.ink2),
        ],
      ),
    ),
  );
}

class _CompanyRow extends StatelessWidget {
  const _CompanyRow({
    required this.company,
    required this.name,
    required this.rating,
    this.known = true,
  });

  final Company company;
  final String name;
  final double rating;

  /// False: the catalogue doesn't list the booking's company; only its
  /// name shows (never another company's mark, rating or page).
  final bool known;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return FillPress(
      onTap: known
          ? () => context.pushTo(AppRoutes.companyOf(company.id))
          : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            CoMark(
              mark: known
                  ? company.mark
                  : name.isEmpty
                  ? ''
                  : name.characters.first.toUpperCase(),
              color: known ? Color(company.color) : CustomColors.ink3,
              color2: known ? Color(company.color2) : CustomColors.ink2,
              logo: known ? company.logo : null,
              size: 36,
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.providedBy, style: type.rowSub),
                  Text(name, style: type.rowTitle),
                ],
              ),
            ),
            if (known) ...[
              Gaps.x14,
              Rating(value: rating),
              Gaps.x6,
              const Ic(
                AppIcon.chev,
                size: 16,
                color: CustomColors.ink4,
                flip: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Attachments extends StatelessWidget {
  const _Attachments({required this.list});

  final List<BookingAttachment> list;

  @override
  Widget build(BuildContext context) {
    final images = [
      for (final a in list)
        if (a.kind == 'image' && a.path != null) a.path!,
    ];
    final videos = list.where((a) => a.kind == 'video').toList();
    final type = context.type;
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BkLabelRow(left: Text(context.l10n.bfAttachments)),
          ),
          PhotoGrid(photos: images),
          if (videos.isNotEmpty) ...[
            if (images.isNotEmpty) Gaps.y10,
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 16 / 10,
              children: [
                for (final v in videos)
                  CssBox(
                    radius: const BorderRadius.all(Radius.circular(14)),
                    color: CustomColors.night2,
                    clip: true,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: CssLinearGradient(
                              angle: 150,
                              colors: [Color(0xFF4A3824), Color(0xFF17120E)],
                              stops: [0, 1],
                            ),
                          ),
                        ),
                        const Center(
                          child: CssBox(
                            width: 36,
                            height: 36,
                            color: Color(0x8C17120E),
                            radius: BorderRadius.all(Radius.circular(18)),
                            alignment: Alignment.center,
                            child: Ic(
                              AppIcon.play,
                              size: 16,
                              color: CustomColors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 6,
                          child: Text(
                            v.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.bodyFont(
                              size: 11,
                              height: type.baseHeight,
                              color: CustomColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.b, required this.skipped});

  final Booking b;
  final List<ChecklistItem> skipped;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: BkLabelRow(left: Text(l.checklist))),
              Text(
                l.checklistDone(
                  b.checklist.where((c) => c.state == 'done').length,
                  b.checklist.length,
                ),
                style: type.small.weight(600),
              ),
            ],
          ),
          if (skipped.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.checklistAllDone, style: context.smallMuted),
            )
          else ...[
            Gaps.y10,
            for (final (i, c) in skipped.indexed) ...[
              if (i > 0) Gaps.y8,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Ic(
                      AppIcon.skipCircle,
                      size: 16,
                      color: CustomColors.warn,
                    ),
                  ),
                  Gaps.x8,
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: '${fmt.l(c.label)} — ',
                        children: [
                          TextSpan(
                            // A reason of the sample's list, else the
                            // team's own words (`skipReason`).
                            text:
                                skipReasons
                                    .where((r) => r.id == c.reason)
                                    .map((r) => fmt.l(r.name))
                                    .firstOrNull ??
                                c.reason ??
                                '',
                            style: const TextStyle(color: CustomColors.ink3),
                          ),
                        ],
                      ),
                      style: type.bodyFont(
                        size: 14,
                        height: type.baseHeight,
                        color: CustomColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.b,
    required this.p,
    required this.catalog,
    required this.recurring,
    required this.tentative,
    required this.price,
    required this.collector,
  });

  final String collector;
  final Booking b;
  final Payment p;
  final Catalog catalog;
  final bool recurring, tentative;
  final BookingPrice? price;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final lang = context.lang;
    final x = price;
    final v = fmt.money(p.amount, exact: true);
    // Cancelled or the company couldn't do it, and nothing was taken:
    // nothing to pay, not "Cash after the visit" (final QA #4).
    final nothing = nothingToPay(b.status, p.status);
    final afterDue =
        !nothing &&
        isAfterVisit(p.method) &&
        p.status == 'due' &&
        b.status != 'cancelled' &&
        b.status != 'completed';
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    RowIc(
                      child: Ic(
                        payIconOf(p),
                        size: 19,
                        color: CustomColors.ink2,
                      ),
                    ),
                    Gaps.x10,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nothing ? l.payNothing : payLine(context, p),
                            style: context.strong,
                          ),
                          Text(
                            afterDue
                                ? (p.method == 'cash'
                                      ? l.payCodV(v)
                                      : l.payAfterV(v))
                                : l.paymentStatusSep,
                            style: context.tinyMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!nothing) ...[Gaps.x10, PayPill(status: p.status)],
            ],
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(0, 14, 0, 6),
            height: 1,
            color: CustomColors.line,
          ),
          if (x != null)
            if (x.kind == 'estimate')
              EstimateLines(
                price: x,
                recurring: recurring,
                settled: b.status == 'completed',
              )
            else ...[
              PriceLines(price: x, catalog: catalog),
              if (x.supplies != 0)
                KV(k: l.kvSuppliesShort, child: Money(x.supplies, exact: true)),
              if (x.discount != null)
                KV(
                  k: context.t('kv_discount_${x.discount!.kind}', {
                    'pct': x.discount!.pct,
                  }),
                  kind: KvKind.discount,
                  v: '−${fmt.money(x.discount!.amount, exact: true)}',
                ),
              KV(
                k: x.kind == 'quote' ? l.bfQuoteTotal : l.total,
                kind: KvKind.total,
                child: Money(x.total, exact: true),
              ),
            ],
          if (x?.kind == 'estimate' && tentative)
            TinyMuted(
              BK.text('est_note', lang, {
                'company': context.fmt.l(
                  catalog.companyById(b.providerId).name,
                ),
              }),
              margin: const EdgeInsets.only(top: 8),
            ),
          if (p.refunds.isNotEmpty)
            Note(
              icon: AppIcon.card,
              tone: NoteTone.ok,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in p.refunds)
                    Text(
                      context.t(
                        r.status == 'done'
                            ? 'refund_done_line'
                            : 'refund_pending_line',
                        {'v': fmt.money(r.amount, exact: true), 'ref': r.ref},
                      ),
                    ),
                ],
              ),
            ),
          if ((b.cancel?.fee ?? 0) != 0)
            TinyMuted(
              l.feeApplied(fmt.money(b.cancel!.fee, exact: true)),
              margin: const EdgeInsets.only(top: 8),
            ),
          if (p.collectedAt != null)
            TinyMuted(
              l.collectedBy(collector, fmt.time(msToDate(p.collectedAt!))),
              margin: const EdgeInsets.only(top: 8),
            ),
          // The server's `can.receipt` when it says.
          if (p.receiptNo != null &&
              b.canReceipt != false &&
              const [
                'paid',
                'collected',
                'refunded',
                'partially_refunded',
                'refund_pending',
              ].contains(p.status))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  size: ButtonSize.sm,
                  variant: ButtonVariant.soft,
                  icon: AppIcon.receipt,
                  label: l.viewReceipt,
                  onPressed: () => context.pushTo(AppRoutes.receiptOf(p.id)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Started at 9:05 AM · 2 h 10 min of 3 h so far", or past the booked
/// time "… 17 h 35 min so far, over the booked 3 h" (QA B #14).
String progressText(BuildContext context, Booking b, int now) {
  final l = context.l10n;
  final el = Duration(milliseconds: now - b.startedAt!);
  final total = Duration(minutes: (b.hours * 60).round());
  final start = context.fmt.time(msToDate(b.startedAt!));
  return el > total
      ? l.progressOver(
          start,
          context.hoursMinutes(el),
          context.hoursMinutes(total),
        )
      : l.progressNote(
          start,
          context.hoursMinutes(el),
          context.hoursMinutes(total),
        );
}

/// A booking cancelled, or one the company couldn't do, where nothing was
/// taken: "Nothing to pay", not "Cash after the visit" (final QA #4).
bool nothingToPay(String bookingStatus, String paymentStatus) =>
    (bookingStatus == 'cancelled' || bookingStatus == 'unable') &&
    !const [
      'collected',
      'paid',
      'refunded',
      'refund_pending',
    ].contains(paymentStatus);

/// A review's tag keys as the server's names (`values.reviewTags`); a key
/// it no longer lists is left out, never shown raw.
List<String> reviewTagNames(
  List<String> keys,
  List<ReviewTag> known,
  Fmt fmt,
) => [
  for (final k in keys)
    for (final t in known)
      if (t.id == k) fmt.l(t.name),
];
