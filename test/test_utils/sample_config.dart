import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';

/// The app as tests run it: the in-memory sample repositories
/// (`SAMPLE_DATA=true`), never the network.
final sampleConfigOverride = appConfigProvider.overrideWithValue(
  AppConfig(
    apiBaseUrl: 'https://example.invalid',
    apiTimeout: const Duration(seconds: 1),
    environment: AppEnvironment.dev,
    useSampleData: true,
  ),
);
