/// Response from `create-link-payment` (may be wrapped in `data`).
class PaymentSessionResult {
  const PaymentSessionResult({
    required this.paymentUrl,
    required this.transactionId,
  });

  final String paymentUrl;
  final String transactionId;

  factory PaymentSessionResult.fromApiResponse(Map<String, dynamic> raw) {
    final Map<String, dynamic> root = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;

    final nested = root['payment_url'];
    if (nested is Map) {
      final m = Map<String, dynamic>.from(nested);
      final url = m['payment_url']?.toString().trim() ?? '';
      final tid = m['transaction_id']?.toString().trim() ?? '';
      if (url.isNotEmpty) {
        return PaymentSessionResult(
          paymentUrl: url,
          transactionId: tid,
        );
      }
    }

    throw StateError(
      'Invalid payment link response. Keys: ${root.keys.toList()}',
    );
  }
}
