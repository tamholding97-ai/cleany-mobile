import 'package:flutter/material.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../core/utils/app_message.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/payment_methods_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/repositories/booking_repository.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/domain/services/booking_engine.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/booking_sheets.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import 'booking_api_parts.dart';

/// The API's own name when the catalogue doesn't list the company (any
/// more): `company.nameEn` / `nameAr` in the app's language, else the
/// row's `companyName`.
String companyName(BuildContext context, BookingData data, Booking b) =>
    data.catalog.companies.any((c) => c.id == b.providerId)
    ? context.fmt.l(data.catalog.companyById(b.providerId).name)
    : b.companyNames != null
    ? context.fmt.l(b.companyNames)
    : b.companyName ??
          context.fmt.l(data.catalog.companyById(b.providerId).name);

/// `.strong`, `.small.muted`, `.tiny.muted`.
extension BookingType on BuildContext {
  TextStyle get strong => type.bodyFont(
    size: type.baseSize,
    weight: 600,
    height: type.baseHeight,
    color: CustomColors.ink,
  );
  TextStyle get smallMuted => type.small.copyWith(color: CustomColors.ink3);
  TextStyle get tinyMuted => type.tiny.copyWith(color: CustomColors.ink3);
}

/// `Timeline`.
class BookingTimeline extends StatelessWidget {
  const BookingTimeline({super.key, required this.b, required this.data});

  final Booking b;
  final BookingData data;

  @override
  Widget build(BuildContext context) {
    if (b.source == 'form' || b.when != null) return _formTimeline(context);
    return _hourly(context);
  }

  Widget _hourly(BuildContext context) {
    final company = companyName(context, data, b);
    final l = context.l10n;
    HistoryEntry? at(String s) {
      HistoryEntry? out;
      for (final h in b.history) {
        if (h.status == s) out = h;
      }
      return out;
    }

    if (b.status == 'cancelled' || b.status == 'unable') {
      final last = b.history.last;
      final reason = reasonsOf(context, 'cancelReasons', cancelReasons)
          .where((r) => r.id == b.cancel?.reason)
          .map((r) => context.fmt.l(r.name))
          .firstOrNull;
      return _Tl(
        items: [
          _TlItem(
            state: 'done',
            title: l.stPendingDone,
            sub: context.ago(msToDate(b.history.first.at)),
          ),
          _TlItem(
            state: 'bad',
            title: statusTitle(context, b),
            sub:
                context.ago(msToDate(last.at)) +
                (reason != null ? ' · $reason' : ''),
          ),
        ],
      );
    }
    const steps = [
      'pending',
      'confirmed',
      'assigned',
      'in_progress',
      'completed',
    ];
    final idx = steps.indexOf(b.status);
    return _Tl(
      items: [
        for (var i = 0; i < steps.length; i++)
          () {
            final s = steps[i];
            final h = at(s);
            final st = i < idx
                ? 'done'
                : i == idx
                ? (s == 'completed' ? 'done' : 'cur')
                : 'wait';
            var extra = '';
            if (s == 'assigned' && i <= idx) {
              extra = teamNames(context, data, b);
            }
            if (s == 'in_progress' && b.arrivedAt != null && i <= idx) {
              extra = l.arrivedAt(context.fmt.time(msToDate(b.arrivedAt!)));
            }
            final vars = {'company': company};
            return _TlItem(
              state: st,
              title: context.t(
                i <= idx ? 'st_${s}_done' : 'st_${s}_next',
                vars,
              ),
              sub:
                  (h != null && i <= idx
                      ? context.ago(msToDate(h.at))
                      : context.t('st_desc_$s', vars)) +
                  (extra.isNotEmpty ? ' · $extra' : ''),
            );
          }(),
      ],
    );
  }

  Widget _formTimeline(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final company = companyName(context, data, b);
    HistoryEntry? last(String st) {
      HistoryEntry? out;
      for (final h in b.history) {
        if (h.status == st) out = h;
      }
      return out;
    }

    final quote = b.pricing == 'quote';
    final closed = const [
      'cancelled',
      'unable',
      'quote_declined',
    ].contains(b.status);
    final ownTeam = data.repo.appTeam(b);
    final team = teamNames(context, data, b);
    // A request priced by quotation with a site visit (guide §5.3): the
    // visit booked (its day, time and technician), then the inspection.
    final visit = b.siteVisit;
    final visitFlow =
        quote &&
        (visit != null ||
            siteVisitStatuses.contains(b.status) ||
            b.history.any((h) => siteVisitStatuses.contains(h.status)));
    final visitStart = visit?.start;
    final visitWhen = visitStart == null
        ? null
        : [
            fmt.dateTime(visitStart),
            if ((visit?.technician ?? '').isNotEmpty)
              visit!.technicianIn(ar: context.lang == 'ar'),
          ].join(' · ');
    // Booked, not yet done: the visit is still ahead (final QA #3: the
    // current step read "Inspection done" the day before the visit).
    final visitAhead =
        b.status == 'visit_scheduled' ||
        (visit != null && const ['scheduled', 'booked'].contains(visit.status));
    final inspectedNow =
        visit != null &&
        !visitAhead &&
        (visit.issue.isNotEmpty ||
            visit.findings.isNotEmpty ||
            visit.photos.isNotEmpty);
    final now = <String, String Function()>{
      'reviewing': () => l.tlNowReviewing(company),
      // Booked: "Site visit · Tue 17 Nov, 10:00 AM · technician".
      'visit': () => visitWhen != null ? l.siteVisitT : l.tlNowVisit(company),
      'inspected': () => visitWhen ?? l.tlNowVisit(company),
      'quote': () => l.tlNowQuote(company),
      // Accepted: the company now sets the arrival time (QA A5: it said
      // "Accept the quotation to go ahead" after accepting).
      'quote_accepted': () =>
          b.quote?.status == 'accepted' || b.status == 'quote_accepted'
          ? l.tlNowConfirm(company)
          : l.tlNowAccept,
      'confirmed': () => l.tlNowConfirm(company),
      'assigned': () => context.t(
        ownTeam ? 'tl_now_assign' : 'tl_now_own_team',
        {'company': company},
      ),
      'in_progress': () => context.t('st_long_assigned', {
        'names': team,
        'time': fmt.time(b.startAt),
      }),
      'completed': () => l.tlNowWorking,
    };
    final steps = <(String, String, HistoryEntry?, String?)>[
      (
        'received',
        l.tlReceived,
        last('received'),
        b.rescheduled > 0 ? l.tlRescheduled : null,
      ),
      if (visitFlow) ...[
        (
          'visit',
          l.tlVisitBooked,
          last('visit_scheduled') ??
              (visitStart != null
                  ? HistoryEntry('visit_scheduled', b.createdAt)
                  : null),
          visitWhen,
        ),
        (
          'inspected',
          visitAhead ? l.tlInspection : l.tlInspected,
          last('inspected') ??
              (inspectedNow
                  ? HistoryEntry(
                      'inspected',
                      visitStart?.millisecondsSinceEpoch ?? b.createdAt,
                    )
                  : null),
          null,
        ),
      ] else if (quote)
        ('reviewing', l.tlReview(company), last('reviewing'), null),
      if (quote) ...[
        (
          'quote',
          l.tlQuote,
          last('quote_sent'),
          b.quote != null ? fmt.money(b.quote!.amount, exact: true) : null,
        ),
        (
          'quote_accepted',
          l.tlQuoteAccepted,
          b.quote?.status == 'accepted' ? last('quote_accepted') : null,
          null,
        ),
      ],
      (
        'confirmed',
        l.tlConfirmed,
        b.timeSet == true ? last('confirmed') : null,
        b.timeSet == true ? fmt.dateTime(b.startAt) : null,
      ),
      (
        'assigned',
        l.tlAssigned,
        b.staff.isNotEmpty ? last('assigned') : null,
        b.staff.isNotEmpty ? team : null,
      ),
      (
        'in_progress',
        l.tlInProgress,
        last('in_progress'),
        b.arrivedAt != null
            ? l.arrivedAt(fmt.time(msToDate(b.arrivedAt!)))
            : null,
      ),
      ('completed', l.tlCompleted, last('completed'), null),
    ];
    var cur = steps.indexWhere((x) => x.$3 == null);
    if (cur < 0) cur = steps.length;
    // The highlighted step is the booking's own status (QA r4: "Work in
    // progress" lit while it was Assigned); done: every step done.
    if (!closed) {
      final key = b.status == 'visit_scheduled' ? 'visit' : b.status;
      final at = steps.indexWhere((x) => x.$1 == key);
      if (b.status == 'completed') {
        cur = steps.length;
      } else if (at >= 0) {
        cur = at;
      }
    }
    String tail(String? extra) => extra != null ? ' · $extra' : '';
    // A step's own note from the timeline (`events[].note`).
    String noted(HistoryEntry? h) =>
        h?.note != null && h!.note!.isNotEmpty ? ' · ${iso(h.note!)}' : '';
    if (closed) {
      // C150: on a cancelled booking `cancelReason` is the customer's own
      // reason (a `cancelReasons` key, or their words) and the company's
      // words are `cancellation.companyNote`; on `unable` it's the
      // company's reason.
      final cancelled = b.status == 'cancelled';
      final reasons = reasonsOf(context, 'cancelReasons', cancelReasons);
      String? named(String? key) => key == null || key.isEmpty
          ? null
          : reasons
                    .where((r) => r.id == key)
                    .map((r) => context.fmt.l(r.name))
                    .firstOrNull ??
                (reasons.any((r) => r.id == key) ? null : key);
      final own = cancelled
          ? named(b.cancelRequest?.reason) ?? named(b.cancelReason)
          : null;
      final reason = cancelled ? null : b.cancelReason;
      final note = cancelled ? b.cancelRequest?.answer : null;
      return _Tl(
        items: [
          for (final s in steps.take(cur))
            _TlItem(
              state: 'done',
              title: s.$2,
              sub: context.ago(msToDate(s.$3!.at)) + tail(s.$4) + noted(s.$3),
            ),
          _TlItem(
            state: 'bad',
            title: statusTitle(context, b),
            // The company's reason when it couldn't do it (`cancelReason`).
            sub:
                context.ago(msToDate(b.cancelledAt ?? b.history.last.at)) +
                (own != null ? ' · ${l.cancelYourReason(iso(own))}' : '') +
                (note != null && note.isNotEmpty
                    ? ' · ${l.cancelCompanyNote(company, iso(note))}'
                    : '') +
                (reason != null && reason.isNotEmpty
                    ? ' · ${l.cancelReasonLine(iso(reason))}'
                    : own == null && (note ?? '').isEmpty
                    ? noted(b.history.last)
                    : ''),
          ),
        ],
      );
    }
    return _Tl(
      items: [
        for (var i = 0; i < steps.length; i++)
          () {
            final s = steps[i];
            final st = i < cur
                ? 'done'
                : i == cur
                ? 'cur'
                : 'wait';
            final String? sub;
            if (st == 'wait') {
              sub = null;
            } else if (s.$1 == 'confirmed' &&
                st == 'cur' &&
                b.timeSet == true &&
                s.$4 != null) {
              // The time is set: say when, not that it's being chosen
              // (QA B #15).
              sub = l.tlArrives(s.$4!);
            } else {
              final head = s.$3 != null && st == 'done'
                  ? context.ago(msToDate(s.$3!.at))
                  : now[s.$1]?.call() ?? '';
              sub = head + tail(s.$4) + (st == 'done' ? noted(s.$3) : '');
            }
            return _TlItem(state: st, title: s.$2, sub: sub);
          }(),
      ],
    );
  }
}

class _TlItem {
  const _TlItem({required this.state, required this.title, this.sub});

  /// `done`, `cur`, `wait` or `bad`.
  final String state, title;
  final String? sub;
}

/// `.tl`.
class _Tl extends StatelessWidget {
  const _Tl({required this.items});

  final List<_TlItem> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < items.length; i++)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 26,
                child: Stack(
                  alignment: AlignmentDirectional.topCenter,
                  children: [
                    if (i < items.length - 1)
                      PositionedDirectional(
                        top: 28,
                        bottom: 2,
                        start: 12,
                        width: 2,
                        child: CssBox(
                          color: items[i].state == 'done'
                              ? CustomColors.gold
                              : CustomColors.paper3,
                          radius: const BorderRadius.all(Radius.circular(1)),
                        ),
                      ),
                    _Dot(state: items[i].state),
                  ],
                ),
              ),
              Gaps.x14,
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: i == items.length - 1 ? 0 : 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].title,
                        style: items[i].state == 'wait'
                            ? context.strong
                                  .weight(500)
                                  .copyWith(color: CustomColors.ink3)
                            : context.strong,
                      ),
                      if (items[i].sub != null)
                        Text(items[i].sub!, style: context.tinyMuted),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _Dot extends StatefulWidget {
  const _Dot({required this.state});

  final String state;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  // `ring 1.8s ease-in-out infinite`.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.state == 'cur') _c.repeat();
  }

  @override
  void didUpdateWidget(_Dot old) {
    super.didUpdateWidget(old);
    if (widget.state == 'cur' && !_c.isAnimating) _c.repeat();
    if (widget.state != 'cur' && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 26.0;
    const r = BorderRadius.all(Radius.circular(13));
    return switch (widget.state) {
      'done' => const CssBox(
        width: size,
        height: size,
        gradient: CustomColors.champBtn,
        radius: r,
        alignment: Alignment.center,
        child: Ic(AppIcon.checkBold, size: 13, color: Color(0xFF2A1E12)),
      ),
      'bad' => const CssBox(
        width: size,
        height: size,
        color: CustomColors.errSoft,
        radius: r,
        alignment: Alignment.center,
        child: Ic(AppIcon.close, size: 13, color: CustomColors.err),
      ),
      'cur' => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(
            _c.value < 0.5 ? _c.value * 2 : 2 - _c.value * 2,
          );
          return CssBox(
            width: size,
            height: size,
            color: CustomColors.ink,
            radius: r,
            alignment: Alignment.center,
            shadows: [
              CssShadow(
                spread: 5 + 4 * t,
                color: const Color(0xFFC9A86A)
                    .withValues(alpha: 0.25 - 0.13 * t),
              ),
            ],
            child: const Sparkle(size: 12, color: CustomColors.white),
          );
        },
      ),
      _ => const CssBox(
        width: size,
        height: size,
        color: CustomColors.paper2,
        radius: r,
        alignment: Alignment.center,
        child: Opacity(
          opacity: 0.5,
          child: CssBox(
            width: 7,
            height: 7,
            color: CustomColors.ink4,
            radius: BorderRadius.all(Radius.circular(3.5)),
          ),
        ),
      ),
    };
  }
}

/// `openPayDue`.
void openPayDue(
  BuildContext context,
  WidgetRef ref,
  BookingData data,
  Booking b,
  Payment due,
) {
  final l = context.l10n;
  final sub = '${visitShort(context, data.catalog, b)} · ${b.ref}';
  showSheet<void>(
    context,
    label: l.payDueT,
    builder: (ctx, close) => BookingPaymentSheet(
      total: due.amount,
      title: l.payDueT,
      sub: sub,
      customerName: ref.read(currentUserProvider).value?.name ?? '',
      close: close,
      failCodes: const [],
      charge: (card) => data.repo.payDue(b.id, card),
      onDone: () async {
        Future<void>.delayed(const Duration(milliseconds: 650), () {
          close();
          AppToast.show(l.payDueDone);
        });
        return null;
      },
    ),
  );
}

/// Where a cancellation request stands, on the booking.
class CancelRequestCard extends StatelessWidget {
  const CancelRequestCard({super.key, required this.b, required this.company});

  final Booking b;
  final String company;

  @override
  Widget build(BuildContext context) {
    final r = b.cancelRequest;
    if (r == null) return const SizedBox.shrink();
    final l = context.l10n;
    final fmt = context.fmt;
    final reason =
        reasonsOf(context, 'cancelReasons', cancelReasons)
            .where((x) => x.id == r.reason)
            .map((x) => fmt.l(x.name))
            .firstOrNull ??
        '';
    final (
      bg,
      line,
      fg,
      Widget ic,
      title,
      body,
      String? extra,
    ) = switch (r.status) {
      'pending' => (
        CustomColors.warnSoft,
        const Color(0x3393600F),
        CustomColors.warn,
        const Spinner(size: 18, color: CustomColors.warn) as Widget,
        l.crPendingT,
        l.crPendingB(company, fmt.time(msToDate(r.at))),
        reason +
            (r.fee > 0
                ? ' · ${l.crFeeIf(fmt.money(r.fee, exact: true))}'
                : ' · ${l.crNoFee}'),
      ),
      'declined' => (
        CustomColors.infoSoft,
        const Color(0x2E2F5876),
        CustomColors.info,
        const Ic(AppIcon.calCheck, size: 19, color: CustomColors.info)
            as Widget,
        l.crDeclinedT,
        l.crDeclinedB(company),
        r.answer != null && r.answer!.isNotEmpty && r.answer != 'started'
            ? '“${iso(r.answer!)}”'
            : null,
      ),
      _ => (
        CustomColors.okSoft,
        const Color(0x2E2B7651),
        CustomColors.ok,
        const Ic(AppIcon.checkBold, size: 19, color: CustomColors.ok) as Widget,
        l.crAcceptedT,
        // The time it was answered; without one, no time (QA A3: a bare
        // row showed 3:00 AM, time 0).
        switch (r.decidedAt ?? (r.at > 0 ? r.at : null)) {
          final at? => l.crAcceptedB(company, fmt.time(msToDate(at))),
          null => l.crAcceptedNoTime(company),
        },
        // The company's note (`companyNote`).
        r.answer != null && r.answer!.isNotEmpty ? '“${iso(r.answer!)}”' : null,
      ),
    };
    return FadeUp(
      duration: const Duration(milliseconds: 350),
      child: CssBox(
        color: bg,
        radius: const BorderRadius.all(Radius.circular(22)),
        shadows: [CssShadow.line(line)],
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CssBox(
              width: 40,
              height: 40,
              color: const Color(0xB8FFFFFF),
              radius: const BorderRadius.all(Radius.circular(13)),
              alignment: Alignment.center,
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 19),
                child: ic,
              ),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.strong),
                  Text(body, style: context.smallMuted),
                  if (extra != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(extra, style: context.tinyMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QcBox extends StatelessWidget {
  const _QcBox({required this.child, this.ready = false, this.flat = false});

  final Widget child;
  final bool ready, flat;

  @override
  Widget build(BuildContext context) => FadeUp(
    duration: const Duration(milliseconds: 400),
    child: CssBox(
      color: flat ? CustomColors.paper2 : (ready ? null : CustomColors.card),
      gradient: ready
          ? CssLinearGradient(
              angle: 180,
              colors: [
                Color.lerp(CustomColors.card, CustomColors.goldSoft, 0.7)!,
                CustomColors.card,
              ],
              stops: const [0, 0.46],
            )
          : null,
      radius: const BorderRadius.all(Radius.circular(22)),
      border: Border.all(
        color: ready ? CustomColors.goldLine : CustomColors.line,
      ),
      shadows: flat
          ? const []
          : [
              if (ready)
                const CssShadow(
                  y: 18,
                  blur: 40,
                  spread: -26,
                  color: Color(0xA67D5E2B),
                ),
              ...Shadows.sh1,
            ],
      padding: const EdgeInsets.all(17),
      child: child,
    ),
  );
}

/// The quotation on a request: being prepared, to answer, or declined.
class QuoteCard extends ConsumerStatefulWidget {
  const QuoteCard({
    super.key,
    required this.b,
    required this.data,
    required this.now,
  });

  final Booking b;
  final BookingData data;
  final int now;

  @override
  ConsumerState<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends ConsumerState<QuoteCard> {
  var _busy = false;

  Future<void> _accept(Quotation q) async {
    final b = widget.b;
    final data = widget.data;
    final l = context.l10n;
    if (b.payMethod == 'online') {
      final sub = '${visitShort(context, data.catalog, b)} · ${b.ref}';
      showSheet<void>(
        context,
        label: l.bfQuoteT,
        builder: (ctx, close) => BookingPaymentSheet(
          total: q.amount,
          title: l.bfQuoteT,
          sub: sub,
          customerName: ref.read(currentUserProvider).value?.name ?? '',
          close: close,
          failCodes: const [],
          charge: (card) => data.repo.acceptQuote(b.id, card: card),
          onDone: () async {
            Future<void>.delayed(const Duration(milliseconds: 650), () {
              close();
              AppToast.show(l.bfQuoteAcceptedToast);
            });
            return null;
          },
        ),
      );
      return;
    }
    // One tap mustn't commit: the amount and how it's paid, then accept.
    final ok = await showConfirm(
      context,
      title: l.bfQuoteAcceptT,
      message: l.bfQuoteAcceptB(context.fmt.money(q.amount, exact: true)),
      confirmLabel: l.bfQuoteAccept,
      icon: AppIcon.check,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await data.repo.acceptQuote(b.id);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) => AppToast.show(l.bfQuoteAcceptedToast),
      error: (AppException e) => AppToast.error(
        e.errorCode == 'quote_expired'
            ? l.bfQuoteExpired
            : apiErrorText(context, e),
      ),
    );
  }

  /// The initial quotation's range and the free site visit to approve
  /// (the API's `quotes.initial`, `can.approveVisit` / `declineVisit`).
  Widget _siteVisit(Booking b) {
    final l = context.l10n;
    final fmt = context.fmt;
    final iq = b.initialQuote;
    final range = iq == null
        ? ''
        : iq.min != null && iq.max != null
        ? '${fmt.money(iq.min!)} – ${fmt.money(iq.max!)}'
        : fmt.money(iq.amount);
    return _QcBox(
      ready: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  inspectionLabel(
                        context,
                        b.siteVisitFee ?? catalogSiteVisitFee(context),
                      ) ??
                      l.freeInspection,
                  style: context.strong,
                ),
              ),
              if (range.isNotEmpty) ...[Gaps.x12, Text(range)],
            ],
          ),
          if (b.siteVisit?.issue.isNotEmpty ?? false) ...[
            Gaps.y4,
            Text(b.siteVisit!.issue, style: context.smallMuted),
          ],
          Gaps.y12,
          if (b.canApproveVisit)
            AppButton(
              block: true,
              loading: _busy,
              icon: AppIcon.checkBold,
              label: l.requestInspection,
              onPressed: () async {
                setState(() => _busy = true);
                final r = await widget.data.repo.approveVisit(b.id);
                if (!mounted) return;
                setState(() => _busy = false);
                if (r.errorOrNull case final e?) {
                  AppToast.error(apiErrorText(context, e));
                }
              },
            ),
          if (b.canDeclineVisit) ...[
            Gaps.y6,
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              label: l.bfQuoteDecline,
              onPressed: () => showSheet<void>(
                context,
                label: l.bfQuoteDeclineT,
                builder: (ctx, close) => _DeclineQuoteSheet(
                  title: l.bfQuoteDeclineT,
                  sub: range,
                  close: close,
                  send: (why) => widget.data.repo.declineVisit(b.id, why),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _decline(Quotation q) {
    final l = context.l10n;
    final b = widget.b;
    final sub =
        '${visitShort(context, widget.data.catalog, b)} · '
        '${context.fmt.money(q.amount, exact: true)}';
    showSheet<void>(
      context,
      label: l.bfQuoteDeclineT,
      builder: (ctx, close) => _DeclineQuoteSheet(
        title: l.bfQuoteDeclineT,
        sub: sub,
        close: close,
        send: (why) => widget.data.repo.declineQuote(b.id, why),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    final data = widget.data;
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final company = companyName(context, data, b);
    if (b.pricing != 'quote') return const SizedBox.shrink();
    if (b.canApproveVisit || b.canDeclineVisit) return _siteVisit(b);
    final q = b.quote;
    if (q == null) {
      if (!const ['received', 'reviewing'].contains(b.status) &&
          !siteVisitStatuses.contains(b.status)) {
        return const SizedBox.shrink();
      }
      return _QcBox(
        child: Row(
          children: [
            const CssBox(
              width: 42,
              height: 42,
              color: CustomColors.paper2,
              radius: BorderRadius.all(Radius.circular(13)),
              alignment: Alignment.center,
              child: Spinner(size: 18),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.bfQuoteT, style: context.strong),
                  Text(l.bfQuoteWaiting(company), style: context.smallMuted),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (q.status == 'accepted') return const SizedBox.shrink();
    if (q.status == 'declined') {
      return _QcBox(
        flat: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l.bfQuoteT, style: context.strong),
                Gaps.x12,
                Text(
                  fmt.money(q.amount, exact: true),
                  style: type
                      .bodyFont(
                        size: type.baseSize,
                        weight: 600,
                        height: type.baseHeight,
                        color: CustomColors.ink3,
                      )
                      .copyWith(decoration: TextDecoration.lineThrough),
                ),
              ],
            ),
            Gaps.y4,
            Text(
              l.bfQuoteDeclinedNote +
                  (q.reason != null && q.reason!.isNotEmpty
                      ? ' “${q.reason}”'
                      : ''),
              style: context.smallMuted,
            ),
          ],
        ),
      );
    }
    final price = quotePrice(b, q);
    // The server's `expired` (its 3 days are over), or past its date.
    final expired = q.expired || widget.now > q.validUntil;
    final canAccept = !expired && b.canAcceptQuote != false;
    final canDecline = !expired && b.canDeclineQuote != false;
    final detail = q.detail;
    // Cash only for now against the API: nothing promises a card.
    final cashOnly = ref.watch(cashOnlyProvider);
    final online = !cashOnly && b.payMethod == 'online';
    final how = online
        ? BK.optLabel('payment', 'online', context.lang)
        : laterLabel(context, cashOnly ? 'cash' : b.payMethod);
    final valid = msToDate(q.validUntil);
    return _QcBox(
      ready: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CssBox(
                width: 42,
                height: 42,
                gradient: CustomColors.champBtn,
                radius: BorderRadius.all(Radius.circular(13)),
                alignment: Alignment.center,
                child: Ic(AppIcon.invoice, size: 21, color: Color(0xFF2A1E12)),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BkLabelRow(left: Text(l.bfQuoteT)),
                    const SizedBox(height: 2),
                    Money(
                      q.amount,
                      exact: true,
                      style: type.displayFont(
                        size: 30,
                        weight: 700,
                        em: -0.02,
                        height: 1.1,
                        color: CustomColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expired
                          ? (detail != null
                                ? l.quoteExpiredT
                                : l.bfQuoteExpired)
                          : l.bfQuoteValid(fmt.dateTime(valid)),
                      style: expired
                          ? context.tinyMuted.copyWith(color: CustomColors.err)
                          : context.tinyMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gaps.y12,
          DashedTop(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (detail != null)
                    QuoteDetailLines(detail: detail)
                  else
                    PriceLines(price: price, catalog: data.catalog),
                  KV(
                    k: l.total,
                    kind: KvKind.total,
                    child: Money(
                      q.amount,
                      exact: true,
                      style: type.displayFont(
                        size: 20,
                        em: -0.02,
                        height: type.baseHeight,
                        color: CustomColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gaps.y12,
          Text(
            '${q.note == 'inspection' ? l.bfQuoteNoteInspection : l.bfQuoteNoteReview} '
            '${l.bfQuotePayHow(how)}',
            style: context.tinyMuted,
          ),
          if (expired && detail != null) ...[
            Gaps.y8,
            Text(l.quoteExpiredB(company), style: context.smallMuted),
          ],
          if (canAccept) ...[
            Gaps.y12,
            AppButton(
              block: true,
              loading: _busy,
              icon: online ? AppIcon.lock : AppIcon.checkBold,
              label: online
                  ? l.bfQuoteAcceptPay(fmt.money(q.amount, exact: true))
                  : l.bfQuoteAccept,
              onPressed: _busy ? null : () => _accept(q),
            ),
          ],
          if (canDecline) ...[
            Gaps.y6,
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              label: l.bfQuoteDecline,
              onPressed: _busy ? null : () => _decline(q),
            ),
          ],
        ],
      ),
    );
  }
}

/// A 1px dashed rule along the top.
class DashedTop extends StatelessWidget {
  const DashedTop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: const _Dash(), child: child);
}

class _Dash extends CustomPainter {
  const _Dash();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = CustomColors.line2
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 3, 0.5), p);
    }
  }

  @override
  bool shouldRepaint(covariant _Dash oldDelegate) => false;
}

class _DeclineQuoteSheet extends StatefulWidget {
  const _DeclineQuoteSheet({
    required this.title,
    required this.sub,
    required this.close,
    required this.send,
  });

  final String title, sub;
  final VoidCallback close;
  final Future<dynamic> Function(String why) send;

  @override
  State<_DeclineQuoteSheet> createState() => _DeclineQuoteSheetState();
}

class _DeclineQuoteSheetState extends State<_DeclineQuoteSheet> {
  /// The server's decline reasons (`values.declineReasons`); the
  /// sample's in sample mode.
  List<ReasonOption> _why(BuildContext context) =>
      reasonsOf(context, 'declineReasons', [
        for (final k in const ['price', 'time', 'other_co', 'not_needed'])
          ReasonOption(
            k,
            Bilingual(context.t('bf_qd_$k'), context.t('bf_qd_$k')),
          ),
      ]);
  var _text = '';
  String? _pick;
  var _busy = false;

  Future<void> _go() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final picked = _why(context).where((x) => x.id == _pick).firstOrNull;
    final reason = [
      if (picked != null) context.fmt.l(picked.name),
      if (_text.trim().isNotEmpty) _text.trim(),
    ].join(' · ');
    final r = await widget.send(reason);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.isError as bool) {
      final e = r.errorOrNull;
      AppToast.error(
        e is AppException ? apiErrorText(context, e) : l.errGeneric,
      );
      return;
    }
    widget.close();
    AppToast.show(l.bfQuoteDeclinedToast);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: widget.title, sub: widget.sub, onClose: widget.close),
        SheetBody(
          gap: 16,
          children: [
            Text(l.bfQuoteDeclineB, style: context.smallMuted),
            ChipsRow(
              children: [
                for (final r in _why(context))
                  AppChip(
                    on: _pick == r.id,
                    label: context.fmt.l(r.name),
                    onTap: () =>
                        setState(() => _pick = _pick == r.id ? null : r.id),
                  ),
              ],
            ),
            Field(
              label: l.bfQuoteDeclineWhy,
              optional: true,
              child: AppTextArea(
                onChanged: (v) => _text = v,
                rows: 2,
                // `reason` takes 500 (the spec), with the chosen reason.
                maxLength: 440,
              ),
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.danger,
              loading: _busy,
              icon: AppIcon.close,
              label: l.bfQuoteDecline,
              onPressed: _go,
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              label: l.bfNotNow,
              onPressed: widget.close,
            ),
          ],
        ),
      ],
    );
  }
}

/// Everything the customer answered, folded away until they want it.
class AnswersCard extends StatefulWidget {
  const AnswersCard({super.key, required this.b});

  final Booking b;

  @override
  State<AnswersCard> createState() => _AnswersCardState();
}

class _AnswersCardState extends State<AnswersCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final type = context.type;
    final b = widget.b;
    final data = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(bookingDataProvider);
    final rows = answerRows(
      context,
      b.form!,
      b.attachments,
      data == null ? '' : companyName(context, data, b),
    );
    final steps = {for (final x in BK.steps) x['k']: BK.L(x, lang)};
    final groups = [
      for (final k in const [
        'service',
        'property',
        'schedule',
        'extras',
        'customer',
        'review',
      ])
        if (rows[k]!.any((r) => r.shown))
          (k, rows[k]!.where((r) => r.shown).toList()),
    ];
    final body = type.bodyFont(
      size: 13.5,
      height: 1.4,
      color: CustomColors.ink3,
    );
    final value = body.weight(500).copyWith(color: CustomColors.ink);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                children: [
                  const RowIc(
                    child: Ic(
                      AppIcon.clipboard,
                      size: 19,
                      color: CustomColors.ink2,
                    ),
                  ),
                  Gaps.x14,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.bfAnswers, style: type.rowTitle),
                        RowSub(BK.L(BK.cat(b.category), lang)),
                      ],
                    ),
                  ),
                  Gaps.x14,
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Motion.ease,
                    child: const Ic(
                      AppIcon.caretDown,
                      size: 18,
                      color: CustomColors.ink3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            FadeUp(
              duration: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, g) in groups.indexed) ...[
                      if (i > 0) Gaps.y16,
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          g.$1 == 'review' ? l.bfBilling : steps[g.$1]!,
                          style: type.bodyFont(
                            size: 13.5,
                            weight: 650,
                            height: type.baseHeight,
                            color: CustomColors.ink,
                          ),
                        ),
                      ),
                      for (final r in g.$2)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: CustomColors.line),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 9, child: Text(r.k, style: body)),
                              Gaps.x12,
                              Expanded(
                                flex: 12,
                                child: AnswerValue(row: r, style: value),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ask a partner company to cancel. The fee is shown before sending.
class CancelRequestSheet extends StatefulWidget {
  const CancelRequestSheet({
    super.key,
    required this.b,
    required this.data,
    required this.close,
  });

  final Booking b;
  final BookingData data;
  final VoidCallback close;

  @override
  State<CancelRequestSheet> createState() => _CancelRequestSheetState();
}

class _CancelRequestSheetState extends State<CancelRequestSheet> {
  String? _reason;
  var _note = '';
  var _busy = false;
  String? _err;

  Future<void> _go() async {
    final b = widget.b;
    final l = context.l10n;
    final company = companyName(context, widget.data, b);
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await widget.data.repo.requestCancel(b.id, _reason!, _note);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        widget.close();
        AppToast.show(l.crSentToast(company));
      },
      error: (e) => setState(
        () => _err = e.errorCode == 'already_requested'
            ? l.errAlreadyRequested
            : e.errorCode == 'cleany_no_cancel'
            ? l.cleanyNoCancelNote
            : e.errorCode == 'cannot_cancel'
            ? l.errCannotCancel
            // Anything else (offline, too late…): the server's own reason.
            : localizedAppMessage(context, e.message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    final data = widget.data;
    final l = context.l10n;
    final fmt = context.fmt;
    final q = data.repo.cancelQuote(b);
    final co = data.catalog.companyById(b.providerId);
    final company = fmt.l(co.name);
    final card = b.payMethod == 'online';
    final refund = fmt.money(q.refund, exact: true);
    final fee = fmt.money(q.fee, exact: true);
    // The fee's percentage is the booking's policy (the server's).
    final pct = q.feePct;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: l.crT,
          sub:
              '${visitShort(context, data.catalog, b)} · '
              '${fmt.date(b.startAt)}',
          onClose: widget.close,
        ),
        SheetBody(
          gap: 16,
          children: [
            CssBox(
              color: CustomColors.paper2,
              radius: const BorderRadius.all(Radius.circular(16)),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CoMark(
                    mark: co.mark,
                    color: Color(co.color),
                    color2: Color(co.color2),
                    logo: co.logo,
                    size: 34,
                  ),
                  Gaps.x12,
                  Expanded(
                    child: Text(
                      l.crWho(company),
                      style: context.type.small.copyWith(
                        color: CustomColors.ink2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (q.free)
              Note(
                icon: AppIcon.checkCircle,
                tone: NoteTone.ok,
                text: card
                    ? context.t('cr_free_refund', {
                        'v': refund,
                        'company': company,
                      })
                    : context.t('cr_free', {'v': refund, 'company': company}),
              )
            else
              Note(
                icon: AppIcon.warning,
                tone: NoteTone.warn,
                text: pct == null
                    ? l.crFeeAmount(company, fee)
                    : context.t(card ? 'cr_fee_refund' : 'cr_fee', {
                        'fee': fee,
                        'v': refund,
                        'pct': pct,
                        'company': company,
                      }),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  // Required: the red star.
                  child: BkLabelRow(
                    left: Text.rich(
                      TextSpan(
                        text: l.cancelWhy,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: CustomColors.err),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // The server's reasons (`values.cancelReasons`), as soon as
                // the config is in.
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(dashboardConfigProvider);
                    return ChipsRow(
                      children: [
                        for (final r in reasonsOf(
                          context,
                          'cancelReasons',
                          cancelReasons,
                        ))
                          AppChip(
                            on: _reason == r.id,
                            label: fmt.l(r.name),
                            onTap: () => setState(() => _reason = r.id),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
            Field(
              label: l.crNote,
              optional: true,
              child: AppTextArea(
                onChanged: (v) => _note = v,
                rows: 2,
                placeholder: l.crNotePh,
                // `limits.cancel_note` (A-5); the old cap if not sent.
                maxLength: BK.limitMax('cancel_note') ?? 300,
              ),
            ),
            if (_err != null) FormError(message: _err),
            AppButton(
              block: true,
              variant: ButtonVariant.danger,
              loading: _busy,
              icon: AppIcon.send,
              label: l.crSend,
              onPressed: _reason == null ? null : _go,
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              label: l.keepBooking,
              onPressed: widget.close,
            ),
          ],
        ),
      ],
    );
  }
}

/// `rebookOf`: an earlier booking's answers, or its services.
/// Why Reschedule is off, from the server's `reschedule.reason` (QA A9:
/// it was only said when it was too late).
class RescheduleNote extends StatelessWidget {
  const RescheduleNote({super.key, required this.rule, required this.company});

  final RescheduleRule rule;
  final String company;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = switch (rule.reason) {
      'late' =>
        rule.minHours != null
            ? l.reschedLate(rule.minHours!)
            : l.reschedLateNoHours,
      'cancel_pending' => l.reschedCancelPending(company),
      'closed' => l.reschedClosed,
      _ => null,
    };
    if (rule.allowed || text == null) return const SizedBox.shrink();
    return Text(text, textAlign: TextAlign.center, style: context.tinyMuted);
  }
}

/// The form's answers to book [b] again: a row of the list has none, so
/// its detail is read first (QA A4: Book again dropped the rooms,
/// bathrooms, frequency and materials).
Future<BookingPayload?> rebookFormOf(BookingRepository repo, Booking b) async {
  if (b.form != null) return b.form;
  await repo.reload(b.id);
  return repo.get(b.id)?.form;
}

Future<void> rebookOf(BuildContext context, WidgetRef ref, Booking b) async {
  final payLater = payLaterMethods.contains(b.payMethod) ? b.payMethod : null;
  BookingPayload? form = b.form;
  if (form == null && ref.read(useApiProvider)) {
    // The answers are read first: the screen loader meanwhile.
    final loader = ref.read(screenLoaderServiceProvider)..show();
    try {
      form = await rebookFormOf(
        await ref.read(bookingRepositoryProvider.future),
        b,
      );
    } finally {
      loader.hide();
    }
  }
  if (!context.mounted) return;
  if (form != null) {
    ref
        .read(bookingDraftProvider)
        .start(
          payload: payloadFor(earlier: form),
          provider: b.providerId,
          addressId: b.addressId,
          payLater: payLater ?? 'card_on_site',
          rebookOf: b.ref,
        );
    context.pushTo('${AppRoutes.bookCustomer}?draft=1');
    return;
  }
  final catalog = ref.read(catalogProvider).value;
  final kits = [
    for (final l in b.lines)
      ?(l.kitType != null
          ? catalog?.serviceKit(l.kitType!)
          : catalog?.serviceKit(l.serviceId)),
  ];
  if (kits.isEmpty) return;
  final first = kits.first.$1;
  final query = {
    'provider': b.providerId,
    'category': first,
    'types': kits.where((k) => k.$1 == first).map((k) => k.$2).join(','),
    'address': ?b.addressId,
    'later': ?payLater,
    'intro': '1',
  };
  context.pushTo(
    Uri(path: AppRoutes.bookCustomer, queryParameters: query).toString(),
  );
}

/// `.bk-card`.
class BookingCard extends ConsumerWidget {
  const BookingCard({super.key, required this.b, required this.data});

  final Booking b;
  final BookingData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final co = data.catalog.companyById(b.providerId);
    final canRate = b.status == 'completed' && b.reviewId == null;
    final req = b.cancelRequest?.status == 'pending';
    final tentative = b.tentative;
    final closedStatus = const ['completed', 'cancelled', 'quote_declined'];
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(22)),
      border: Border.all(color: CustomColors.line),
      shadows: Shadows.sh1,
      clip: true,
      padding: const EdgeInsets.all(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PressScale(
            scale: 1,
            haptic: false,
            onTap: () => context.pushTo(AppRoutes.bookingOf(b.id)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  VisitVisual(
                    booking: b,
                    catalog: data.catalog,
                    width: 72,
                    height: 88,
                    radius: const BorderRadius.all(Radius.circular(16)),
                  ),
                  Gaps.x14,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visitShort(context, data.catalog, b),
                          style: type.rowTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          whenDay(context, b),
                          style: type.displayFont(
                            size: context.isRtl ? 16 : 17,
                            weight: 650,
                            em: context.isRtl ? 0 : -0.015,
                            height: type.baseHeight,
                            color: CustomColors.ink,
                          ),
                        ),
                        RowSub(whenTime(context, b), mono: !tentative),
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
                            if (b.status == 'assigned' && b.arrivedAt != null)
                              AppPill(
                                label: l.bkArrived,
                                background: const Color(0xFFF4EAD6),
                                foreground: CustomColors.goldInk,
                                dot: true,
                                live: true,
                              ),
                            if (req)
                              AppPill(
                                label: l.crPendingPill,
                                background: CustomColors.warnSoft,
                                foreground: CustomColors.warn,
                                dot: true,
                              ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CoMark(
                                  mark: co.mark,
                                  color: Color(co.color),
                                  color2: Color(co.color2),
                                  logo: co.logo,
                                  size: 16,
                                ),
                                Gaps.x6,
                                Text(
                                  fmt.l(co.name),
                                  style: type.bodyFont(
                                    size: 12,
                                    weight: 600,
                                    height: type.baseHeight,
                                    color: CustomColors.ink3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Gaps.x14,
                  const Ic(
                    AppIcon.chev,
                    size: 16,
                    color: CustomColors.ink4,
                    flip: true,
                  ),
                ],
              ),
            ),
          ),
          if (canRate || closedStatus.contains(b.status))
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (canRate)
                    AppChip(
                      icon: AppIcon.starLine,
                      label: l.rateClean,
                      onTap: () => context.pushTo(AppRoutes.rateOf(b.id)),
                    ),
                  AppChip(
                    icon: AppIcon.refresh,
                    label: l.bookAgain,
                    onTap: () => rebookOf(context, ref, b),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Re-reads the clock every [every], for countdowns and tabs.
class NowTicker extends StatefulWidget {
  const NowTicker({super.key, required this.every, required this.builder});

  final Duration every;
  final WidgetBuilder builder;

  @override
  State<NowTicker> createState() => _NowTickerState();
}

class _NowTickerState extends State<NowTicker> {
  late final Stream<void> _ticks = Stream<void>.periodic(widget.every);

  @override
  Widget build(BuildContext context) => StreamBuilder<void>(
    stream: _ticks,
    builder: (context, _) => widget.builder(context),
  );
}

/// One of `/app/config`'s `values` lists as reasons (`{key, name}`); the
/// sample's own [sample] in sample mode.
List<ReasonOption> reasonsOf(
  BuildContext context,
  String list,
  List<ReasonOption> sample,
) {
  final c = ProviderScope.containerOf(context, listen: false);
  if (!c.read(useApiProvider)) return sample;
  return [
    for (final x
        in c.read(dashboardConfigProvider).value?.valuesOf(list) ??
            const <Map<String, dynamic>>[])
      if (x['key'] case final String key)
        ReasonOption(
          key,
          Bilingual('${x['name'] ?? key}', '${x['name'] ?? key}'),
        ),
  ];
}
