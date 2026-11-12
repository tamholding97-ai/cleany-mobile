import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../utils/app_logger.dart';

/// Must be a top-level (or static) function — FCM runs it in a separate
/// background isolate with no access to the running app's state, so it
/// re-initializes Firebase itself. Registered via
/// `FirebaseMessaging.onBackgroundMessage` in [PushNotificationService.initialize].
///
/// FCM's own SDK already renders the notification banner for a message
/// that has a `notification` payload while the app is backgrounded or
/// terminated — this hook exists for data-only messages (e.g. updating a
/// local badge count), not for showing the banner itself.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Wraps Firebase Cloud Messaging for the whole app: token retrieval plus
/// every state a push notification can arrive in —
///
/// - [onForegroundMessage] — app open and in the foreground.
/// - [onNotificationTap] — user tapped a notification, whether that
///   brought the app back from the background or launched it fresh from
///   terminated (`getInitialMessage`).
/// - background/terminated with no tap: handled by the top-level
///   [firebaseMessagingBackgroundHandler] above.
///
/// Call [initialize] once, after `Firebase.initializeApp()`, during
/// startup (see `bootstrap.dart`).
class PushNotificationService {
  PushNotificationService({AppLogger? logger, FirebaseMessaging? messaging})
    : _logger = logger ?? AppLogger(),
      _injectedMessaging = messaging;

  final AppLogger _logger;
  final FirebaseMessaging? _injectedMessaging;

  /// Resolved on first use, so creating the service never touches Firebase
  /// (it isn't initialized on web or in tests).
  late final FirebaseMessaging _messaging =
      _injectedMessaging ?? FirebaseMessaging.instance;

  final _foregroundMessageController =
      StreamController<RemoteMessage>.broadcast();
  final _notificationTapController =
      StreamController<RemoteMessage>.broadcast();
  final _tokenController = StreamController<String>.broadcast();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  /// A message that arrived while the app was open and in the foreground.
  /// FCM does not display these on its own — the app decides whether/how
  /// to surface it (see the `onForegroundMessage` wiring in
  /// `bootstrap.dart`, which shows it via `ToastService`).
  Stream<RemoteMessage> get onForegroundMessage =>
      _foregroundMessageController.stream;

  /// The user tapped a notification — either bringing the app from the
  /// background to the foreground, or launching it from fully terminated.
  /// Use `message.data` to decide where to navigate.
  Stream<RemoteMessage> get onNotificationTap =>
      _notificationTapController.stream;

  /// Fires once at startup with the current token, then again whenever FCM
  /// rotates it — `device_registration.dart` sends it to
  /// `POST /devices/register`.
  Stream<String> get onTokenRefresh => _tokenController.stream;

  /// The current FCM registration token for this device/app install.
  Future<String?> getToken() => _messaging.getToken();

  /// Triggers the native OS permission prompt. Deliberately **not** called
  /// from [initialize] — this app shows a custom primer screen first
  /// (`features/onboarding/.../notification_permission_page.dart`) and
  /// only asks the OS for real once the user taps "Enable Notifications"
  /// there, rather than surprising a first-time user with a system dialog
  /// the instant the app boots.
  Future<void> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    _logger.info(
      'Push notification permission: ${settings.authorizationStatus}',
    );

    // Without this, iOS silently drops a notification-payload message
    // while the app is in the foreground instead of showing a banner.
    // Android shows it automatically via the default notification channel.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Wires up token/message handling. Safe to call unconditionally at
  /// startup — unlike [requestPermission], this never triggers an OS
  /// prompt on its own — and it **never throws**: push is a nice-to-have,
  /// so a device that can't reach FCM (no Google Play services, flaky
  /// network, ...) must not break the app. Listeners are attached first so
  /// incoming messages and taps work even if fetching the token fails.
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
      _logger.debug('Foreground push received: ${message.messageId}');
      _foregroundMessageController.add(message);
    });

    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) {
      _logger.debug('Push tapped (app resumed): ${message.messageId}');
      _notificationTapController.add(message);
    });

    // Fires later when FCM registration succeeds on its own retry — which
    // is how a token still arrives after a failed [_fetchToken].
    _onTokenRefreshSub = _messaging.onTokenRefresh.listen((token) {
      _logger.debug('FCM token refreshed: $token');
      _tokenController.add(token);
    });

    await _fetchToken();

    // The app was launched by tapping a notification while fully
    // terminated — `onMessageOpenedApp` never fires for this case.
    try {
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _logger.debug(
          'Push tapped (launched app from terminated): '
          '${initialMessage.messageId}',
        );
        _notificationTapController.add(initialMessage);
      }
    } catch (e) {
      _logger.warning('Could not read the launch notification: $e');
    }
  }

  Future<void> _fetchToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        _logger.debug('FCM token: $token');
        _tokenController.add(token);
      }
    } catch (e) {
      // E.g. "FCM Registration failed!" on devices without working Google
      // Play services. Not fatal — see [initialize].
      _logger.warning('FCM token unavailable for now: $e');
    }
  }

  /// On sign-out: invalidates this install's token so it stops receiving
  /// the previous member's notifications. A new token is issued (and sent
  /// to the backend) at the next sign-in. Never throws.
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
    } catch (e) {
      _logger.warning('Could not delete the FCM token: $e');
    }
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onMessageOpenedAppSub?.cancel();
    await _onTokenRefreshSub?.cancel();
    await _foregroundMessageController.close();
    await _notificationTapController.close();
    await _tokenController.close();
  }
}
