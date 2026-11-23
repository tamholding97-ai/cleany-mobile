import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/offline_recovery.dart';
import 'app_error.dart';
import 'screen.dart';

/// Why a screen's data can't show: the error of the first of [values]
/// that failed with nothing loaded before; null while they load or once
/// they have. A screen shows its skeleton only while this is null (an
/// error also leaves `.value` null: the Search tab shimmered for ever
/// offline).
Object? failureOf(Iterable<AsyncValue<Object?>> values) {
  for (final v in values) {
    if (v.hasError && !v.isLoading && !v.hasValue) return v.error;
  }
  return null;
}

/// The shared error state ("No internet connection" offline) with Retry,
/// which loads again everything that failed ([retryFailed]).
class LoadFailed extends StatelessWidget {
  const LoadFailed({
    super.key,
    required this.error,
    this.padding = const EdgeInsets.only(top: 24),
  });

  final Object error;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: AppError(
      error: error,
      onRetry: () =>
          retryFailed(ProviderScope.containerOf(context, listen: false)),
    ),
  );
}

/// [loading] while [error] is null, else [LoadFailed]: the one switch every
/// skeleton goes through.
Widget loadingOr(
  Object? error,
  Widget loading, {
  EdgeInsetsGeometry? padding,
}) => error == null
    ? loading
    : LoadFailed(
        error: error,
        padding: padding ?? const EdgeInsets.only(top: 24),
      );

/// A whole page whose data failed: its nav bar and the shared error, pull
/// to refresh included.
class LoadFailedScreen extends StatelessWidget {
  const LoadFailedScreen({super.key, required this.error, this.title});

  final Object error;
  final String? title;

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      AppNavBar(title: title, titleAlways: title != null),
      AppScroll(
        onRefresh: () => pullOnline(context),
        children: [LoadFailed(error: error)],
      ),
    ],
  );
}
