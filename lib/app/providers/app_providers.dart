import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/toast.dart';
import '../../core/cache/network_image_cache_manager.dart';
import '../../core/constants/app_config.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/interceptors/offline_interceptor.dart';
import '../../core/network/interceptors/app_headers_interceptor.dart';
import '../../core/network/interceptors/auth_interceptor.dart';
import '../../core/network/interceptors/logging_interceptor.dart';
import '../../core/network/interceptors/server_notice_interceptor.dart';
import '../../core/services/location_permission_service.dart';
import '../../core/services/push_notification_service.dart';
import '../../core/services/screen_loader_service.dart';
import '../../core/services/analytics_service.dart';
import '../../core/services/toast_service.dart';
import '../../core/services/error_reporter.dart';
import '../../core/storage/hive_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/storage/storage_manager.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/connectivity_service.dart';
import 'auth_session_provider.dart';
import 'locale_provider.dart';
import 'server_notice_provider.dart';

/// Dependency graph for the app's infrastructure:
///
/// ```
/// DioClient
///   ↑ depends on
/// AuthInterceptor → StorageManager → HiveService / SecureStorageService
/// ```
///
/// `appConfigProvider` and `hiveServiceProvider` are placeholders
/// overridden in `bootstrap.dart` once the env file is loaded and Hive is
/// initialized — both are async setup steps that must finish before
/// `runApp`, so there's nothing to `watch` asynchronously here.

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError(
    'appConfigProvider must be overridden in bootstrap.dart',
  ),
);

final hiveServiceProvider = Provider<HiveService>(
  (ref) => throw UnimplementedError(
    'hiveServiceProvider must be overridden in bootstrap.dart',
  ),
);

final appLoggerProvider = Provider<AppLogger>((ref) => AppLogger());

final errorReporterProvider = Provider<ErrorReporter>(
  (ref) => LoggerErrorReporter(ref.watch(appLoggerProvider)),
);

final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

/// Both `BuildContext`-free (a global key internally, see
/// `CustomToastMessage`/`ScreenLoaderService`) and DI'd, so they're
/// callable from a ViewModel (`AsyncActionMixin`) and mockable in tests
/// the same way `AppLogger`/`SecureStorageService` are.
final toastServiceProvider = Provider<ToastService>((ref) => ToastService());

/// Firebase Analytics (a no-op until Firebase is initialized — tests, web).
final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => createAnalyticsService(),
);

final screenLoaderServiceProvider = Provider<ScreenLoaderService>(
  (ref) => ScreenLoaderService(),
);

/// Created once and kept alive for the app's lifetime — `initialize()` is
/// called from `bootstrap.dart` (after `Firebase.initializeApp()`), which
/// also wires `onForegroundMessage`/`onNotificationTap` to a toast and to
/// navigation respectively.
final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => PushNotificationService(logger: ref.watch(appLoggerProvider)),
);

final locationPermissionServiceProvider = Provider<LocationPermissionService>(
  (ref) => LocationPermissionService(logger: ref.watch(appLoggerProvider)),
);

final storageManagerProvider = Provider<StorageManager>(
  (ref) => StorageManager(
    hiveService: ref.watch(hiveServiceProvider),
    secureStorageService: ref.watch(secureStorageServiceProvider),
  ),
);

/// Used by `AppImage` for network images (cached on disk) — see
/// `core/cache/network_image_cache_manager.dart`.
final networkImageCacheManagerProvider = Provider<NetworkImageCacheManager>(
  (ref) => NetworkImageCacheManager(),
);

final dioClientProvider = Provider<DioClient>((ref) {
  final client = DioClient(
    config: ref.watch(appConfigProvider),
    interceptors: const [],
  );

  // Every failed write shows a toast (owner, 17 Nov): the server's message,
  // or "No internet connection"; a screen's own toast takes its place.
  client.onWriteError = AppToast.failedUnlessShown;

  client.dio.interceptors.addAll([
    // No network: "no internet" at once, not after the timeouts (QA A2).
    OfflineInterceptor(
      () => ref.read(connectivityServiceProvider).hasConnection(),
    ),
    AppHeadersInterceptor(
      hiveService: ref.watch(hiveServiceProvider),
      // Read per request (not watched) so a language switch applies to the
      // very next call without rebuilding the client. `null` = follow the
      // device language.
      languageCode: () =>
          ref.read(localeProvider)?.languageCode ??
          PlatformDispatcher.instance.locale.languageCode,
    ),
    AuthInterceptor(
      dio: client.dio,
      secureStorageService: ref.watch(secureStorageServiceProvider),
      storageManager: ref.watch(storageManagerProvider),
      onSessionExpired: () =>
          ref.read(authSessionProvider.notifier).handleSessionExpired(),
    ),
    // MAINTENANCE / APP_UPDATE_REQUIRED on any call: the shell shows them.
    ServerNoticeInterceptor(
      (code, message, details) => ref
          .read(serverNoticeProvider.notifier)
          .report(code, message, details),
    ),
    // Last, so it logs the request exactly as sent (Authorization
    // included) — see AppLoggingInterceptor.
    // Full API log (headers and bodies, secrets masked) in debug runs, and
    // in a profile/release run started with --dart-define=API_LOGS=true.
    // Never on in store builds: the flag isn't passed to `flutter build`.
    _apiLogs
        ? AppLoggingInterceptor(AppLogger.always(), verbose: true)
        : AppLoggingInterceptor(ref.watch(appLoggerProvider)),
  ]);

  return client;
});

/// `flutter run --profile --dart-define=API_LOGS=true`: every API call in
/// full, outside debug builds too.
const _apiLogs = bool.fromEnvironment('API_LOGS');
