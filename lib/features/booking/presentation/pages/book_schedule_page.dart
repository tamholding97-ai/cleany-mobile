import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/entities/catalog.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';
import '../widgets/schedule_parts.dart';

/// Step 04: date and time of day.
class BookSchedulePage extends ConsumerStatefulWidget {
  const BookSchedulePage({super.key});

  @override
  ConsumerState<BookSchedulePage> createState() => _BookSchedulePageState();
}

class _BookSchedulePageState extends ConsumerState<BookSchedulePage>
    with StepChecks {
  late bool _alt = BK.get(draft.p, 'alt_date') != null;

  String? _daysKey;
  List<DayInfo> _days = const [];

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(bookingDataProvider);
    final d = ref.watch(bookingDraftProvider);
    if (data == null) return const FormShellSkeleton(n: 4);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) => _build(context, data, d),
    );
  }

  /// `useMemo` over the answers that change the visit, the data and the
  /// minute: 31 days of availability is the heaviest read in the form.
  List<DayInfo> _daysFor(BookingData data, BookingDraft d, int now) {
    final p = d.p;
    final key = jsonEncode([
      BK.typesIn(p),
      p['property'],
      BK.get(p, 'workers'),
      d.providerId,
      data.version,
      now ~/ 60000,
    ]);
    if (key != _daysKey) {
      _daysKey = key;
      _days = data.repo.days(p, d.providerId);
    }
    return _days;
  }

  Widget _build(BuildContext context, BookingData data, BookingDraft d) {
    final l = context.l10n;
    final lang = context.lang;
    final fmt = context.fmt;
    final p = d.p;
    final pid = d.providerId;
    final now = ref.read(bookingClockProvider)();
    final fam = familyOf(p);
    String fl(String k, [String? part]) =>
        BK.fieldLabel(k, lang, fam, BK.get(p, 'property_type'), part);
    final fields = BK.fields('schedule', p);
    bool has(String k) => fields.any((f) => f.k == k);
    final day = BK.get(p, 'date') as String?;
    final days0 = _daysFor(data, d, now);
    final picked = days0.where((x) => x.day == day).firstOrNull;
    final noTeamNow = picked != null
        ? picked.noTeam
        : days0.isNotEmpty &&
              days0.every((x) => !x.any) &&
              days0.any((x) => x.noTeam);
    final cat = BK.get(p, 'category');
    final others =
        cat is String &&
            data.catalog.partnersOf(cat).any((c) => c.id != d.providerId) ||
        (cat is String &&
            !Catalog.isCleany(d.providerId) &&
            data.catalog.coCats('cleany').any((c) => c.k == cat));
    final bookingType = BK.get(p, 'booking_type');
    final window = BK.get(p, 'window') as String?;
    final days = _daysFor(data, d, now);
    final wins = day != null
        ? data.repo.windows(p, day, pid)
        : const <WindowInfo>[];
    final earliest = fam != 'facility' ? data.repo.earliest(p, pid) : null;
    // The free times aren't in yet: they would all read as taken.
    final pending = data.repo.availabilityPending(p, pid);
    // More than one visit with this company can be (C153): say so, not
    // "No team" or empty days.
    final tooLong = data.repo.visitTooLong(p, pid);
    final company = fmt.l(data.catalog.companyById(pid).name);
    if (window != null &&
        day != null &&
        wins.isNotEmpty &&
        !wins.any((w) => w.k == window && w.ok)) {
      // A chosen time of day that is no longer open is cleared.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && BK.get(d.p, 'window') == window) d.setP('window', null);
      });
    }
    final cleaning = fam == 'cleaning';
    final alt = BK.get(p, 'alt_date') as String?;
    return FormShell(
      n: 4,
      onNext: () {
        // Too long for one visit: the note says why; no generic "Please
        // fill this in" under it (C153).
        if (tooLong) {
          AppToast.show(l.bfTooLong(company), icon: AppIcon.warning);
          return;
        }
        if (check('schedule')) context.pushTo(AppRoutes.bookExtras);
      },
      children: [
        if (has('booking_type'))
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(fl('booking_type')),
              for (final o in BK.opts('booking_type'))
                RadioCard(
                  on: bookingType == o['k'],
                  onTap: () => d.setP('booking_type', o['k']),
                  icon: o['k'] == 'immediate'
                      ? AppIcon.lightning
                      : AppIcon.calendar,
                  title: BK.L(o, lang),
                  // While the free times load: a placeholder, never "No
                  // team is free…" before a real answer (QA B #2).
                  child: o['k'] == 'immediate' && pending
                      ? const SkeletonArea(
                          child: Padding(
                            padding: EdgeInsets.only(top: 5),
                            child: Skeleton(width: 190, height: 12, radius: 6),
                          ),
                        )
                      : null,
                  sub: o['k'] == 'immediate' && (pending || tooLong)
                      ? null
                      : o['k'] == 'immediate'
                      ? (earliest != null
                            ? l.bfEarliest(
                                l.bfNextWindow(
                                  context.relDay(BK.dayNoon(earliest.day)),
                                  BK.windowText(
                                    earliest.day,
                                    earliest.window,
                                    lang,
                                  ),
                                ),
                              )
                            // As far ahead as the form books (`daysAhead`).
                            : l.bfEarliestNone(
                                '${BK.hours['days_ahead'] ?? ''}',
                              ))
                      : BK.L(o, lang, 'sub'),
                ),
              if (bookingType == 'immediate')
                Note(
                  icon: AppIcon.phone,
                  text: BK.text('immediate_note', lang),
                ),
            ],
          ),
        if (has('date'))
          BfSection.stack(
            gap: 0,
            children: [
              BfLabel(
                fl('date'),
                sub: day != null ? fmt.monthYear(BK.dayNoon(day)) : null,
              ),
              if (tooLong)
                Note(
                  icon: AppIcon.warning,
                  tone: NoteTone.warn,
                  text: l.bfTooLong(company),
                )
              else if (pending)
                ScheduleSkeleton(windows: has('window'))
              else
                DayStrip(
                  days: days,
                  value: day,
                  now: now,
                  promo: cleaning,
                  onPick: (x) => d.patch((y) {
                    final s = y['schedule'] as Map;
                    s['date'] = x;
                    if (s['alt_date'] == x) s['alt_date'] = null;
                  }),
                ),
              // Every day: no team for these services (not booked up).
              // Other companies may do them (guide §4.1).
              // For the day picked (or, none yet, when no day has a time):
              // recomputed with the answers, never left from before (QA r4).
              if (noTeamNow)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Note(
                    icon: AppIcon.info,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          others
                              ? '${context.l10n.bfNoTeamDays} '
                                    '${context.l10n.bfNoTeamOthers}'
                              : context.l10n.bfNoTeamDays,
                        ),
                        // Only when another company offers it (QA r4).
                        if (others)
                          LinkButton(
                            label: context.l10n.bfOtherCompanies,
                            onPressed: () {
                              final cat = BK.get(d.p, 'category');
                              if (cat is String) {
                                context.pushTo(AppRoutes.kitCategoryOf(cat));
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              // The server's morning offer: its own percentage and days.
              if (cleaning && data.catalog.policy.hasMorningOffer)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Sparkle(size: 9),
                      Gaps.x6,
                      Flexible(
                        child: Text(
                          l.bfMorningOffer(
                            data.catalog.policy.morningPct!,
                            weekdaysText(
                              data.catalog.policy.morningDays,
                              context.lang,
                            ),
                          ),
                          style: context.type.tiny.copyWith(
                            color: CustomColors.ink3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ErrLine(E('date')),
            ],
          ),
        if (has('window') && day != null && !pending)
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(fl('window'), sub: context.relDay(BK.dayNoon(day))),
              // The day's own start time (the service hours).
              if (BK.lateStart(day, lang) case final t?)
                Note(icon: AppIcon.info, text: context.l10n.dayStartsAt(t)),
              WindowCards(
                wins: wins,
                value: window,
                promo: cleaning,
                promoPct: data.catalog.policy.morningPct,
                onPick: (k) => d.setP('window', k),
              ),
              ErrLine(E('window')),
              // The server's note names Cleany; a partner's booking names
              // the partner (QA r3).
              // The server's note with the booking's company in it; an older
              // note without the placeholder names Cleany, so a partner's
              // booking says its own (QA r3/r5).
              TinyMuted(
                BK.textTakes('confirm_note', 'company') || Catalog.isCleany(pid)
                    ? BK.text('confirm_note', lang, {
                        'company': context.fmt.l(
                          data.catalog.companyById(pid).name,
                        ),
                      })
                    : context.l10n.bfConfirmNoteCo(
                        context.fmt.l(data.catalog.companyById(pid).name),
                      ),
                margin: const EdgeInsets.fromLTRB(2, 2, 2, 0),
              ),
            ],
          ),
        if (has('alt_date') && (!has('date') || day != null))
          BfSection.stack(
            gap: 8,
            children: _alt
                ? [
                    BfLabel(
                      fl('alt_date'),
                      req: false,
                      sub: fl('alt_date', 'hint'),
                    ),
                    DayStrip(
                      days: days,
                      value: alt,
                      exclude: day,
                      now: now,
                      promo: false,
                      onPick: (x) {
                        if (x == day) {
                          AppToast.show(l.bfESame, icon: AppIcon.info);
                        } else {
                          d.setP('alt_date', x);
                        }
                      },
                    ),
                    ErrLine(E('alt_date')),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PressScale(
                        scale: 1,
                        haptic: false,
                        onTap: () {
                          setState(() => _alt = false);
                          d.setP('alt_date', null);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Ic(
                                AppIcon.close,
                                size: 18,
                                color: CustomColors.goldInk,
                              ),
                              Gaps.x4,
                              Text(
                                l.bfAltRemove,
                                style: context.type.linkBtn.copyWith(
                                  color: CustomColors.goldInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]
                : [
                    _AddAlt(
                      title: l.bfAltAdd,
                      sub: fl('alt_date', 'hint'),
                      onTap: () => setState(() => _alt = true),
                    ),
                  ],
          ),
      ],
    );
  }
}

/// `.bf-add`: a dashed row that opens the alternative date.
class _AddAlt extends StatelessWidget {
  const _AddAlt({required this.title, required this.sub, required this.onTap});

  final String title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return DashedPress(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        child: Row(
          children: [
            const Ic(AppIcon.calPlus, size: 22, color: CustomColors.goldInk),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: type.rowTitle),
                  RowSub(sub),
                ],
              ),
            ),
            Gaps.x12,
            const Ic(AppIcon.plus, size: 18, color: CustomColors.ink3),
          ],
        ),
      ),
    );
  }
}

/// A `1.5px dashed var(--line-2)` box; fills when pressed.
class DashedPress extends StatefulWidget {
  const DashedPress({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 18,
    this.background,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final Color? background;

  @override
  State<DashedPress> createState() => _DashedPressState();
}

class _DashedPressState extends State<DashedPress> {
  var _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _down = true),
    onTapUp: (_) => setState(() => _down = false),
    onTapCancel: () => setState(() => _down = false),
    onTap: widget.onTap,
    child: CustomPaint(
      foregroundPainter: DashedBorderPainter(radius: widget.radius),
      child: CssBox(
        color: _down ? CustomColors.paper2 : widget.background,
        radius: BorderRadius.all(Radius.circular(widget.radius)),
        child: widget.child,
      ),
    ),
  );
}

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({this.radius = 18});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = CustomColors.line2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4.5), paint);
        d += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter old) => old.radius != radius;
}

/// "Sun, Mon, Tue, Wed" (0 = Sunday), in the app's language.
String weekdaysText(List<int> days, String lang) {
  final f = DateFormat.E(lang);
  // 2026-11-15 is a Sunday.
  return [for (final d in days) f.format(DateTime(2026, 11, 15 + d))]
      .join(lang == 'ar' ? '، ' : ', ');
}
