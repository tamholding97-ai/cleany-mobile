import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/boot_provider.dart';
import '../storage/hive_service.dart';
import '../storage/local_storage_keys.dart';

/// Asks for notification permission **once per install**: on the first
/// Welcome screen, or the first sign-in / sign-up screen when the customer
/// skips Welcome. Denied stays denied: it's never asked again (the phone's
/// settings can turn it on). Remembered before the system dialog shows, so
/// closing the app mid-dialog doesn't make it ask twice.
class NotificationPrompt {
  NotificationPrompt({required this._hive, required this.ask});

  /// Read when asking (not when built): no storage, no question.
  final HiveService Function() _hive;

  /// The system dialog (Android 13+ `POST_NOTIFICATIONS`; iOS alert, badge
  /// and sound).
  final Future<void> Function() ask;

  static const key = 'notifications_asked';

  bool _askedThisRun = false;

  /// True when it asked now; false when it had asked before. Never throws.
  Future<bool> maybeAsk() async {
    if (_askedThisRun) return false;
    _askedThisRun = true;
    try {
      final hive = _hive();
      if (await hive.read<bool>(SettingsKeys.box, key) == true) return false;
      await hive.write(SettingsKeys.box, key, true);
    } catch (_) {
      return false;
    }
    try {
      await ask();
    } catch (_) {
      // No dialog on this device (no Firebase, no plugin): nothing to do.
    }
    return true;
  }
}

final notificationPromptProvider = Provider<NotificationPrompt>(
  (ref) => NotificationPrompt(
    hive: () => ref.read(hiveServiceProvider),
    ask: () async {
      if (kIsWeb) return;
      try {
        // Firebase Messaging's request (iOS alert/badge/sound, Android 13+).
        await ref.read(pushNotificationServiceProvider).requestPermission();
      } catch (_) {
        // Firebase not set up for this build: Android's own request.
        if (defaultTargetPlatform == TargetPlatform.android) {
          await Permission.notification.request();
        }
      }
    },
  ),
);

/// Asks [notificationPromptProvider] once the screen is really visible:
/// after the splash has revealed the app, and a moment later, never over
/// a screen that hasn't drawn yet (QA r3). Call from `initState`.
void askNotificationsWhenVisible(WidgetRef ref, bool Function() mounted) {
  var done = false;
  late final ProviderSubscription<BootPhase> sub;
  sub = ref.listenManual<BootPhase>(bootProvider, (_, phase) {
    if (done || phase != BootPhase.done) return;
    done = true;
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      sub.close();
      if (mounted()) ref.read(notificationPromptProvider).maybeAsk();
    });
  }, fireImmediately: true);
}
