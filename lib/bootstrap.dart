import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app/app.dart';
import 'app/providers/app_providers.dart';
import 'app/providers/loaded_providers.dart';
import 'app/providers/offline_recovery.dart';
import 'app/providers/push_tap_provider.dart';
import 'core/constants/app_config.dart';
import 'core/services/crashlytics_error_reporter.dart';
import 'core/services/error_reporter.dart';
import 'core/services/photo_picker_setup.dart';
import 'core/storage/hive_service.dart';
import 'core/storage/local_storage_keys.dart';
import 'core/widgets/toast.dart';
import 'features/auth/presentation/device_registration.dart';

/// Shared startup for every entrypoint (`main_dev.dart`,
/// `main_staging.dart`, `main_prod.dart`). Loads the environment file and
/// initializes Hive *before* `runApp` — both are async, so `AppConfig` and
/// `HiveService` are provided via overrides rather than `FutureProvider`s
/// the rest of the app would have to wait on.
Future<void> bootstrap(
  String envFile, {
  List<Override> overrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  ErrorReporter errorReporter = LoggerErrorReporter();
  FlutterError.onError = (details) {
    errorReporter.report(
      details.exception,
      details.stack ?? StackTrace.current,
      context: 'Unhandled Flutter error',
    );
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    errorReporter.report(error, stack, context: 'Unhandled platform error');
    return false;
  };

  await dotenv.load(fileName: envFile);
  usePhotoPickerOnAndroid();
  final config = AppConfig.fromDotEnv();

  final hiveService = HiveService();
  await hiveService.init();
  // A manually-created container (rather than `ProviderScope(overrides:)`)
  // so push notifications can be wired up before `runApp`.
  final container = ProviderContainer(
    // Failures show at once; the app retries (offline_recovery.dart).
    retry: noAutoRetry,
    // Knows what's loaded, so a session's end resets all of the member's
    // data (`session_reset_provider.dart`).
    observers: [LoadedProviders.instance],
    overrides: [
      appConfigProvider.overrideWithValue(config),
      hiveServiceProvider.overrideWithValue(hiveService),
      ...overrides,
    ],
  );

  await _forgetSessionOnFreshInstall(container, hiveService);

  // Android/iOS read google-services.json / GoogleService-Info.plist
  // natively. Web has no such file, so Firebase is skipped there.
  if (!kIsWeb) {
    await Firebase.initializeApp();

    // Crashes and unhandled errors to Crashlytics, from release builds
    // only. Its setup failing never stops the app from opening.
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
      if (!kDebugMode) {
        errorReporter = CrashlyticsErrorReporter(errorReporter, crashlytics);
      }
    } catch (error, stack) {
      errorReporter.report(error, stack, context: 'Crashlytics setup');
    }

    final pushNotificationService = container.read(
      pushNotificationServiceProvider,
    );
    pushNotificationService.onForegroundMessage.listen((message) {
      final title = message.notification?.title ?? '';
      final body = message.notification?.body ?? '';
      if (title.isNotEmpty || body.isNotEmpty) {
        // Tapped: the same page as tapping it in the tray.
        AppBanner.show(
          title: title,
          body: body,
          onTap: () => container.read(pushTapProvider).open(message.data),
        );
      }
    });
    // A tap from the tray, in the background or from a cold start
    // (`getInitialMessage`, sent by `initialize` below: listened to first
    // so it isn't missed): the notice's page, once the member is in.
    pushNotificationService.onNotificationTap.listen(
      (message) => container.read(pushTapProvider).open(message.data),
    );

    // Not awaited: startup never waits on FCM.
    unawaited(pushNotificationService.initialize());

    // Sends the push token to the backend after every sign-in (and when
    // Firebase rotates it).
    container.read(deviceRegistrationProvider);
  }

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}

/// iOS keeps the Keychain after an app is deleted, so a reinstall would
/// open signed in with the old token. Hive is wiped on uninstall: no
/// install marker and no device id = a fresh install, so any leftover
/// session is forgotten.
Future<void> _forgetSessionOnFreshInstall(
  ProviderContainer container,
  HiveService hive,
) async {
  const box = SettingsKeys.box;
  if (await hive.read<bool>(box, SettingsKeys.installMarker) == true) return;
  if (await hive.read<String>(box, SettingsKeys.deviceId) == null) {
    await container.read(storageManagerProvider).clearSession();
  }
  await hive.write(box, SettingsKeys.installMarker, true);
}
