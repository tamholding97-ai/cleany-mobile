import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/schedule_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import '../widgets/bookings_skeletons.dart';

/// A new date and time of day. The company confirms the arrival time again;
/// the price stays the same.
class ReschedulePage extends ConsumerStatefulWidget {
  const ReschedulePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ReschedulePage> createState() => _ReschedulePageState();
}

class _ReschedulePageState extends ConsumerState<ReschedulePage> {
  String? _day;
  var _dayChosen = false;
  String? _win;
  var _busy = false;
  String? _err;

  Future<void> _save(BookingData data) async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await data.repo.rescheduleWindow(
      widget.id,
      date: _day!,
      window: _win!,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        AppToast.show(l.bfReschedToast);
        context.back();
      },
      error: (e) => setState(
        () =>
            _err = e.errorCode == 'slot_taken' || e.errorCode == 'window_closed'
            ? l.coErrSlotTaken
            : e.errorCode == 'cancel_pending'
            ? l.errCancelPending
            : l.errGeneric,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(bookingDataProvider);
    final b = data?.repo.get(widget.id);
    final l = context.l10n;
    if (data == null || (b == null && data.repo.reading(widget.id))) {
      return BookingDetailSkeleton(title: l.rescheduleT);
    }
    if (b == null) {
      return Screen(
        children: [
          const AppNavBar(),
          Empty(title: l.notFound),
        ],
      );
    }
    final lang = context.lang;
    final fmt = context.fmt;
    final type = context.type;
    final days = data.repo.bookingDays(b.id);
    if (!_dayChosen) {
      final when = b.when;
      _day = when != null && days.any((x) => x.day == when.date && x.any)
          ? when.date
          : days.where((x) => x.any).map((x) => x.day).firstOrNull;
    }
    final day = _day;
    final wins = day != null
        ? data.repo.bookingWindows(b.id, day)
        : const <WindowInfo>[];
    final pending = data.repo.bookingAvailabilityPending(b.id);
    final same =
        b.when != null &&
        b.when!.date == day &&
        b.when!.window == _win &&
        b.tentative;
    return Screen(
      children: [
        AppNavBar(title: l.rescheduleT, sub: b.ref, titleAlways: true),
        AppScroll(
          children: [
            Pad(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Note(
                      icon: AppIcon.calendar,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.bfReschedCurrent(whenFull(context, b))),
                          Gaps.y4,
                          Text(
                            visitName(context, data.catalog, b),
                            style: type.tiny.copyWith(color: CustomColors.ink2),
                          ),
                        ],
                      ),
                    ),
                    Gaps.y20,
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BkLabelRow(
                        left: Text(l.newDate),
                        right: day != null
                            ? fmt.monthYear(BK.dayNoon(day))
                            : null,
                      ),
                    ),
                    if (pending)
                      const ScheduleSkeleton()
                    else
                      DayStrip(
                        days: days,
                        value: day,
                        now: ref.read(bookingClockProvider)(),
                        promo: false,
                        onPick: (x) => setState(() {
                          _dayChosen = true;
                          _day = x;
                          _win = null;
                        }),
                      ),
                    if (day != null && !pending) ...[
                      Gaps.y20,
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BkLabelRow(
                          left: Text(l.bfNewWindow),
                          right: context.relDay(BK.dayNoon(day)),
                        ),
                      ),
                      if (BK.lateStart(day, lang) case final t?) ...[
                        Note(
                          icon: AppIcon.info,
                          text: context.l10n.dayStartsAt(t),
                        ),
                        Gaps.y8,
                      ],
                      if (wins.any((w) => w.ok))
                        WindowCards(
                          wins: wins,
                          value: _win,
                          promo: false,
                          onPick: (w) => setState(() => _win = w),
                        )
                      else
                        CssBox(
                          color: CustomColors.paper2,
                          radius: const BorderRadius.all(Radius.circular(18)),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Ic(
                                AppIcon.calX,
                                size: 26,
                                color: CustomColors.ink3,
                              ),
                              Gaps.x12,
                              Expanded(
                                child: Text(l.noTimesB, style: type.small),
                              ),
                            ],
                          ),
                        ),
                    ],
                    Gaps.y20,
                    Note(
                      icon: AppIcon.info,
                      text: l.bfReschedNote(
                        fmt.l(data.catalog.companyById(b.providerId).name),
                      ),
                    ),
                    if (_err != null) ...[Gaps.y20, FormError(message: _err)],
                  ],
                ),
              ),
            ),
            Gaps.y20,
          ],
        ),
        BottomBar(
          children: [
            BottomBarSummary(
              label: day != null ? fmt.date(BK.dayNoon(day)) : l.pickTime,
              child: Text(
                _win != null ? BK.windowText(day, _win, lang) : '—',
                style: type.displayFont(
                  size: 16,
                  weight: 700,
                  em: -0.02,
                  height: 1.15,
                  color: CustomColors.ink,
                ),
              ),
            ),
            AppButton(
              variant: ButtonVariant.ink,
              loading: _busy,
              label: l.confirmChange,
              onPressed: day == null || _win == null || same
                  ? null
                  : () => _save(data),
            ),
          ],
        ),
      ],
    );
  }
}
