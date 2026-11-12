import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';

/// App analytics (Firebase Analytics): screen views by readable name, the
/// signed-in member's id and the key actions
/// ([AnalyticsEvents]). [NoopAnalyticsService] where Firebase isn't set
/// up (tests, web).
abstract interface class AnalyticsService {
  /// A screen view: its readable name ("Home", "Order Details"), sent
  /// as both the screen name and the screen class so Firebase's "Page
  /// title and screen class" reports list each screen.
  Future<void> logScreen(String name);

  /// The signed-in member's id; null on sign-out.
  Future<void> setUser(String? id);

  Future<void> logSearch(String term);

  /// One of [AnalyticsEvents], with its details.
  Future<void> logEvent(String name, [Map<String, Object> params = const {}]);
}

/// The app's own events (snake_case, as Firebase wants them).
abstract final class AnalyticsEvents {
  static const signedUp = 'signed_up';
}

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService([FirebaseAnalytics? analytics])
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logScreen(String name) => _quietly(
    () => _analytics.logScreenView(screenName: name, screenClass: name),
  );

  @override
  Future<void> setUser(String? id) =>
      _quietly(() => _analytics.setUserId(id: id));

  @override
  Future<void> logSearch(String term) =>
      _quietly(() => _analytics.logSearch(searchTerm: term));

  @override
  Future<void> logEvent(String name, [Map<String, Object> params = const {}]) =>
      _quietly(
        () => _analytics.logEvent(
          name: name,
          parameters: params.isEmpty ? null : params,
        ),
      );

  /// Analytics never breaks the app.
  static Future<void> _quietly(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }
}

class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();

  @override
  Future<void> logScreen(String name) async {}

  @override
  Future<void> setUser(String? id) async {}

  @override
  Future<void> logSearch(String term) async {}

  @override
  Future<void> logEvent(
    String name, [
    Map<String, Object> params = const {},
  ]) async {}
}

/// Firebase when it's initialized, else the no-op.
AnalyticsService createAnalyticsService() => Firebase.apps.isEmpty
    ? const NoopAnalyticsService()
    : FirebaseAnalyticsService();
