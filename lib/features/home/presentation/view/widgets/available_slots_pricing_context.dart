/// Pricing for the currently filtered service + whether the picked calendar day is today.
class AvailableSlotsPricingContext {
  const AvailableSlotsPricingContext({
    required this.isAppointmentOnToday,
    this.price,
    this.priceToday,
    this.serviceName,
  });

  final bool isAppointmentOnToday;
  final String? price;
  final String? priceToday;
  final String? serviceName;
}
