import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/home/presentation/view/checkout_screen.dart';
import 'package:Cleany/features/home/presentation/view/models/checkout_booking_draft.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:Cleany/features/order/domain/use_case/create_booking_use_case.dart';
import 'package:Cleany/features/order/presentation/manager/fetch_order_provider.dart';
import 'package:Cleany/features/order/presentation/utils/extension_booking_helpers.dart';
import 'package:Cleany/features/order/presentation/view/track_order_screen.dart';
import 'package:Cleany/features/order/presentation/view/widget/order_empty_placeholder.dart';
import 'package:Cleany/features/order/presentation/view/widget/featured_extend_duration_widget.dart';
import 'package:Cleany/features/order/presentation/view/widgets/active_order_eta_panel.dart';
import 'package:Cleany/features/order/presentation/view/widgets/active_order_two_step_progress.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FeaturedActiveOrdersWidget extends ConsumerStatefulWidget {
  const FeaturedActiveOrdersWidget({super.key});

  @override
  ConsumerState<FeaturedActiveOrdersWidget> createState() =>
      _FeaturedActiveOrdersWidgetState();
}

class _FeaturedActiveOrdersWidgetState
    extends ConsumerState<FeaturedActiveOrdersWidget> {
  bool _isExtendExpanded = false;
  bool _extendSubmitting = false;

  static double _parseMoney(String? s) {
    if (s == null) return 0;
    final t = s.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(t) ?? 0;
  }

  static bool _sameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _submitExtensionBooking(Order o, int optionIndex) async {
    final sid = o.serviceId;
    final bd = o.bookingDate;
    final endClock = o.endTime;
    if (sid == null || bd == null || endClock == null) {
      Get.snackbar(
        'Extend',
        'Missing booking time data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final startHour = parseHourFromClock(endClock);
    if (startHour == null) {
      Get.snackbar(
        'Extend',
        'Invalid end time on this order.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final hours = billableHoursForExtendOptionIndex(optionIndex);
    final notePrefix = extensionNotesPrefix(optionIndex);
    final baseNotes = o.notes?.trim();
    final notes = [
      if (notePrefix.isNotEmpty) notePrefix,
      if (baseNotes != null && baseNotes.isNotEmpty) baseNotes,
    ].join(' ');

    final address = o.address?.trim() ?? '';
    if (address.isEmpty) {
      Get.snackbar(
        'Extend',
        'Address is missing for this order. Open order details or contact support.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColor.danger2,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _extendSubmitting = true);
    final res = await getIt<CreateBookingUseCase>().call(
      CreateBookingParams.legacy(
        serviceId: sid,
        bookingDate: DateFormat('yyyy-MM-dd').format(bd),
        startTime: startHour,
        hours: hours,
        address: address,
        notes: notes,
        staffId: o.staffId,
      ),
    );
    if (!mounted) return;
    setState(() => _extendSubmitting = false);

    res.fold(
      (f) {
        Get.snackbar(
          'Booking',
          f.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFB91C1C),
          colorText: Colors.white,
        );
      },
      (ok) {
        final selection = buildExtensionSelection(o, hours);
        double estimated = _parseMoney(ok.totalPrice);
        if (estimated <= 0) {
          estimated = _parseMoney(o.unitPrice) * hours;
        }
        final draft = CheckoutBookingDraft(
          companyId: o.companyId ?? 0,
          serviceId: sid,
          serviceName: o.serviceName,
          serviceNameAr: o.serviceNameAr,
          bagQuantity: 1,
          estimatedTotal: estimated,
          appointmentIsToday: _sameCalendarDay(bd, DateTime.now()),
          selection: selection,
        );
        setState(() {
          _isExtendExpanded = false;
        });
        ref.invalidate(fetchOrderProvider);
        Get.to(
          () => CheckoutScreen(
            bookingDraft: draft,
            confirmedBooking: ok,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final currentOrder = ref.watch(fetchOrderProvider);
    return currentOrder.customWhen(
        ref: ref,
        refreshable: fetchOrderProvider.future,
        loading: () => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerLoader(width: 160, height: 14, borderRadius: 6),
              const Gap(12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColor.shipmentTileColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const ShimmerListTile(lineCount: 3),
                    const Gap(12),
                    const ShimmerLoader(
                      width: double.infinity,
                      height: 44,
                      borderRadius: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        data: (ordersData) {
          final o = ordersData.currentOrder;
          if (o == null) {
            return OrderEmptyPlaceholder(
              message:
                  'You have no active order. When you book a service, your in-progress order will appear here.',
            );
          }
          return Column(
      children: [
        Row(
          spacing: 6,
          children: [
            Text(
              'ACTIVE PROCESSING'.tr,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                letterSpacing: 0.5,
              ),
            ),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF93C5FD),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        Gap(12),
        GestureDetector(
          onTap: () {
            if (GuestModeGuard.blockIfNeedsSignIn(
              context,
              message: 'Log in or register to track your order.'.tr,
            )) {
              return;
            }
            Get.to(() => TrackOrderScreen(order: o));
          },
          child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF4FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: AppColor.backGroundColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizedText(
                            o.serviceName,
                            o.serviceNameAr,
                            context,
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ORDER #${o.id}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF4FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      () {
                        final t = localizedText(
                          o.status,
                          o.statusAr,
                          context,
                        ).trim();
                        return t.isNotEmpty
                            ? t
                            : localizedOrderStatusLabel(o.status);
                      }(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.backGroundColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ActiveOrderTwoStepProgress(status: o.status),
              Gap(16),
              ActiveOrderEtaPanel(order: o),
              Gap(14),
              if (!_isExtendExpanded)
                SizedBox(
                  width: double.infinity,
                  child: Material(
                    color: AppColor.backGroundColor,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () {
                        setState(() => _isExtendExpanded = true);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          spacing: 8,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, size: 20, color: Colors.white),
                            Text(
                              'EXTEND DURATION'.tr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (_isExtendExpanded) ...[
                FeaturedExtendDurationWidget(
                  isSubmitting: _extendSubmitting,
                  onCancel: () {
                    if (_extendSubmitting) return;
                    setState(() => _isExtendExpanded = false);
                  },
                  onConfirm: (index) => _submitExtensionBooking(o, index),
                ),
              ],
            ],
          ),
        ),
        ),
        Gap(12),
        // GestureDetector(
        //   onTap: () {
        //     Get.to(() => PastOrderDetailsScreen(order: {'title': 'Weekly Refresh', 'dateCost': 'OCT 24 • \$32.00', 'icon': 'wash'}));
        //   },
        //   child: Container(
        //     width: double.infinity,
        //     padding: const EdgeInsets.all(16),
        //     decoration: BoxDecoration(
        //       color: Colors.white,
        //       borderRadius: BorderRadius.circular(16),
        //       boxShadow: [
        //         BoxShadow(
        //           color: Colors.black.withOpacity(0.06),
        //           blurRadius: 12,
        //           offset: const Offset(0, 3),
        //         ),
        //       ],
        //     ),
        //     child: Row(
        //       children: [
        //         Container(
        //           width: 44,
        //           height: 44,
        //           decoration: BoxDecoration(
        //             color: const Color(0xFFEEF4FF),
        //             borderRadius: BorderRadius.circular(10),
        //           ),
        //           child: const Icon(
        //             Icons.checkroom_outlined,
        //             color: AppColor.backGroundColor,
        //             size: 22,
        //           ),
        //         ),
        //         const SizedBox(width: 12),
        //         Expanded(
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               const Text(
        //                 'Wash & Fold',
        //                 style: TextStyle(
        //                   fontSize: 16,
        //                   fontWeight: FontWeight.bold,
        //                   color: Color(0xFF1F2937),
        //                 ),
        //               ),
        //               const SizedBox(height: 4),
        //               Text(
        //                 'SCHEDULED FOR TOMORROW',
        //                 style: TextStyle(
        //                   fontSize: 12,
        //                   color: Colors.grey.shade600,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //         Material(
        //           color: Colors.transparent,
        //           child: InkWell(
        //             onTap: () {},
        //             borderRadius: BorderRadius.circular(8),
        //             child: Container(
        //               padding:
        //                   const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        //               decoration: BoxDecoration(
        //                 border: Border.all(color: AppColor.backGroundColor),
        //                 borderRadius: BorderRadius.circular(8),
        //               ),
        //               child: const Text(
        //                 'DETAILS',
        //                 style: TextStyle(
        //                   fontSize: 12,
        //                   fontWeight: FontWeight.w600,
        //                   color: AppColor.backGroundColor,
        //                 ),
        //               ),
        //             ),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      
      
      ],
    );
  }); }
}
