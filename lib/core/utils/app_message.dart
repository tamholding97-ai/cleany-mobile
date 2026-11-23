import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../network/network_exception.dart';

/// The app's own fallback messages (no internet, a timeout, an unknown
/// error) in the member's language — they're written in English where the
/// error is made, with no context to translate them. Anything else (the
/// server's messages, already in the request's language) shows as it is.
String localizedAppMessage(BuildContext context, String message) {
  final l10n = context.l10n;
  // A sample repository's error: a string key to look up, with parameters
  // (`t:err_too_many?s=30`), as the prototype's `t('err_' + code)`.
  if (message.startsWith('t:')) {
    final uri = Uri.parse(message.substring(2));
    final text = context.t(uri.path, uri.queryParameters);
    return text == uri.path ? l10n.errGeneric : text;
  }
  return switch (message) {
    'No internet connection' => l10n.noInternet,
    'Request timed out' => l10n.requestTimedOut,
    'Something went wrong' ||
    'Cache error' ||
    'Request was cancelled' ||
    'Untrusted server certificate' => l10n.somethingWentWrong,
    'Unauthorized' => l10n.errorUnauthorized,
    'Forbidden' => l10n.errorForbidden,
    'Not found' => l10n.errorNotFound,
    'Too many requests' => l10n.errorTooManyRequests,
    'Server error' => l10n.errorServer,
    _ => message,
  };
}

/// A failed call in the words the screens use for it: offline and a
/// timeout in the app's words, the API's known error codes (raw, or as the
/// repositories recode them) in the same text the screen shows, so a
/// failed write's toast and the screen say the same thing (and the toast
/// gives way to the screen's own). Anything else: the server's message.
String apiErrorText(BuildContext context, AppException e) {
  final l = context.l10n;
  if (e is NoInternetException) return l.noInternet;
  if (e is NetworkTimeoutException) return l.requestTimedOut;
  return switch (e.errorCode) {
    'INVALID_CREDENTIALS' || 'bad_credentials' => l.errBadCredentials,
    'CURRENT_PASSWORD_INCORRECT' || 'bad_password' => l.errBadPassword,
    'OTP_INVALID' || 'bad_code' => l.errBadCode,
    'OTP_EXPIRED' || 'code_expired' => l.errCodeExpired,
    'SLOT_TAKEN' || 'slot_taken' => l.bfESlotTaken,
    'OUT_OF_STOCK' => l.spEOut,
    'PRICE_CHANGED' || 'price_changed' => l.spEPriceChanged,
    'WINDOW_CLOSED' ||
    'NO_DELIVERY_TIME' ||
    'window_closed' => l.spEWindowClosed,
    'SHOP_CLOSED' || 'shop_closed' => l.spEShopClosed,
    _ => localizedAppMessage(context, e.message),
  };
}
