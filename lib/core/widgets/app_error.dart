import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../network/network_exception.dart';
import '../utils/app_message.dart';
import 'buttons.dart';
import 'icons.dart';
import 'media.dart';

/// Standard error state for a screen/section, in the design's `Empty`
/// form. Give it the [error] (it words it: no internet → "No internet
/// connection"; a server error → its message) or a [message] of your own
/// — never a raw `toString()`.
class AppError extends StatelessWidget {
  const AppError({super.key, this.message, this.error, this.onRetry});

  final String? message;
  final Object? error;
  final VoidCallback? onRetry;

  /// What to tell the member about [error].
  static String describe(BuildContext context, Object? error) =>
      switch (error) {
        NoInternetException() => context.l10n.noInternet,
        AppException(:final message) when message.trim().isNotEmpty =>
          localizedAppMessage(context, message),
        _ => context.l10n.somethingWentWrong,
      };

  /// No connection — also when the request timed out, or the error
  /// arrives already worded as "no internet".
  static bool _offline(BuildContext context, Object? error) =>
      error is NoInternetException ||
      error is NetworkTimeoutException ||
      describe(context, error) == context.l10n.noInternet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = _offline(context, error);
    return FadeUp(
      child: Center(
        child: Empty(
          icon: offline ? AppIcon.alert : AppIcon.warning,
          title: message ?? describe(context, error),
          body: offline
              ? l10n.noInternetHint
              : (onRetry != null ? l10n.errorHint : null),
          action: onRetry == null
              ? null
              : AppButton(
                  variant: ButtonVariant.soft,
                  size: ButtonSize.md,
                  icon: AppIcon.refresh,
                  label: l10n.retry,
                  onPressed: onRetry,
                ),
        ),
      ),
    );
  }
}
