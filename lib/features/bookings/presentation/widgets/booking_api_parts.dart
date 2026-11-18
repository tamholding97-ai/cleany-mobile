import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/private_file_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import 'booking_parts.dart';
import 'private_video_page.dart';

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
            name: context.isRtl && (x.nameAr ?? '').isNotEmpty
                ? x.nameAr!
                : x.name,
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
          Text(iso(d.issue), style: context.smallMuted),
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
        // Whenever the API sends it, 0 too, as the booking and the
        // receipt show it (QA).
        if (d.vat != null)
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
          // A quotation: its own work, materials, labour and VAT; the
          // services' empty lines aren't shown (QA r4: "Water leak 0.00").
          if (b.pricing == 'quote' && b.quote?.detail != null)
            QuoteDetailLines(detail: b.quote!.detail!),
          for (final x in price?.lines ?? const <PriceLine>[])
            if (b.pricing != 'quote' || x.subtotal != 0)
              KvLine(
                name: BK.L(BK.typeOf(x.kitType)?.type, lang).isNotEmpty
                    ? BK.L(BK.typeOf(x.kitType)?.type, lang)
                    : x.kitType ?? '',
                calc: x.hours != null && x.rate != null
                    ? BK.text(
                        b.cleaners > 1 ? 'est_line' : 'est_line_1',
                        lang,
                        {'h': x.hours, 'n': b.cleaners, 'rate': x.rate},
                      )
                    : '',
                value: x.subtotal,
              ),
          // The cleaning materials, as every money line the API sends.
          // Named as on the review (the form's `est_materials`; QA A9).
          if ((price?.supplies ?? 0) != 0)
            KV(
              k: switch (BK.text('est_materials', lang)) {
                '' => l.bfQuoteMaterials,
                final t => t,
              },
              child: Money(price!.supplies, exact: true),
            ),
          if (m.subtotal != null && m.subtotal != m.total)
            KV(k: l.kvSubtotal, child: Money(m.subtotal!, exact: true)),
          if ((m.discount ?? 0) > 0)
            KV(
              k: l.kvDiscount,
              kind: KvKind.discount,
              v: '−${fmt.money(m.discount!, exact: true)}',
            ),
          // The VAT whenever the API sends it, 0 too, as the review shows
          // it (QA A9).
          if (m.vat != null && b.pricing != 'quote')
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
                  Text(l.dueBy(fmt.dateTime(until)), style: context.tinyMuted),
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
            PressScale(
              scale: 0.98,
              semanticLabel: context.l10n.videoLabel,
              onTap: () => openPrivateVideo(context, v),
              child: CssBox(
                color: CustomColors.paper2,
                radius: const BorderRadius.all(Radius.circular(14)),
                shadows: const [CssShadow.line(CustomColors.line)],
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Ic(AppIcon.play, size: 18, color: CustomColors.ink2),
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
                        context.l10n.mbN(
                          (v.sizeBytes / 1048576).toStringAsFixed(1),
                        ),
                        style: context.tinyMuted,
                      ),
                  ],
                ),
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
  const SiteVisitCard({
    super.key,
    required this.visit,
    required this.status,
    this.fee,
  });

  final SiteVisit visit;

  /// The booking's `policy.siteVisitFee` (C160): "Free inspection" for 0.
  final num? fee;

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
                    if (!inspected)
                      if (inspectionLabel(context, fee) case final price?)
                        Text(price, style: context.tinyMuted),
                    if (v.technician.isNotEmpty)
                      Text(
                        l.siteVisitTech(
                          v.technicianIn(ar: context.lang == 'ar'),
                        ),
                        style: context.tinyMuted,
                      ),
                  ],
                ),
              ),
              Gaps.x8,
              // The visit's own state, not the booking's ("Assigned"
              // belongs to the work, QA r4).
              StatusPill(
                status: switch (v.status) {
                  'done' || 'completed' || 'inspected' => 'inspected',
                  'scheduled' || 'booked' => 'visit_scheduled',
                  _ => status == 'inspected' ? 'inspected' : 'visit_scheduled',
                },
              ),
            ],
          ),
          if (v.issue.isNotEmpty) ...[
            Gaps.y12,
            Text(iso(v.issue), style: context.strong),
          ],
          if (v.findings.isNotEmpty) ...[
            Gaps.y4,
            // Typed text as one run (QA B #16: ".pressure is low").
            Text(iso(v.findings), style: context.smallMuted),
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

/// A failed upload's reason, in the app's language.
String uploadReasonText(BuildContext context, String reason) {
  final l = context.l10n;
  return switch (reason) {
    'too_many' => l.upErrTooMany,
    'photo_too_large' => l.upErrPhotoBig,
    'video_too_large' => l.upErrVideoBig,
    'total_too_large' => l.upErrTotalBig,
    'not_allowed' => l.upErrType,
    'closed' => l.upErrClosed,
    _ => l.upErrFailed,
  };
}

/// The request's photos and videos that didn't go up, each with why, and
/// "Send again" for those that can (until the work starts).
class FailedUploadsCard extends StatefulWidget {
  const FailedUploadsCard({
    super.key,
    required this.failed,
    required this.canRetry,
    required this.retry,
  });

  final List<FailedUpload> failed;
  final bool canRetry;
  final Future<ApiResult<int>> Function(
    void Function(int index, int count, double progress) onUpload,
  )
  retry;

  @override
  State<FailedUploadsCard> createState() => _FailedUploadsCardState();
}

class _FailedUploadsCardState extends State<FailedUploadsCard> {
  var _busy = false;
  String? _progress;

  Future<void> _retry() async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    final r = await widget.retry((i, n, p) {
      if (!mounted || p < 0) return;
      setState(
        () =>
            _progress = l.bfUploading(i + 1, n, (p.clamp(0, 1) * 100).round()),
      );
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      _progress = null;
    });
    r.when(
      success: (left) => left == 0
          ? AppToast.show(l.upSent)
          : AppToast.show(l.upFailedT(left), icon: AppIcon.warning),
      error: (e) =>
          AppToast.show(AppError.describe(context, e), icon: AppIcon.warning),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final retryable = widget.canRetry && widget.failed.any((f) => f.retryable);
    return CssBox(
      color: CustomColors.warnSoft,
      radius: const BorderRadius.all(Radius.circular(20)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.upFailedT(widget.failed.length), style: context.strong),
          for (final f in widget.failed)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text.rich(
                TextSpan(
                  text: '${f.file.name}: ',
                  style: type.small
                      .weight(600)
                      .copyWith(color: CustomColors.ink),
                  children: [
                    TextSpan(
                      text: uploadReasonText(context, f.reason),
                      style: type.small.copyWith(color: CustomColors.ink3),
                    ),
                  ],
                ),
              ),
            ),
          if (_progress != null)
            TinyMuted(_progress!, margin: const EdgeInsets.only(top: 8)),
          if (retryable) ...[
            Gaps.y10,
            AppButton(
              block: true,
              size: ButtonSize.sm,
              variant: ButtonVariant.soft,
              icon: AppIcon.refresh,
              loading: _busy,
              label: l.upRetry,
              onPressed: _retry,
            ),
          ],
        ],
      ),
    );
  }
}
