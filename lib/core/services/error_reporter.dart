import '../utils/app_logger.dart';

abstract interface class ErrorReporter {
  void report(Object error, StackTrace stackTrace, {String? context});
}

class LoggerErrorReporter implements ErrorReporter {
  LoggerErrorReporter([AppLogger? logger]) : _logger = logger ?? AppLogger();

  final AppLogger _logger;

  @override
  void report(Object error, StackTrace stackTrace, {String? context}) {
    _logger.error(context ?? 'Unhandled application error', error, stackTrace);
  }
}
