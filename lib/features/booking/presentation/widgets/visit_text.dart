// `ui/visit.jsx`, `ui/pay.js` and the shared wording of a booking: names,
// dates, price lines, and every answer of the form as readable rows.
import '../../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import 'form_parts.dart';

String hoursText(BuildContext context, num h, {bool genitive = false}) {
  if (h == h.roundToDouble()) {
    return context.fmt.hoursLabel(h.toInt(), genitive: genitive);
  }
  return context.lang == 'ar' ? '${numText(h)} ساعة' : '${numText(h)} hours';
}

String hoursShortText(BuildContext context, num h) {
  if (h == h.roundToDouble()) return context.fmt.hoursShort(h.toInt());
  return context.lang == 'ar' ? '${numText(h)} س' : '${numText(h)} hrs';
}

/// A form type's name: the catalogue's (the API's), else the form's own.
String kitTypeName(BuildContext context, Catalog c, String? k) {
  final n = c.typeName(k);
  return n != null ? context.fmt.l(n) : BK.L(BK.typeOf(k)?.type, context.lang);
}

/// A category's name: the catalogue's (the API's), else the form's own.
String kitCatName(BuildContext context, Catalog c, String? k) {
  final n = c.catName(k);
  return n != null ? context.fmt.l(n) : BK.L(BK.cat(k), context.lang);
}

/// The API's own name for the service (in the app's language) when it
/// sent one, else the catalogue's or the form's.
String lineName(BuildContext context, Catalog c, BookingLine l) =>
    l.name != null
    ? context.fmt.l(l.name)
    : l.kitType != null
    ? kitTypeName(context, c, l.kitType)
    : context.fmt.l(c.serviceById(l.serviceId)?.name);

String lineIcon(Catalog c, BookingLine l) => l.kitType != null
    ? c.typeIcon(l.kitType!)
    : c.serviceById(l.serviceId)?.icon ?? 'broom';

/// The category's name while the services aren't known yet (a booking
/// from the API before its detail is read).
String visitName(BuildContext context, Catalog c, Booking b) => b.lines.isEmpty
    ? kitCatName(context, c, b.category)
    : b.lines.map((l) => lineName(context, c, l)).join(' + ');

String visitShort(BuildContext context, Catalog c, Booking b) {
  final first = b.lines.isEmpty
      ? kitCatName(context, c, b.category)
      : lineName(context, c, b.lines.first);
  return b.lines.length > 1
      // "+1" as one run, the way the list rows isolate it (Arabic header
      // read "1+").
      ? '$first ${iso('+${b.lines.length - 1}')}'
      : first;
}

String whenDay(BuildContext context, Booking b) => b.tentative
    ? context.relDay(BK.dayNoon(b.when!.date))
    : context.relDay(b.startAt);

String whenTime(BuildContext context, Booking b) => b.tentative
    ? BK.windowText(b.when!.date, b.when!.window, context.lang)
    : context.fmt.timeRange(b.startAt, b.endAt);

String whenFull(BuildContext context, Booking b) => b.tentative
    ? '${context.fmt.date(BK.dayNoon(b.when!.date))} · '
          '${BK.windowText(b.when!.date, b.when!.window, context.lang)}'
    : context.fmt.dateTime(b.startAt);

/// A booking's status in a word: the server's `statusLabel` for one the
/// app doesn't know (`updated`), else the app's own.
String statusTitle(BuildContext context, Booking b) =>
    b.status == 'updated' && (b.statusLabel ?? '').isNotEmpty
    ? b.statusLabel!
    : context.t('st_${b.status}');

String statusText(
  BuildContext context,
  Booking b, {
  required String names,
  required String time,
  required String company,
}) {
  if (b.status == 'updated' && (b.statusLabel ?? '').isNotEmpty) {
    return b.statusLabel!;
  }
  final k = b.status == 'received' && b.pricing == 'quote'
      ? 'reviewing'
      : b.status;
  return context.t('st_long_$k', {
    'names': names,
    'time': time,
    'company': company,
  });
}

String addrLabel(BuildContext context, SavedAddress a) {
  final named = kindOfLabel(a.label);
  if (a.label.isNotEmpty && named == null) return a.label;
  final l = context.l10n;
  return switch (named ?? a.kind) {
    'office' => l.addrOffice,
    'work' => l.addrWork,
    'other' => l.addrOther,
    'home' => l.addrHome,
    // A visit's own address (no kind): its building, else its type.
    _ =>
      a.buildingName.isNotEmpty
          ? a.buildingName
          : BK.optLabel('property_type', a.propertyType, context.lang),
  };
}

/// The building and the area's name (the form's areas: the server's).
String addrLine(BuildContext context, SavedAddress a) => [
  if (a.buildingName.isNotEmpty) iso(a.buildingName),
  BK.optLabel('areas', areaToKit(a.area) ?? a.area, context.lang),
].where((x) => x.isNotEmpty).join(context.l10n.listSep);

String teamNames(BuildContext context, BookingData data, Booking b) =>
    joinNames(
      context.l10n,
      data.repo.teamOf(b).map((e) => context.fmt.l(e.short)).toList(),
    );

/// "Grace", "Grace and Maria", "Grace, Maria and Joy" ("غريس وماريا").
String joinNames(AppLocalizations l, List<String> names) {
  if (names.length <= 1) return names.isEmpty ? '' : names.first;
  return names.sublist(0, names.length - 1).join(l.listSep) +
      l.andLast +
      names.last;
}

// ---- how it's paid ----
const payLaterMethods = ['card_on_site', 'pay_link'];

bool isAfterVisit(String m) => m == 'cash' || payLaterMethods.contains(m);

AppIcon payIcon(String m) => switch (m) {
  'online' => AppIcon.card,
  'card_on_site' => AppIcon.card,
  'pay_link' => AppIcon.link,
  _ => AppIcon.cash,
};

AppIcon payIconOf(Payment p) =>
    p.status == 'paid' && p.paidVia != null ? AppIcon.card : payIcon(p.method);

String laterLabel(BuildContext context, String m) {
  final l = context.l10n;
  return switch (m) {
    'cash' => l.payCod,
    'pay_link' => l.plLink,
    _ => l.plCard,
  };
}

String payLine(BuildContext context, Payment p) {
  final l = context.l10n;
  final m = p.method;
  String card() => p.card != null && p.card!.last4 != null
      ? ' · ${p.card!.brand} •••• ${p.card!.last4}'
      : '';
  if (m == 'online') return l.paidOnline + card();
  if (p.status == 'paid') return l.paidOnline + card();
  if (p.status == 'collected') {
    return m == 'card_on_site' ? l.plPaidCardTeam : l.plPaidCashTeam;
  }
  if (m == 'cash') return l.payCod;
  return l.payLaterHow(laterLabel(context, m));
}

/// `SvcVisual` for a booking (`visitSvc`).
class VisitVisual extends StatelessWidget {
  const VisitVisual({
    super.key,
    required this.booking,
    required this.catalog,
    required this.width,
    required this.height,
    required this.radius,
  });

  final Booking booking;
  final Catalog catalog;
  final double width, height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final co = catalog.companyById(b.providerId);
    final first = b.lines.isEmpty ? null : b.lines.first;
    final base = catalog.serviceById(first?.serviceId ?? b.serviceId);
    String? img = base?.img, pos = base?.pos, icon = base?.icon;
    int? tint;
    if (b.category != null) {
      final look = catalog.lookOf(b.category);
      img = look?.img;
      pos = look?.pos ?? pos;
      icon = first != null ? lineIcon(catalog, first) : look?.icon;
      tint = look?.tint;
    }
    return SvcVisual(
      img: img,
      pos: pos,
      icon: AppIcon.fromName(icon),
      tint: tint == null ? null : Color(tint),
      isCleany: Catalog.isCleany(co.id),
      companyColor: Color(co.color),
      companyColor2: Color(co.color2),
      width: width,
      height: height,
      radius: radius,
    );
  }
}

/// `.kv.kv-line`: a service over how it was worked out, then its amount.
class KvLine extends StatelessWidget {
  const KvLine({
    super.key,
    required this.name,
    required this.calc,
    required this.value,
  });

  final String name, calc;

  /// Null: no amount shown (the API sent none).
  final num? value;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: type.bodyFont(
                    size: 14.5,
                    weight: 500,
                    height: type.baseHeight,
                    color: CustomColors.ink2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  calc,
                  style: type.bodyFont(
                    size: 12.5,
                    height: type.baseHeight,
                    color: CustomColors.ink3,
                  ),
                ),
              ],
            ),
          ),
          if (value case final v?) ...[
            const SizedBox(width: 16),
            Money(
              v,
              exact: true,
              style: type.bodyFont(
                size: 14.5,
                weight: 500,
                height: type.baseHeight,
                color: CustomColors.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `PriceLines`.
class PriceLines extends StatelessWidget {
  const PriceLines({super.key, required this.price, required this.catalog});

  final BookingPrice price;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final lines = price.lines.isNotEmpty
        ? price.lines
        : [
            PriceLine(
              rate: price.rate,
              hours: price.hours,
              subtotal: price.subtotal,
            ),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final x in lines)
          KvLine(
            name: x.kitType == 'materials'
                ? l.bfQuoteMaterials
                : x.kitType != null
                ? kitTypeName(context, catalog, x.kitType)
                : x.serviceId != null
                ? fmt.l(catalog.serviceById(x.serviceId!)?.name)
                : l.cleaningWord,
            calc: price.kind == 'quote' || x.rate == null
                ? l.bfQuote
                : x.kitType != null
                ? BK.text(
                    price.cleaners > 1 ? 'est_line' : 'est_line_1',
                    context.lang,
                    {'h': x.hours, 'n': price.cleaners, 'rate': x.rate},
                  )
                : l.kvCalc(
                    fmt.money(x.rate!),
                    numText(x.hours ?? 0),
                    price.cleaners,
                  ),
            value: x.amountSent ? x.subtotal : null,
          ),
      ],
    );
  }
}

/// `EstimateLines`: the estimate, the offer and the total.
class EstimateLines extends StatelessWidget {
  const EstimateLines({
    super.key,
    required this.price,
    this.recurring = false,
    this.settled = false,
  });

  /// The visit is done (or this is its receipt): "Total", not "Estimated
  /// total".
  final bool settled;

  final BookingPrice price;
  final bool recurring;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final fmt = context.fmt;
    final d = price.discount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final x in price.lines)
          KvLine(
            name: BK.L(BK.typeOf(x.kitType)?.type, lang),
            calc: BK.text(
              price.cleaners > 1 ? 'est_line' : 'est_line_1',
              lang,
              {'h': x.hours, 'n': price.cleaners, 'rate': x.rate},
            ),
            value: x.subtotal,
          ),
        if (price.supplies != 0)
          KV(
            k: BK.text('est_materials', lang),
            child: Money(price.supplies, exact: true),
          ),
        if (d != null)
          KV(
            k: context.t('kv_discount_${d.kind}', {'pct': d.pct}),
            kind: KvKind.discount,
            v: '−${fmt.money(d.amount, exact: true)}',
          ),
        // The rate in the label only when the server gave it.
        KV(
          k: BK.vatPct != null
              ? BK.text('est_vat', lang, {'rate': BK.vatPct})
              : context.l10n.vatLabel,
          child: Money(price.tax, exact: true),
        ),
        if (recurring)
          _RecurringTotal(total: price.total)
        else
          KV(
            k: settled ? context.l10n.total : BK.text('est_total', lang),
            kind: KvKind.total,
            child: AnimatedMoney(price.total, exact: true),
          ),
      ],
    );
  }
}

/// `KV.total` whose label carries a muted "per visit".
class _RecurringTotal extends StatelessWidget {
  const _RecurringTotal({required this.total});

  final num total;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final lang = context.lang;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: CustomPaint(
        foregroundPainter: const _DashedTop(),
        child: Padding(
          padding: const EdgeInsets.only(top: 15, bottom: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: BK.text('est_total', lang),
                    children: [
                      TextSpan(
                        text: ' · ${BK.text('est_per_visit', lang)}',
                        style: type.tiny.copyWith(color: CustomColors.ink3),
                      ),
                    ],
                  ),
                  style: type.bodyFont(
                    size: 14.5,
                    weight: 600,
                    height: type.baseHeight,
                    color: CustomColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              AnimatedMoney(
                total,
                exact: true,
                style: type
                    .displayFont(size: 24, em: -0.02, height: type.baseHeight)
                    .copyWith(color: CustomColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedTop extends CustomPainter {
  const _DashedTop();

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
  bool shouldRepaint(covariant _DashedTop oldDelegate) => false;
}

/// One line of the answers.
class AnswerRow {
  const AnswerRow(this.k, this.v, {this.ltr = false, this.mapLink = false});

  final String k;
  final String? v;
  final bool ltr, mapLink;

  bool get shown => v != null && v!.isNotEmpty;
}

/// `answerRows`: every answer, for the review step and the booking page.
Map<String, List<AnswerRow>> answerRows(
  BuildContext context,
  BookingPayload raw, [
  List<BookingAttachment> attachments = const [],
  String company = '',
]) {
  // Only the answers that still apply, as the request sends them (final
  // QA #1: "Property size 150 m²" after switching Office → Apartment).
  final p = BK.prune(raw);
  final lg = context.lang;
  final l = context.l10n;
  final fam = BK.family(BK.get(p, 'category'));
  final pt = BK.get(p, 'property_type');
  String fl(String k) => BK.fieldLabel(k, lg, fam, pt);
  String unit(String k) => BK.fieldLabel(k, lg, fam, pt, 'unit');
  // The server's options name the company (`{company} brings it`, C148).
  String named(String s) => BK.fill(s, {'company': company});
  String? opt(String list, Object? v) {
    if (v == null || v == '') return null;
    if (v is List) {
      return v
          .map((x) => named(BK.optLabel(list, x, lg)))
          .join(lg == 'ar' ? '، ' : ', ');
    }
    return named(BK.optLabel(list, v, lg));
  }

  String? str(Object? v) => v == null || v == '' ? null : '$v';
  // The member's own words: isolated, so an English note in Arabic keeps
  // its full stop on its own side.
  String? said(Object? v) => v == null || v == '' ? null : iso('$v');
  // A measure of 0 wasn't answered (QA: "Property size 0 m²").
  String? measure(Object? v) => v == null || v == '' || v == 0 ? null : '$v';
  String? listOpt(String list, Object? v) =>
      v is List && v.isNotEmpty ? opt(list, v) : null;

  final c = BK.get(p, 'customer_type');
  final workers = BK.get(p, 'workers');
  final cat = BK.cat(BK.get(p, 'category'));
  final alt = BK.get(p, 'alt_date') as String?;
  return {
    'customer': [
      AnswerRow(fl('name'), str(BK.get(p, 'name'))),
      AnswerRow(
        fl('mobile'),
        str(BK.get(p, 'mobile')) == null
            ? null
            : BK.fmtPhone(BK.get(p, 'mobile')),
        ltr: true,
      ),
      AnswerRow(fl('email'), str(BK.get(p, 'email')), ltr: true),
      AnswerRow(fl('customer_type'), opt('customer_type', c)),
      AnswerRow(
        fl('company'),
        c == 'business' ? str(BK.get(p, 'company')) : null,
      ),
    ],
    'service': [
      AnswerRow(fl('category'), cat != null ? BK.L(cat, lg) : null),
      AnswerRow(fl('types'), BK.typesText(p, lg)),
      AnswerRow(fl('description'), said(BK.get(p, 'description'))),
      AnswerRow(fl('started'), opt('started', BK.get(p, 'started'))),
      AnswerRow(fl('urgency'), opt('urgency', BK.get(p, 'urgency'))),
      AnswerRow(
        fl('problem_location'),
        listOpt('problem_location', BK.get(p, 'problem_location')),
      ),
      AnswerRow(
        fl('required_services'),
        listOpt('required_services', BK.get(p, 'required_services')),
      ),
      AnswerRow(fl('contract'), opt('contract', BK.get(p, 'contract'))),
    ],
    'property': [
      AnswerRow(fl('property_type'), opt('property_type', pt)),
      AnswerRow(
        fl('facility_type'),
        opt('facility_type', BK.get(p, 'facility_type')),
      ),
      AnswerRow(
        fl('size'),
        measure(BK.get(p, 'size')) == null
            ? null
            : '${BK.get(p, 'size')} ${unit('size')}',
      ),
      AnswerRow(
        fl('total_area'),
        measure(BK.get(p, 'total_area')) == null
            ? null
            : '${BK.get(p, 'total_area')} ${unit('total_area')}',
      ),
      AnswerRow(
        fl('rooms'),
        fam == 'cleaning' ? str(BK.get(p, 'rooms')) : null,
      ),
      AnswerRow(
        fl('bathrooms'),
        fam == 'cleaning' ? str(BK.get(p, 'bathrooms')) : null,
      ),
      AnswerRow(fl('floors'), measure(BK.get(p, 'floors'))),
      AnswerRow(fl('facility_units'), measure(BK.get(p, 'facility_units'))),
      AnswerRow(fl('units'), measure(BK.get(p, 'units'))),
      AnswerRow(fl('frequency'), opt('frequency', BK.get(p, 'frequency'))),
      AnswerRow(l.bfLocationT, BK.addressText(p, lg)),
      // The pin is the address's own (no "Google Maps location" row).
      AnswerRow(fl('access'), said(BK.get(p, 'access'))),
    ],
    'schedule': [
      // The type under "Booking type" (Scheduled / Immediate), the day and
      // time under their own label (QA r4).
      if (fam != 'facility')
        AnswerRow(
          fl('booking_type'),
          opt('booking_type', BK.get(p, 'booking_type') ?? 'scheduled'),
        ),
      if (fam == 'facility' || BK.get(p, 'booking_type') != 'immediate')
        AnswerRow(fl('date'), BK.whenText(p, lg)),
      AnswerRow(fl('alt_date'), alt != null ? BK.dateText(alt, lg) : null),
    ],
    'extras': [
      AnswerRow(fl('instructions'), said(BK.get(p, 'instructions'))),
      // "The team brings it": right for Cleany and a partner company.
      AnswerRow(
        fl('equipment'),
        BK.get(p, 'equipment') == 'cleany'
            ? l.bfTeamBringsIt
            : opt('provider', BK.get(p, 'equipment')),
      ),
      AnswerRow(
        fl('materials'),
        fam != 'cleaning'
            ? null
            : BK.get(p, 'materials') == 'cleany'
            ? l.bfTeamBringsThem
            : opt('materials', BK.get(p, 'materials')),
      ),
      AnswerRow(
        fl('workers'),
        workers != null && workers != 'auto'
            ? opt('workers', workers)
            : fam == 'cleaning' || workers != null
            ? opt('workers', workers ?? 'auto')
            : null,
      ),
      AnswerRow(
        fl('attachments'),
        attachments.isEmpty
            ? null
            : l.bfAttachCount(attachments.length, BK.photoLimit ?? 0),
      ),
    ],
    'review': [
      AnswerRow(
        fl('tax_number'),
        c == 'business' ? str(BK.get(p, 'tax_number')) : null,
      ),
    ],
  };
}

/// `dd`/`.bd-ans-row`'s value: a `<bdi dir=ltr>` keeps its reading order but
/// still sits at the end of the line.
class AnswerValue extends StatelessWidget {
  const AnswerValue({super.key, required this.row, required this.style});

  final AnswerRow row;
  final TextStyle style;

  @override
  // The customer's own words (or English) inside an Arabic line keep
  // their punctuation in place: one isolated run (QA r5).
  Widget build(BuildContext context) => Text(
    row.ltr ? row.v! : iso(row.v!),
    textDirection: row.ltr ? TextDirection.ltr : null,
    textAlign: row.ltr
        ? (context.isRtl ? TextAlign.left : TextAlign.right)
        : TextAlign.end,
    style: row.mapLink ? style.size(12.5) : style,
  );
}

/// "Zone 66 · Street 360 · Bldg 12" with only the parts it has (never
/// "Zone  ·").
String plateText(AppLocalizations l, String zone, String street, String bldg) =>
    [
      if (zone.trim().isNotEmpty) l.plateZ(iso(zone.trim())),
      // A name that already says "Street" isn't prefixed again (QA r5:
      // "Street QA Kahraba Street"). Each part one run: an English street
      // name no longer splits the Arabic line (QA B #16).
      if (street.trim().isNotEmpty)
        RegExp(r'\bstreet\b|\bst\.|شارع', caseSensitive: false).hasMatch(street)
            ? iso(street.trim())
            : l.plateS(iso(street.trim())),
      if (bldg.trim().isNotEmpty) l.plateB(iso(bldg.trim())),
    ].map(iso).join(' · ');

/// A job title from the API ("Cleaner", "Team leader", "AC technician")
/// in the app's language when it's a known role, as the partner app does;
/// anything else as the server sent it, as one run (QA r5).
String jobTitleText(AppLocalizations l, String raw) {
  final t = raw.trim().toLowerCase().replaceAll(RegExp(r'[_-]'), ' ');
  if (const {'lead', 'team lead', 'team leader', 'leader'}.contains(t)) {
    return l.roleLead;
  }
  if (const {'cleaner', 'cleaning'}.contains(t)) return l.roleCleaner;
  if (t == 'tech' || t.endsWith('technician')) return l.roleTech;
  return iso(raw.trim());
}

/// The inspection's price from the API (`siteVisitFee`, C160): "Free
/// inspection" for 0, "Inspection QAR 50" for a fee; null when the server
/// didn't say (the neutral wording stays). Never the app's own claim.
String? inspectionLabel(BuildContext context, num? fee) {
  if (fee == null || fee < 0) return null;
  final l = context.l10n;
  return fee == 0 ? l.inspectionFree : l.inspectionFee(context.fmt.money(fee));
}

/// The catalogue's inspection fee (`booking.policy.siteVisitFee`), for the
/// quotation flow before a booking exists; null until it's read.
num? catalogSiteVisitFee(BuildContext context) {
  try {
    return ProviderScope.containerOf(
      context,
      listen: false,
    ).read(catalogProvider).value?.policy.siteVisitFee;
  } catch (_) {
    return null; // No ProviderScope (a bare widget test).
  }
}

/// A "priced by quotation" line with what the inspection costs (C160):
/// "Free inspection, then a quotation" for 0, [neutral] and the fee for a
/// fee, [neutral] alone when the server didn't say.
String quoteFlowText(BuildContext context, String neutral, [num? fee]) {
  final f = fee ?? catalogSiteVisitFee(context);
  if (f == null || f < 0) return neutral;
  if (f == 0) return context.l10n.quoteAfterFreeInspection;
  return '$neutral · ${inspectionLabel(context, f)}';
}
