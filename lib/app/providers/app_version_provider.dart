import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/api_envelope.dart';
import 'api_mode_provider.dart';
import 'app_providers.dart';

/// `GET /app/version`: whether this build is still supported, judged by
/// the server from `X-Platform` / `X-App-Version`.
class AppVersionStatus {
  const AppVersionStatus({
    required this.updateRequired,
    required this.updateAvailable,
    this.storeUrl,
    this.message,
  });

  factory AppVersionStatus.fromJson(Map<String, dynamic> json) =>
      AppVersionStatus(
        updateRequired: json['updateRequired'] == true,
        updateAvailable: json['updateAvailable'] == true,
        storeUrl: json['storeUrl']?.toString(),
        message: json['message']?.toString(),
      );

  /// Below the minimum: every other endpoint answers `APP_UPDATE_REQUIRED`.
  final bool updateRequired;
  final bool updateAvailable;
  final String? storeUrl;

  /// The team's note with the update, in the app's language.
  final String? message;
}

/// Checked once at start, in API mode, on the phones (the web always runs
/// the latest deploy). Null when there's nothing to say, with the sample,
/// or when the check itself fails: a failed check never blocks the app.
final appVersionProvider = FutureProvider<AppVersionStatus?>((ref) async {
  if (kIsWeb || !ref.watch(useApiProvider)) return null;
  final client = ref.watch(dioClientProvider);
  try {
    return await client.unwrap(
      () => client.get(
        ApiEndpoints.appVersion,
        options: Options(extra: {'skipAuth': true}),
      ),
      fromJson: (json) =>
          AppVersionStatus.fromJson(json as Map<String, dynamic>),
    );
  } catch (_) {
    return null;
  }
});
