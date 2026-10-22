import 'package:Cleany/features/auth/domain/use_cases/update_fcm_token_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'local_data_manager.dart';

/// Firebase Cloud Messaging: permissions, token, foreground snackbar, tap handling.
class NotificationService {
  NotificationService();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _cachedToken;

  /// Avoid duplicate [FirebaseMessaging.onMessage] / [onMessageOpenedApp] listeners.
  static bool _listenersAttached = false;

  static const Color _snackbarBackground = Colors.white;
  static const Color _snackbarForeground = Color(0xFF1F2937);

  /// Requests permission, fetches FCM token, attaches message listeners (once).
  Future<void> init() async {
    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    try {
      _cachedToken = await _messaging.getToken();
      debugPrint('FCM token: $_cachedToken');
      final t = _cachedToken?.trim();
      if (t != null && t.isNotEmpty) {
        await dataManager.setFCMToken(t);
        await _pushTokenToBackendIfLoggedIn(t);
      }
    } catch (e, st) {
      debugPrint('FCM getToken failed: $e\n$st');
    }

    if (_listenersAttached) return;
    _listenersAttached = true;

    _messaging.onTokenRefresh.listen((newToken) {
      _cachedToken = newToken;
      debugPrint('FCM token refreshed: $newToken');
      final nt = newToken.trim();
      if (nt.isNotEmpty) {
        dataManager.setFCMToken(nt);
      }
    });

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
  }

  /// Sends token to [ApiPath.updateFcmToken] when a session exists (Bearer).
  Future<void> _pushTokenToBackendIfLoggedIn(String token) async {
    final auth = dataManager.getToken()?.toString().trim();
    if (auth == null || auth.isEmpty) return;
    final t = token.trim();
    if (t.isEmpty || t == 'pending') return;
    final result = await getIt<UpdateFcmTokenUseCase>().call(t);
    result.fold(
      (f) => debugPrint('update-fcm-token: ${f.message}'),
      (_) => debugPrint('FCM token registered with backend'),
    );
  }

  void _onForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Notification';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        '';

    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      backgroundColor: _snackbarBackground,
      colorText: _snackbarForeground,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(seconds: 4),
      borderColor: Colors.grey.shade300,
      borderWidth: 1,
      icon: Icon(Icons.notifications_active, color: _snackbarForeground),
    );
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    debugPrint(
      'FCM onMessageOpenedApp: messageId=${message.messageId} data=${message.data}',
    );
  }

  /// Current FCM token, or fetches if missing. Empty string if unavailable.
  Future<String> getToken() async {
    final cached = _cachedToken?.trim();
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final t = await _messaging.getToken();
      _cachedToken = t;
      final s = t?.trim() ?? '';
      if (s.isNotEmpty) {
        await dataManager.setFCMToken(s);
        await _pushTokenToBackendIfLoggedIn(s);
      }
      return s;
    } catch (e, st) {
      debugPrint('FCM getToken failed: $e\n$st');
      return '';
    }
  }
}
