import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/private_file_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import 'booking_parts.dart';

/// What the API tells about a booking beyond the sample's: the final
/// quotation in full, the money's breakdown, what is still owed, the
/// inspection and the photos (private files, read with the token).

/// `quotes.final` in full: the issue, the work, materials and parts
/// (qty × price), labour, the time it takes and the VAT.
class QuoteDetailLines extends StatelessWidget {
  const QuoteDetailLines({super.key, required this.detail});

  final QuoteDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final head = type.bodyFont(
      size: 13,
      weight: 650,
      height: type.baseHeight,
      color: CustomColors.ink,
    );
    String qty(num q) => q == q.roundToDouble() ? '${q.round()}' : '$q';
    Widget items(String title, List<QuoteItem> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(title, style: head),
        ),
        for (final x in list)
          KvLine(
            name: x.name,
            calc: x.price > 0
                ? '${qty(x.qty)} × ${fmt.money(x.price, exact: true)}'
                : '',
            value: x.amount,
          ),
      ],
    );
    final d = detail;
    final duration = d.durationValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.issue.isNotEmpty) ...[
          Text(l.quoteIssue, style: head),
          Gaps.y4,
          Text(d.issue, style: context.smallMuted),
        ],
        if (d.work.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(l.quoteWork, style: head),
          ),
          for (final w in d.work)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Ic(
                      AppIcon.checkBold,
                      size: 13,
                      color: CustomColors.goldInk,
                    ),
                  ),
                  Gaps.x8,
                  Expanded(child: Text(w, style: context.smallMuted)),
                ],
              ),
            ),
        ],
        if (d.materials.isNotEmpty) items(l.quoteMaterials, d.materials),
        if (d.parts.isNotEmpty) items(l.quoteParts, d.parts),
        Gaps.y6,
        if (d.labour != null)
          KV(k: l.quoteLabour, child: Money(d.labour!, exact: true)),
        if (duration != null && duration > 0)
          KV(
            k: l.quoteTakes,
            v: d.durationUnit == 'days'
                ? l.daysN(duration.round())
                : hoursText(context, duration),
          ),
        if (d.vat != null && d.vat! > 0)
          KV(
            k: BK.vatPct != null
                ? BK.text('est_vat', context.lang, {'rate': BK.vatPct})
                : l.vatLabel,
            child: Money(d.vat!, exact: true),
          ),
      ],
    );
  }
}

/// The money as the API breaks it down (`booking.money` and `lines`): each
/// service, the subtotal, a discount, VAT, the total, and what the team
/// collected when it's less.
class MoneyCard extends StatelessWidget {
  const MoneyCard({super.key, required this.b});

  final Booking b;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final lang = context.lang;
    final m = b.money;
    final price = b.price;
    if (m == null || m.total == null) return const SizedBox.shrink();
    final method = m.paymentMethod ?? b.payMethod;
    final collected = m.collected;
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const RowIc(
                child: Ic(AppIcon.receipt, size: 19, color: CustomColors.ink2),
              ),
              Gaps.x10,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.priceBreakdown, style: context.strong),
                    Text(laterLabel(context, method), style: context.tinyMuted),
                  ],
                ),
              ),
            ],
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(0, 14, 0, 6),
            height: 1,
            color: CustomColors.line,
          ),
          for (final x in price?.lines ?? const <PriceLine>[])
            KvLine(
              name: BK.L(BK.typeOf(x.kitType)?.type, lang).isNotEmpty
                  ? BK.L(BK.typeOf(x.kitType)?.type, lang)
                  : x.kitType ?? '',
              calc: x.hours != null && x.rate != null
                  ? BK.text(b.cleaners > 1 ? 'est_line' : 'est_line_1', lang, {
                      'h': x.hours,
                      'n': b.cleaners,
                      'rate': x.rate,
                    })
                  : '',
              value: x.subtotal,
            ),
          if (m.subtotal != null && m.subtotal != m.total)
            KV(k: l.kvSubtotal, child: Money(m.subtotal!, exact: true)),
          if ((m.discount ?? 0) > 0)
            KV(
              k: l.kvDiscount,
              kind: KvKind.discount,
              v: '−${fmt.money(m.discount!, exact: true)}',
            ),
          if ((m.vat ?? 0) > 0)
            KV(
              k: BK.vatPct != null
                  ? BK.text('est_vat', lang, {'rate': BK.vatPct})
                  : l.vatLabel,
              child: Money(m.vat!, exact: true),
            ),
          KV(
            k: b.pricing == 'quote' ? l.bfQuoteTotal : l.total,
            kind: KvKind.total,
            child: Money(m.total!, exact: true),
          ),
          if (collected != null && collected > 0 && collected < m.total!)
            TinyMuted(
              l.payCollectedOf(
                fmt.money(collected, exact: true),
                fmt.money(m.total!, exact: true),
              ),
              margin: const EdgeInsets.only(top: 8),
            ),
        ],
      ),
    );
  }
}

/// What is still owed (`due`), paid to the team or the company: no card
/// payment in the app until the gateway comes.
class DueCard extends StatelessWidget {
  const DueCard({super.key, required this.due});

  final BookingDue due;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final v = fmt.money(due.amount, exact: true);
    final until = due.expiresAt == null ? null : msToDate(due.expiresAt!);
    return CssBox(
      color: CustomColors.goldSoft,
      radius: const BorderRadius.all(Radius.circular(20)),
      shadows: const [CssShadow.line(CustomColors.goldLine)],
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RowIc(
            gold: true,
            child: Ic(AppIcon.wallet, size: 19, color: CustomColors.goldInk),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.payDueT, style: context.strong),
                Text(
                  due.reason == 'late_fee'
                      ? l.dueLateFeeB(v)
                      : l.dueOutstandingB(v),
                  style: context.smallMuted,
                ),
                if (until != null)
                  Text(
                    l.dueBy('${fmt.date(until)}, ${fmt.time(until)}'),
                    style: context.tinyMuted,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Private photos and videos (`files`, `finishPhotos`): photos read with
/// the member's token; a video shows as a tile.
class RemoteFilesCard extends ConsumerWidget {
  const RemoteFilesCard({
    super.key,
    required this.title,
    required this.files,
    this.icon = AppIcon.image,
  });

  final String title;
  final List<RemoteFile> files;
  final AppIcon icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (files.isEmpty) return const SizedBox.shrink();
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BkLabelRow(left: Text(title)),
          ),
          RemoteFileGrid(files: files),
        ],
      ),
    );
  }
}

/// [files] as a grid: photos open full size; videos are named tiles.
class RemoteFileGrid extends ConsumerWidget {
  const RemoteFileGrid({super.key, required this.files});

  final List<RemoteFile> files;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = [
      for (final f in files)
        if (f.kind != 'video') ref.watch(privateImageProvider(f.url)),
    ];
    final videos = files.where((f) => f.kind == 'video').toList();
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PhotoGrid(images: images),
        if (videos.isNotEmpty) ...[
          if (images.isNotEmpty) Gaps.y10,
          for (final (i, v) in videos.indexed) ...[
            if (i > 0) Gaps.y8,
            CssBox(
              color: CustomColors.paper2,
              radius: const BorderRadius.all(Radius.circular(14)),
              shadows: const [CssShadow.line(CustomColors.line)],
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const Ic(AppIcon.video, size: 18, color: CustomColors.ink2),
                  Gaps.x10,
                  Expanded(
                    child: Text(
                      v.name.isEmpty ? context.l10n.videoLabel : v.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: CustomColors.ink),
                    ),
                  ),
                  if (v.sizeBytes > 0)
                    Text(
                      '${(v.sizeBytes / 1048576).toStringAsFixed(1)} MB',
                      style: context.tinyMuted,
                    ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// The site visit (`siteVisit`, guide §5.3): as soon as it's booked, its
/// day, time and technician; once done, the issue found, the technician's
/// notes and photos.
class SiteVisitCard extends StatelessWidget {
  const SiteVisitCard({super.key, required this.visit, required this.status});

  final SiteVisit visit;

  /// The booking's status (`visit_scheduled`, `inspected`...).
  final String status;

  @override
  Widget build(BuildContext context) {
    final v = visit;
    final booked = v.start != null;
    final inspected =
        v.issue.isNotEmpty || v.findings.isNotEmpty || v.photos.isNotEmpty;
    if (!booked && !inspected && v.technician.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final fmt = context.fmt;
    final start = v.start;
    final end = v.end;
    final when = start == null
        ? null
        : '${fmt.dateLong(start)} · '
              '${end != null ? fmt.timeRange(start, end) : fmt.time(start)}';
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RowIc(
                gold: !inspected,
                child: Ic(
                  inspected ? AppIcon.clipboard : AppIcon.calCheck,
                  size: 19,
                  color: inspected ? CustomColors.ink2 : CustomColors.goldInk,
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inspected ? l.inspectionT : l.siteVisitT,
                      style: context.strong,
                    ),
                    if (when != null) Text(when, style: context.smallMuted),
                    if (v.technician.isNotEmpty)
                      Text(
                        l.siteVisitTech(v.technician),
                        style: context.tinyMuted,
                      ),
                  ],
                ),
              ),
              Gaps.x8,
              StatusPill(status: status),
            ],
          ),
          if (v.issue.isNotEmpty) ...[
            Gaps.y12,
            Text(v.issue, style: context.strong),
          ],
          if (v.findings.isNotEmpty) ...[
            Gaps.y4,
            Text(v.findings, style: context.smallMuted),
          ],
          if (v.photos.isNotEmpty) ...[
            Gaps.y12,
            RemoteFileGrid(files: v.photos),
          ],
        ],
      ),
    );
  }
}
