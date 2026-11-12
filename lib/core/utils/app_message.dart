import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';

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
