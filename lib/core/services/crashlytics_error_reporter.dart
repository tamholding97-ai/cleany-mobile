import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'error_reporter.dart';

/// Reports an error to [the one it wraps](_inner) (the log and the API's
/// error log) and to Firebase Crashlytics — where crashes on the phones,
/// native ones included, are collected with their stack. An error caught
/// by the platform (nothing else handled it) is a crash; one in a widget
/// (a layout or build error) is recorded as non-fatal.
class CrashlyticsErrorReporter implements ErrorReporter {
  CrashlyticsErrorReporter(this._inner, [FirebaseCrashlytics? crashlytics])
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final ErrorReporter _inner;
  final FirebaseCrashlytics _crashlytics;

  @override
  void report(Object error, StackTrace stackTrace, {String? context}) {
    _inner.report(error, stackTrace, context: context);
    _crashlytics
        .recordError(
          error,
          stackTrace,
          reason: context,
          fatal: context?.contains('platform') ?? false,
        )
        // Reporting never becomes another error to report.
        .catchError((Object _) {});
  }
}
