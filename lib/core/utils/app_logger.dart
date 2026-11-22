import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized logging abstraction — feature code must not call `print`
/// directly. Debug/info logs are dropped in release builds; warnings and
/// errors are always kept.
///
/// Never pass access/refresh tokens, passwords, or other sensitive personal
/// data to these methods, even at debug level.
class AppLogger {
  AppLogger({Logger? logger})
    : _logger =
          logger ??
          Logger(
            printer: PrettyPrinter(
              methodCount: 0,
              colors: false,
              printEmojis: false,
            ),
            level: kReleaseMode ? Level.warning : Level.debug,
          );

  /// Prints everything (debug level) in any build mode: the API log of a
  /// profile or release run started with `--dart-define=API_LOGS=true`.
  AppLogger.always()
    : _logger = Logger(
        filter: ProductionFilter(),
        printer: PrettyPrinter(
          methodCount: 0,
          colors: false,
          printEmojis: false,
        ),
        level: Level.debug,
      );

  final Logger _logger;

  void debug(String message) => _logger.d(message);
  void info(String message) => _logger.i(message);
  void warning(String message) => _logger.w(message);
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
