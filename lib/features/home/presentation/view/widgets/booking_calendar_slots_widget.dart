import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/presentation/view/models/service_booking_selection.dart';
import 'package:Cleany/features/home/presentation/view/widgets/available_slots_pricing_context.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_schedule_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Next 7 days + one chip per API availability window + pricing banner.
class BookingCalendarSlotsWidget extends StatefulWidget {
  const BookingCalendarSlotsWidget({
    super.key,
    required this.availabilities,
    this.priceBlock,
    required this.hasServiceFilter,
    this.onPricingContextChanged,
    this.onBookingSelectionChanged,
    this.initialSelection,
  });

  final List<Availability> availabilities;
  final GetAvailableSlotsByComapny? priceBlock;
  final bool hasServiceFilter;
  final ValueChanged<AvailableSlotsPricingContext>? onPricingContextChanged;
  final ValueChanged<ServiceBookingSelection?>? onBookingSelectionChanged;
  /// When switching back to a service, restore date/slot from a saved draft.
  final ServiceBookingSelection? initialSelection;

  static const double _dateCardWidth = 64;
  static const double _dateCardHeight = 80;
  static const double _dateCardSpacing = 8;

  @override
  State<BookingCalendarSlotsWidget> createState() =>
      _BookingCalendarSlotsWidgetState();
}

class _BookingCalendarSlotsWidgetState extends State<BookingCalendarSlotsWidget> {
  static const _weekdayFmt = 'EEE';

  int _selectedDateIndex = 0;
  int _selectedSlotIndex = 0;
  AvailableSlotsPricingContext? _lastPricingEmit;
  ServiceBookingSelection? _lastSelectionEmit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSelectionAndPublish());
  }

  (int, int)? _tryResolveInitial(ServiceBookingSelection init) {
    final days = nextSevenCalendarDays();
    final enabled =
        days.map((d) => calendarDateHasAvailability(d, widget.availabilities)).toList();
    for (var di = 0; di < 7; di++) {
      if (di >= enabled.length || !enabled[di]) continue;
      final day = days[di];
      if (!_isSameCalendarDay(day, init.bookingDate)) continue;
      final slots = windowSlotsForCalendarDate(day, widget.availabilities);
      for (var si = 0; si < slots.length; si++) {
        if (availabilityWindowEndedOnDay(day, slots[si].availability)) {
          continue;
        }
        final s = slots[si];
        if (s.startHour != init.startTimeHour) continue;
        final aid = s.availability.id;
        final bid = init.availability.id;
        if (aid != null && bid != null && aid != bid) continue;
        return (di, si);
      }
    }
    return null;
  }

  void _initSelectionAndPublish() {
    if (!mounted) return;
    final days = nextSevenCalendarDays();
    final enabled =
        days.map((d) => calendarDateHasAvailability(d, widget.availabilities)).toList();
    final init = widget.initialSelection;
    if (init != null) {
      final resolved = _tryResolveInitial(init);
      if (resolved != null) {
        setState(() {
          _selectedDateIndex = resolved.$1;
          _selectedSlotIndex = resolved.$2;
        });
        _publishCallbacks();
        return;
      }
    }
    final di = firstSelectableDateIndex(enabled).clamp(0, 6);
    final day = days[di];
    final slots = windowSlotsForCalendarDate(day, widget.availabilities);
    final si = _firstSelectableSlotIndex(slots, day);
    setState(() {
      _selectedDateIndex = di;
      _selectedSlotIndex = si ?? 0;
    });
    _publishCallbacks();
  }

  int? _firstSelectableSlotIndex(List<BookingHourSlot> slots, DateTime day) {
    for (var i = 0; i < slots.length; i++) {
      if (!availabilityWindowEndedOnDay(day, slots[i].availability)) return i;
    }
    return null;
  }

  void _schedulePublish() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _publishCallbacks());
  }

  void _emitPricingIfChanged(AvailableSlotsPricingContext ctx) {
    final p = _lastPricingEmit;
    if (p != null &&
        p.isAppointmentOnToday == ctx.isAppointmentOnToday &&
        p.price == ctx.price &&
        p.priceToday == ctx.priceToday &&
        p.serviceName == ctx.serviceName) {
      return;
    }
    _lastPricingEmit = ctx;
    widget.onPricingContextChanged?.call(ctx);
  }

  void _emitSelectionIfChanged(ServiceBookingSelection? sel) {
    final a = _lastSelectionEmit;
    if (a == null && sel == null) return;
    if (a != null &&
        sel != null &&
        a.bookingDate == sel.bookingDate &&
        a.startTimeHour == sel.startTimeHour &&
        a.slotLabel == sel.slotLabel &&
        a.availability.id == sel.availability.id) {
      return;
    }
    _lastSelectionEmit = sel;
    widget.onBookingSelectionChanged?.call(sel);
  }

  void _publishCallbacks() {
    if (!mounted) return;
    final days = nextSevenCalendarDays();
    final enabled =
        days.map((d) => calendarDateHasAvailability(d, widget.availabilities)).toList();
    final dateIdx = _selectedDateIndex.clamp(0, 6);
    final day = days[dateIdx];
    final dayEnabled = dateIdx < enabled.length && enabled[dateIdx];
    final pb = widget.priceBlock;

    final isToday = _isSameCalendarDay(day, DateTime.now());
    _emitPricingIfChanged(
      AvailableSlotsPricingContext(
        isAppointmentOnToday: isToday,
        price: pb?.price,
        priceToday: pb?.priceToday,
        serviceName: pb?.serviceName,
      ),
    );

    if (!dayEnabled) {
      _emitSelectionIfChanged(null);
      return;
    }

    final slots = windowSlotsForCalendarDate(day, widget.availabilities);
    if (slots.isEmpty) {
      _emitSelectionIfChanged(null);
      return;
    }

    final selIdx = _selectedSlotIndex.clamp(0, slots.length - 1);
    final slot = slots[selIdx];
    if (availabilityWindowEndedOnDay(day, slot.availability)) {
      _emitSelectionIfChanged(null);
      return;
    }

    _emitSelectionIfChanged(
      ServiceBookingSelection(
        bookingDate: day,
        startTimeHour: slot.startHour,
        slotLabel: slot.label,
        availability: slot.availability,
      ),
    );
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final days = nextSevenCalendarDays();
    final enabled =
        days.map((d) => calendarDateHasAvailability(d, widget.availabilities)).toList();
    final dateIdx = _selectedDateIndex.clamp(0, 6);
    final day = days[dateIdx];
    final dayEnabled = dateIdx < enabled.length && enabled[dateIdx];
    final slots = dayEnabled
        ? windowSlotsForCalendarDate(day, widget.availabilities)
        : <BookingHourSlot>[];
    final pb = widget.priceBlock;
    final isAppointmentToday = _isSameCalendarDay(day, DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SCHEDULE APPOINTMENT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
            letterSpacing: 0.5,
          ),
        ),
        if (pb != null &&
            ((pb.price ?? '').trim().isNotEmpty ||
                (pb.priceToday ?? '').trim().isNotEmpty)) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if ((pb.price ?? '').trim().isNotEmpty)
                Text(
                  'Price: \$${pb.price!.trim()}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              if ((pb.priceToday ?? '').trim().isNotEmpty)
                Text(
                  "Today's rate: \$${pb.priceToday!.trim()}",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isAppointmentToday
                        ? AppColor.backGroundColor
                        : Colors.grey.shade600,
                  ),
                ),
            ],
          ),
          if (isAppointmentToday && (pb.priceToday ?? '').trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Selected day is today — today’s rate applies.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColor.backGroundColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(7, (index) {
              final d = days[index];
              final isEnabled = index < enabled.length && enabled[index];
              final isSelected = dateIdx == index;
              final isToday = _isSameCalendarDay(d, DateTime.now());
              final l1 = isToday
                  ? 'TODAY'
                  : DateFormat(_weekdayFmt).format(d).toUpperCase();
              final l2 = DateFormat('d').format(d);
              final l3 = DateFormat('MMM').format(d).toUpperCase();
              return Padding(
                padding: EdgeInsets.only(
                  right: index < 6 ? BookingCalendarSlotsWidget._dateCardSpacing : 0,
                ),
                child: Opacity(
                  opacity: isEnabled ? 1 : 0.45,
                  child: Material(
                    color: isSelected && isEnabled
                        ? AppColor.backGroundColor
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: isEnabled
                          ? () {
                              final newSlots =
                                  windowSlotsForCalendarDate(d, widget.availabilities);
                              final si = _firstSelectableSlotIndex(newSlots, d);
                              setState(() {
                                _selectedDateIndex = index;
                                _selectedSlotIndex = si ?? 0;
                              });
                              _schedulePublish();
                            }
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: BookingCalendarSlotsWidget._dateCardWidth,
                        height: BookingCalendarSlotsWidget._dateCardHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected && isEnabled
                                ? AppColor.backGroundColor
                                : Colors.grey.shade300,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l1,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isSelected && isEnabled
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              l2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSelected && isEnabled
                                    ? Colors.white
                                    : const Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              l3,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isSelected && isEnabled
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        if (!dayEnabled)
          Text(
            'No availability on this day.'.tr,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          )
        else if (slots.isEmpty)
          Text(
            'No time slots for this day.'.tr,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          )
        else
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.8,
            children: List.generate(slots.length, (index) {
              final s = slots[index];
              final past = availabilityWindowEndedOnDay(day, s.availability);
              final isSelected = _selectedSlotIndex == index && !past;
              return Opacity(
                opacity: past ? 0.45 : 1,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: past
                        ? null
                        : () {
                            setState(() => _selectedSlotIndex = index);
                            _schedulePublish();
                          },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColor.backGroundColor
                              : Colors.grey.shade300,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          if (isSelected)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.check_circle,
                                size: 18,
                                color: AppColor.backGroundColor,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              s.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: past
                                    ? Colors.grey.shade500
                                    : isSelected
                                        ? const Color(0xFF1F2937)
                                        : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}
