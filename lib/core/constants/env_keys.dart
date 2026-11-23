/// Keys read from the loaded `assets/env/*.env` file via `flutter_dotenv`.
abstract final class EnvKeys {
  static const String apiBaseUrl = 'API_BASE_URL';
  static const String apiTimeoutMs = 'API_TIMEOUT_MS';
  static const String environment = 'ENVIRONMENT';
  static const String sampleData = 'SAMPLE_DATA';
  static const String googleMapsKey = 'GOOGLE_MAPS_KEY';
  static const String googleMapsKeyIos = 'GOOGLE_MAPS_KEY_IOS';
}
