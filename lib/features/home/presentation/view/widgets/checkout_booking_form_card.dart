import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:Cleany/helper/locale_helper.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/providers/saved_address_providers.dart';
import 'package:Cleany/features/home/presentation/view/create_address_screen.dart';
import 'package:Cleany/features/home/presentation/view/models/checkout_booking_draft.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_schedule_helpers.dart';
import 'package:Cleany/features/home/presentation/view/widgets/checkout_booking_form_summary_header.dart';
import 'package:Cleany/features/home/presentation/view/widgets/checkout_booking_outline_field.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Booking details card: schedule summary, saved addresses, notes.
class CheckoutBookingFormCard extends ConsumerStatefulWidget {
  const CheckoutBookingFormCard({
    super.key,
    required this.draft,
    required this.addressController,
    required this.notesController,
    this.addressFieldError,
    required this.onAddressChanged,
    this.onSelectedAddressIdChanged,
  });

  final CheckoutBookingDraft draft;
  final TextEditingController addressController;
  final TextEditingController notesController;
  final String? addressFieldError;
  final VoidCallback onAddressChanged;
  /// Fires when the user picks a saved address (id for API `adress`).
  final ValueChanged<int?>? onSelectedAddressIdChanged;

  @override
  ConsumerState<CheckoutBookingFormCard> createState() =>
      _CheckoutBookingFormCardState();

  static String? validateBookingHours({
    required CheckoutBookingDraft draft,
    required int hours,
    required int maxHours,
  }) {
    if (hours < 1) {
      return 'Enter at least 1 hour'.tr;
    }
    if (hours > maxHours ||
        !fitsWithinAvailabilityWindow(
          startTimeHour: draft.selection.startTimeHour,
          hours: hours,
          endTime: draft.selection.availability.endTime,
        )) {
      return 'Hours exceed available window for this slot'.tr;
    }
    return null;
  }
}

class _CheckoutBookingFormCardState
    extends ConsumerState<CheckoutBookingFormCard> {
  int? _selectedAddressId;

  void _applySelection(SavedAddressModel addr) {
    setState(() => _selectedAddressId = addr.id);
    widget.addressController.text = addr.bookingAddressLine;
    widget.onAddressChanged();
    widget.onSelectedAddressIdChanged?.call(addr.id);
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    final sel = widget.draft.selection;
    final addressesAsync = ref.watch(fetchSavedAddressesProvider);
    final textDir =
        LocaleHelper.isArabic() ? TextDirection.rtl : TextDirection.ltr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckoutBookingFormSummaryHeader(
            bookingDate: sel.bookingDate,
            slotLabel: sel.slotLabel,
          ),
          Gap(16.h),
          Directionality(
            textDirection: textDir,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'SAVED ADDRESSES'.tr,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: Color(0xFF111111),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  addressesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (e, _) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        e.toString(),
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    data: (list) {
                      if (list.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'checkout_no_saved_addresses'.tr,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 14,
                            ),
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: list
                            .map((addr) => _buildAddressListItem(addr, textDir))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreateAddressScreen(),
                        ),
                      );
                      if (context.mounted) {
                        ref.invalidate(fetchSavedAddressesProvider);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.backGroundColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColor.backGroundColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_location_alt_outlined,
                            color: AppColor.backGroundColor,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'checkout_add_new_address'.tr,
                            style: const TextStyle(
                              color: AppColor.backGroundColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gap(16.h),
          CheckoutBookingOutlineField(
            controller: widget.notesController,
            labelText: 'Notes (optional)'.tr,
            hintText: 'Add specific instructions or landmarks...'.tr,
            minLines: 3,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressListItem(SavedAddressModel addr, TextDirection textDir) {
    final isSelected = _selectedAddressId == addr.id;
    return GestureDetector(
      onTap: () => _applySelection(addr),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ?  AppColor.backGroundColor.withValues(alpha: 0.1)
              : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColor.backGroundColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Directionality(
          textDirection: textDir,
          child: Row(
            children: [
              Icon(
                Icons.location_on,
                color: isSelected
                    ? AppColor.backGroundColor
                    : const Color(0xFF666666),
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      () {
                        final n = localizedText(
                          addr.name,
                          addr.nameAr,
                          context,
                        ).trim();
                        return n.isNotEmpty
                            ? n
                            : 'checkout_address_label_default'.tr;
                      }(),
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColor.backGroundColor
                            : const Color(0xFF111111),
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      spacing: 16,
                      children: [
                  if (localizedText(
                      addr.address,
                      addr.addressAr,
                      context,
                    ).trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          localizedText(
                            addr.address,
                            addr.addressAr,
                            context,
                          ),
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (addr.localizedCity.isNotEmpty ||
                        addr.localizedCountry.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${addr.localizedCity}'
                          '${addr.localizedCity.isNotEmpty && addr.localizedCountry.isNotEmpty ? ', ' : ''}'
                          '${addr.localizedCountry}',
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF999999),
                          ),
                        ),
                      ),
                    ],)
                   
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
