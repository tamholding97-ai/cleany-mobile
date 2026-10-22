/// Payment method for order confirm-payment API.
/// Values must match backend: CASH, CREDIT, PAYMENT_LINK.
enum PaymentMethod {
  cash('CASH'),
  credit('CREDIT'),
  paymentLink('PAYMENT_LINK');

  const PaymentMethod(this.value);
  final String value;

  static PaymentMethod? fromString(String? v) {
    if (v == null) return null;
    final upper = v.toUpperCase();
    for (final e in PaymentMethod.values) {
      if (e.value == upper) return e;
    }
    return null;
  }
}
