import 'package:Cleany/helper/locale_helper.dart';

/// Response from `POST .../checkout` after choosing a payment method.
class CheckoutPaymentResult {
  const CheckoutPaymentResult({
    required this.success,
    this.paymentUrl,
    this.message,
    this.messageAr,
  });

  final bool success;
  /// When set, open in a WebView (card / some wallet flows).
  final String? paymentUrl;
  final String? message;
  final String? messageAr;

  bool get hasPaymentUrl =>
      paymentUrl != null && paymentUrl!.trim().isNotEmpty;

  /// Parses API envelope `{ success, message?, data?: { url?, payment_url?, ... } }`.
  factory CheckoutPaymentResult.fromApiResponse(Map<String, dynamic> res) {
    final success = res['success'] == true;
    final data = res['data'];
    String? url;
    if (data is Map) {
      final m = Map<String, dynamic>.from(data);
      url = _firstNonEmptyString([
        m['url'],
        m['payment_url'],
        m['link'],
        m['checkout_url'],
        m['redirect_url'],
      ]);
    }
    url ??= _firstNonEmptyString([res['url'], res['payment_url']]);

    String? message = res['message']?.toString();
    String? messageAr = res['message_ar']?.toString();
    if (message == null || message.trim().isEmpty) {
      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        message = m['message']?.toString();
      }
    }
    if (messageAr == null || messageAr.trim().isEmpty) {
      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        messageAr = m['message_ar']?.toString();
      }
    }

    return CheckoutPaymentResult(
      success: success,
      paymentUrl: url,
      message: message,
      messageAr: messageAr,
    );
  }

  String get localizedMessage {
    if (LocaleHelper.isArabic()) {
      return messageAr ?? message ?? '';
    }
    return message ?? messageAr ?? '';
  }

  static String? _firstNonEmptyString(List<dynamic> candidates) {
    for (final c in candidates) {
      if (c == null) continue;
      final s = c.toString().trim();
      if (s.isNotEmpty) return s;
    }
    return null;
  }
}
