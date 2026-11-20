import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/domain/services/kit_windows.dart';
import '../../../catalog/presentation/widgets/company_widgets.dart';
import '../../domain/entities/upcoming_visit.dart';
import '../../../catalog/presentation/widgets/catalog_paint.dart';

const _steps = ['pending', 'confirmed', 'assigned', 'in_progress', 'completed'];

/// `UpcomingCard`.
class UpcomingCard extends StatelessWidget {
  const UpcomingCard({
    super.key,
    required this.visit,
    required this.catalog,
    required this.onOpen,
    this.counter,
    this.entrance = true,
  });

  final UpcomingVisit visit;
  final Catalog catalog;
  final VoidCallback onOpen;

  /// "1 of 3" beside the eyebrow, in the deck.
  final String? counter;

  /// Fades in once (not the deck's cards behind, nor a card moving up).
  final bool entrance;

  String _teamNames(BuildContext context, Fmt fmt) {
    final names = [for (final m in visit.team) fmt.l(m.short)];
    if (names.length <= 1) return names.isEmpty ? '' : names.first;
    return names.sublist(0, names.length - 1).join(context.l10n.listSep) +
        context.l10n.andLast +
        names.last;
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final co = catalog.companyById(visit.providerId);
    final windows = KitWindows(catalog.windows, catalog.hours);
    final tentative = visit.tentative;
    final day = tentative
        ? context.relDay(KitWindows.dayNoon(visit.date!))
        : context.relDay(visit.start);
    final time = tentative
        ? windows.text(visit.date!, visit.window ?? '', fmt.isAr)
        : fmt.timeRange(visit.start, visit.end);
    final hasTeam = visit.team.isNotEmpty;
    final statusKey = visit.status == 'received' && visit.quotePricing
        ? 'reviewing'
        : visit.status;
    final card = PressScale(
      onTap: onOpen,
      scale: 1,
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(26),
        shadows: const [
          CssShadow(y: 1, blur: 2, color: Color(0x0F1E1914)),
          CssShadow(y: 22, blur: 44, spread: -22, color: Color(0x801E1914)),
        ],
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The pill moves under the label when both don't fit (QA B
            // #13: "YOUR NEXT VI…" at 360 dp and font 1.3).
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                if (counter == null)
                  Eyebrow(l.nextClean, inline: false)
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Eyebrow(l.nextClean, inline: false)),
                      Gaps.x8,
                      Text(
                        counter!,
                        style: type.bodyFont(
                          size: 12,
                          weight: 600,
                          color: CustomColors.ink3,
                        ),
                      ),
                    ],
                  ),
                StatusPill(status: visit.status),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 14),
              child: Row(
                children: [
                  SvcVisual(
                    img: visit.img,
                    pos: visit.pos,
                    icon: AppIcon.fromName(visit.icon),
                    tint: visit.tint == null ? null : Color(visit.tint!),
                    companyColor: Color(co.color),
                    companyColor2: Color(co.color2),
                    isCleany: Catalog.isCleany(co.id),
                    width: 64,
                    height: 64,
                    radius: BorderRadius.circular(18),
                  ),
                  Gaps.x14,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fmt.l(visit.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.h3,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 2, 0, 1),
                          child: Row(
                            children: [
                              coMarkOf(co, 16),
                              Gaps.x6,
                              Flexible(
                                child: Text(
                                  fmt.l(co.name),
                                  style: type.bodyFont(
                                    size: 12.5,
                                    weight: 600,
                                    color: CustomColors.ink2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            day,
                            style: type.displayFont(
                              size: context.isRtl ? 18 : 20,
                              weight: 650,
                              em: context.isRtl ? 0 : -0.02,
                              height: 1.2,
                              color: CustomColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          visit.hours == null
                              ? time
                              : '$time · ${_hours(fmt, visit.hours!)}',
                          style: type.small.copyWith(color: CustomColors.ink3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _MiniProgress(status: visit.status),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: CustomColors.line)),
              ),
              child: Row(
                children: [
                  if (hasTeam) ...[
                    Avatars(
                      children: [
                        for (final m in visit.team)
                          Avatar(
                            name: fmt.l(m.name),
                            tone: m.tone == null ? null : Color(m.tone!),
                            small: true,
                          ),
                      ],
                    ),
                    Gaps.x10,
                  ],
                  Expanded(
                    child: Text(
                      hasTeam
                          ? l.teamAssigned(_teamNames(context, fmt))
                          : context.t('st_long_$statusKey', {
                              'names': '',
                              'time': visit.timeSet
                                  ? fmt.time(visit.start)
                                  : '',
                              'company': fmt.l(co.name),
                            }),
                      style: hasTeam
                          ? type.small
                          : type.small.copyWith(color: CustomColors.ink3),
                    ),
                  ),
                  Gaps.x10,
                  const Ic(
                    AppIcon.chev,
                    size: 16,
                    color: CustomColors.ink4,
                    flip: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (!entrance) return card;
    return FadeUp(
      duration: const Duration(milliseconds: 500),
      delay: const Duration(milliseconds: 100),
      child: card,
    );
  }
}

/// `MiniProgress`.
class _MiniProgress extends StatefulWidget {
  const _MiniProgress({required this.status});

  final String status;

  @override
  State<_MiniProgress> createState() => _MiniProgressState();
}

class _MiniProgressState extends State<_MiniProgress>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  int get _idx {
    const preStart = [
      'received',
      'reviewing',
      'visit_approval',
      'visit_approved',
      'visit_scheduled',
      'inspected',
      'quote_sent',
      'quote_accepted',
    ];
    return _steps.indexOf(
      preStart.contains(widget.status) ? 'pending' : widget.status,
    );
  }

  @override
  Widget build(BuildContext context) {
    final idx = _idx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
            if (i > 0) Gaps.x4,
            Expanded(
              child: i == idx
                  ? AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) {
                        final t = _c.value;
                        final p = Curves.easeInOut.transform(
                          t < 0.5 ? t * 2 : 2 - t * 2,
                        );
                        return Opacity(
                          opacity: 1 - 0.5 * p,
                          child: const _Bar(gradient: CustomColors.champ),
                        );
                      },
                    )
                  : _Bar(
                      color: i < idx ? CustomColors.gold : CustomColors.paper3,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({this.color, this.gradient});

  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) => CssBox(
    height: 4,
    color: color,
    gradient: gradient,
    radius: BorderRadius.circular(2),
  );
}

/// "3 hours", or "2.5 hours" for a part hour (never rounded up).
String _hours(Fmt fmt, num h) => h == h.roundToDouble()
    ? fmt.hoursLabel(h.toInt())
    : fmt.isAr
    ? '$h ساعة'
    : '$h hours';
