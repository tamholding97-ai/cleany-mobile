import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app_environment.dart';
import 'env_keys.dart';

/// Typed view over the loaded `assets/env/*.env` file. Built once in `bootstrap.dart`
/// after `dotenv.load()` and handed to the app via a Riverpod provider —
/// feature code should depend on this, not read `dotenv.env` directly.
class AppConfig {
  AppConfig({
    required this.apiBaseUrl,
    required this.apiTimeout,
    required this.environment,
    this.useSampleData = false,
    this.mapsKey = '',
    this.mapsKeyIos = '',
  });

  factory AppConfig.fromDotEnv() {
    final rawBaseUrl = dotenv.env[EnvKeys.apiBaseUrl]?.trim();
    if (rawBaseUrl == null || rawBaseUrl.isEmpty) {
      throw const FormatException('API_BASE_URL is required');
    }
    final baseUrl = Uri.tryParse(rawBaseUrl);
    if (baseUrl == null || !baseUrl.hasScheme || baseUrl.host.isEmpty) {
      throw FormatException('API_BASE_URL is invalid: $rawBaseUrl');
    }
    // Release builds talk to the API over https only (tokens and member
    // data never in the clear); plain http is for a local server while
    // developing.
    if (kReleaseMode && baseUrl.scheme != 'https') {
      throw FormatException('API_BASE_URL must be https: $rawBaseUrl');
    }

    final rawTimeout = dotenv.env[EnvKeys.apiTimeoutMs]?.trim();
    final timeoutMs = int.tryParse(rawTimeout ?? '15000') ?? -1;
    if (timeoutMs <= 0) {
      throw FormatException('API_TIMEOUT_MS is invalid: $rawTimeout');
    }

    return AppConfig(
      apiBaseUrl: rawBaseUrl,
      apiTimeout: Duration(milliseconds: timeoutMs),
      environment: AppEnvironment.fromName(dotenv.env[EnvKeys.environment]),
      useSampleData:
          dotenv.env[EnvKeys.sampleData]?.trim().toLowerCase() == 'true',
      mapsKey: dotenv.env[EnvKeys.googleMapsKey]?.trim() ?? '',
      mapsKeyIos: dotenv.env[EnvKeys.googleMapsKeyIos]?.trim() ?? '',
    );
  }

  final String apiBaseUrl;
  final Duration apiTimeout;
  final AppEnvironment environment;

  /// Features use their in-memory sample repositories instead of the API
  /// (`ARCHITECTURE.md`, Sample data).
  final bool useSampleData;

  /// Google Maps web services (Places search, geocoding) for the address
  /// map. Empty: the address form falls back to the drawn map.
  final String mapsKey;

  /// The same for iOS (a key restricted to the iOS bundle ids).
  final String mapsKeyIos;
}
