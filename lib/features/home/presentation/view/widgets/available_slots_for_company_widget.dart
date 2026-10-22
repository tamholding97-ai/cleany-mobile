import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/widgets/available_slots_pricing_context.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_calendar_slots_widget.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_schedule_helpers.dart';
import 'package:Cleany/features/home/presentation/view/models/service_booking_selection.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gap/gap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:Cleany/features/home/presentation/view/widgets/available_slots_pricing_context.dart';

class AvailableSlotsForCompanyWidget extends ConsumerStatefulWidget {
  const AvailableSlotsForCompanyWidget({
    super.key,
    required this.companyId,
    this.selectedServiceName,
    this.selectedServiceId,
    this.onPricingContextChanged,
    this.onBookingSelectionChanged,
    this.initialBookingSelection,
  });

  final int companyId;
  final String? selectedServiceName;
  final int? selectedServiceId;
  final ValueChanged<AvailableSlotsPricingContext>? onPricingContextChanged;
  final ValueChanged<ServiceBookingSelection?>? onBookingSelectionChanged;
  final ServiceBookingSelection? initialBookingSelection;

  @override
  ConsumerState<AvailableSlotsForCompanyWidget> createState() =>
      _AvailableSlotsForCompanyWidgetState();
}

class _AvailableSlotsForCompanyWidgetState
    extends ConsumerState<AvailableSlotsForCompanyWidget> {
  @override
  Widget build(BuildContext context) {
    final asyncSlots = ref.watch(fetchAvailableSlotsProvider(widget.companyId));
    return asyncSlots.customWhen(
      ref: ref,
      refreshable: fetchAvailableSlotsProvider(widget.companyId).future,
      loading: () => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerLoader(
              width: double.infinity,
              height: 40,
              borderRadius: 12,
            ),
            const Gap(12),
            const ShimmerLoader(width: 220, height: 14, borderRadius: 6),
            const Gap(8),
            const ShimmerLoader(width: 180, height: 14, borderRadius: 6),
          ],
        ),
      ),
      data: (slots) {
        final filteredBlocks = filterSlotsForSelection(
          slots,
          widget.selectedServiceName,
          widget.selectedServiceId,
        );
        final hasServiceFilter = (widget.selectedServiceName != null &&
                widget.selectedServiceName!.trim().isNotEmpty) ||
            widget.selectedServiceId != null;

        // Same row as pricing: that block’s `availabilities` are the windows for this service.
        // Flattening all filtered blocks mixes other services (wrong labels like 08–12).
        final priceBlock = pickPriceBlockForService(
          slots,
          widget.selectedServiceName,
          widget.selectedServiceId,
        );
        var availForCalendar = (priceBlock?.availabilities != null &&
                priceBlock!.availabilities!.isNotEmpty)
            ? List<Availability>.from(priceBlock.availabilities!)
            : flattenAvailabilities(filteredBlocks);
        if (widget.selectedServiceId != null) {
          availForCalendar = availForCalendar
              .where((a) => a.serviceId == widget.selectedServiceId)
              .toList();
        }

        if (availForCalendar.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              hasServiceFilter
                  ? 'No slots for this service.'.tr
                  : 'No appointment slots available yet.'.tr,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          );
        }

        final days = nextSevenCalendarDays();
        final anyDay = days.any(
          (d) => calendarDateHasAvailability(d, availForCalendar),
        );
        if (!anyDay) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'No days scheduled in availability.'.tr,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          );
        }
        return BookingCalendarSlotsWidget(
          key: ValueKey(
            '${widget.companyId}_${widget.selectedServiceName}_${widget.selectedServiceId}',
          ),
          availabilities: availForCalendar,
          priceBlock: priceBlock,
          hasServiceFilter: hasServiceFilter,
          onPricingContextChanged: widget.onPricingContextChanged,
          onBookingSelectionChanged: widget.onBookingSelectionChanged,
          initialSelection: widget.initialBookingSelection,
        );
      },
    );
  }
}
