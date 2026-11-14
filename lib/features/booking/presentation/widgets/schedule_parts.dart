import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_kit.dart';
import 'form_parts.dart';

/// `DayStrip`: a row of days that runs past the gutters and keeps the
/// chosen one centred.
class DayStrip extends StatefulWidget {
  const DayStrip({
    super.key,
    required this.days,
    required this.value,
    required this.onPick,
    required this.now,
    this.exclude,
    this.promo = true,
  });

  final List<DayInfo> days;
  final String? value, exclude;
  final ValueChanged<String> onPick;
  final int now;
  final bool promo;

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  static const _w = 58.0, _gap = 8.0;
  final _c = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _center(false));
  }

  @override
  void didUpdateWidget(DayStrip old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _center(true));
    }
  }

  void _center(bool animate) {
    if (!mounted || !_c.hasClients || widget.value == null) return;
    final i = widget.days.indexWhere((x) => x.day == widget.value);
    if (i < 0) return;
    final pos = _c.position;
    final target =
        (kGutter + i * (_w + _gap) + _w / 2 - pos.viewportDimension / 2).clamp(
          pos.minScrollExtent,
          pos.maxScrollExtent,
        );
    if (animate) {
      _c.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _c.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 94,
    child: OverflowBox(
      maxWidth: MediaQuery.sizeOf(context).width,
      child: ListView.separated(
        controller: _c,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 8),
        itemCount: widget.days.length,
        separatorBuilder: (_, _) => const SizedBox(width: _gap),
        itemBuilder: (context, i) {
          final x = widget.days[i];
          return _Day(
            key: ValueKey(x.day),
            info: x,
            today: x.day == BK.today(widget.now),
            on: x.day == widget.value,
            off: !x.any || x.day == widget.exclude,
            promo: widget.promo,
            onTap: () {
              Haptics.select();
              widget.onPick(x.day);
            },
          );
        },
      ),
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    super.key,
    required this.info,
    required this.today,
    required this.on,
    required this.off,
    required this.promo,
    required this.onTap,
  });

  final DayInfo info;
  final bool today, on, off, promo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final rtl = context.isRtl;
    final ts = BK.dayNoon(info.day);
    final bg = on
        ? (off ? CustomColors.ink2 : CustomColors.ink)
        : (off ? CustomColors.paper2 : CustomColors.card);
    final week = today ? context.l10n.todayShort : fmt.weekdayTiny(ts);
    return PressScale(
      scale: 0.95,
      haptic: false,
      onTap: onTap,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: bg),
        duration: const Duration(milliseconds: 200),
        builder: (context, color, _) => CssBox(
          width: 58,
          height: 82,
          color: color,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on
              ? const [
                  CssShadow(
                    y: 10,
                    blur: 22,
                    spread: -12,
                    color: Color(0xCC17120E),
                  ),
                ]
              : off
              ? const []
              : const [CssShadow.line(CustomColors.line2)],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                rtl ? week : type.upper(week),
                maxLines: 1,
                style: type.bodyFont(
                  size: rtl ? 11 : 11.5,
                  weight: 600,
                  em: rtl ? 0 : 0.04,
                  height: type.baseHeight,
                  color: on ? CustomColors.paper : CustomColors.ink3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                fmt.dayNum(ts),
                style: type.displayFont(
                  size: 23,
                  weight: 650,
                  em: -0.02,
                  height: 1.15,
                  color: on
                      ? CustomColors.paper
                      : off
                      ? CustomColors.ink4
                      : CustomColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 12,
                child: Center(
                  child: !info.any
                      ? Text(
                          // No team for these services, not booked up.
                          info.noTeam
                              ? context.l10n.bfNoTeamShort
                              : context.l10n.bfFull,
                          maxLines: 1,
                          style: type.bodyFont(
                            size: 10,
                            weight: 600,
                            height: type.baseHeight,
                            color: CustomColors.ink4,
                          ),
                        )
                      : promo && info.promo
                      ? const Sparkle(size: 9)
                      : Opacity(
                          opacity: on ? 1 : 0.7,
                          child: CssBox(
                            width: 4,
                            height: 4,
                            color: on ? CustomColors.gold : CustomColors.ok,
                            radius: const BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _winIcon = {
  'morning': AppIcon.sun,
  'afternoon': AppIcon.sunset,
  'evening': AppIcon.moon,
};

String _spanText(List<int>? span, String lang) {
  if (span == null) return '—';
  String hm(int m) => BK.fmtTime(
    '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}',
    lang,
    true,
  );
  return '${hm(span[0])}–${hm(span[1])}';
}

/// `WindowCards`: morning, afternoon, evening.
class WindowCards extends StatelessWidget {
  const WindowCards({
    super.key,
    required this.wins,
    required this.value,
    required this.onPick,
    this.promo = true,
    this.promoPct,
  });

  final List<WindowInfo> wins;
  final String? value;
  final ValueChanged<String> onPick;
  final bool promo;

  /// The quiet-morning discount (`discounts.morning.pct`); null: no badge.
  final int? promoPct;

  String _status(BuildContext context, WindowInfo w) {
    final l = context.l10n;
    return w.ok
        ? l.bfOpen
        : w.reason == 'closed'
        ? l.bfClosed
        : w.reason == 'past'
        ? l.bfSoon
        // Not enough people trained for these services work then, even
        // with no other visits (`no_team`): another time or company.
        : w.reason == 'no_team'
        ? l.bfNoTeam
        : l.bfFull;
  }

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < wins.length; i++) ...[
          if (i > 0) Gaps.x8,
          Expanded(child: _card(context, wins[i])),
        ],
      ],
    ),
  );

  Widget _card(BuildContext context, WindowInfo w) {
    final type = context.type;
    final lang = context.lang;
    final on = value == w.k;
    final off = !w.ok;
    final label = _status(context, w);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: PressScale(
        scale: 0.97,
        haptic: false,
        onTap: () {
          if (w.ok) {
            Haptics.select();
            onPick(w.k);
          } else {
            AppToast.show(label, icon: AppIcon.info);
          }
        },
        child: CssBox(
          color: on
              ? CustomColors.ink
              : off
              ? CustomColors.paper2
              : CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on
              ? const [
                  CssShadow(
                    y: 12,
                    blur: 24,
                    spread: -14,
                    color: Color(0xD917120E),
                  ),
                ]
              : off
              ? const []
              : const [CssShadow.line(CustomColors.line2)],
          padding: const EdgeInsets.fromLTRB(11, 12, 11, 11),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Ic(
                    _winIcon[w.k]!,
                    size: 21,
                    color: on
                        ? CustomColors.gold
                        : off
                        ? CustomColors.ink4
                        : CustomColors.goldInk,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    BK.L(BK.opt('window', w.k), lang),
                    style: type.bodyFont(
                      size: 14.5,
                      weight: 650,
                      height: 1.2,
                      color: on
                          ? CustomColors.paper
                          : off
                          ? CustomColors.ink4
                          : CustomColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _spanText(w.span, lang),
                    maxLines: 1,
                    softWrap: false,
                    style: mono(
                      type.bodyFont(
                        size: 11.5,
                        height: type.baseHeight,
                        color: on ? CustomColors.nightFg2 : CustomColors.ink3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: type.bodyFont(
                      size: 11.5,
                      weight: 650,
                      height: type.baseHeight,
                      color: off
                          ? CustomColors.ink4
                          : on
                          ? const Color(0xFF9FD6B6)
                          : CustomColors.ok,
                    ),
                  ),
                ],
              ),
              if (promo && w.ok && w.promo && promoPct != null)
                PositionedDirectional(
                  top: -3,
                  end: -2,
                  child: CssBox(
                    height: 20,
                    gradient: CustomColors.champBtn,
                    radius: const BorderRadius.all(Radius.circular(Radii.pill)),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    child: Text(
                      '−$promoPct%',
                      textDirection: TextDirection.ltr,
                      style: type.bodyFont(
                        size: 10.5,
                        weight: 700,
                        height: type.baseHeight,
                        color: const Color(0xFF2A1E12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [DayStrip] and [WindowCards] while the free times are on their way
/// (`availabilityPending`): the days and three times of day.
class ScheduleSkeleton extends StatelessWidget {
  const ScheduleSkeleton({super.key, this.windows = true});

  /// Also the times of day under the days.
  final bool windows;

  @override
  Widget build(BuildContext context) => SkeletonArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 94,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 8),
              itemCount: 7,
              separatorBuilder: (_, _) => Gaps.x8,
              itemBuilder: (_, _) =>
                  const Skeleton(width: 58, height: 82, radius: 18),
            ),
          ),
        ),
        if (windows) ...[
          Gaps.y12,
          const Row(
            children: [
              Expanded(child: Skeleton(height: 104, radius: 18)),
              Gaps.x8,
              Expanded(child: Skeleton(height: 104, radius: 18)),
              Gaps.x8,
              Expanded(child: Skeleton(height: 104, radius: 18)),
            ],
          ),
        ],
      ],
    ),
  );
}
