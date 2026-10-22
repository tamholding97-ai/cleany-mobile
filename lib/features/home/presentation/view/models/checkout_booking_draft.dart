import 'package:Cleany/features/home/presentation/view/models/service_booking_selection.dart';

/// Data passed from service selection into checkout / payment.
class CheckoutBookingDraft {
  const CheckoutBookingDraft({
    required this.companyId,
    required this.serviceId,
    required this.serviceName,
    this.serviceNameAr,
    required this.bagQuantity,
    required this.estimatedTotal,
    required this.appointmentIsToday,
    required this.selection,
  });

  final int companyId;
  final int serviceId;
  final String? serviceName;
  final String? serviceNameAr;
  final int bagQuantity;
  final double estimatedTotal;
  final bool appointmentIsToday;
  final ServiceBookingSelection selection;
}
