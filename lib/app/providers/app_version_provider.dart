import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/api_envelope.dart';
import 'api_mode_provider.dart';
import '../../core/storage/hive_service.dart';
import '../../core/storage/local_storage_keys.dart';
import 'app_providers.dart';

/// `GET /app/version`: whether this build is still supported, judged by
/// the server from `X-Platform` / `X-App-Version`.
class AppVersionStatus {
  const AppVersionStatus({
    required this.updateRequired,
    required this.updateAvailable,
    this.storeUrl,
    this.message,
    this.minVersion,
    this.latestVersion,
  });

  /// `APP_UPDATE_REQUIRED`'s `details` (`{storeUrl, minVersion,
  /// latestVersion}`): this build is below the minimum.
  factory AppVersionStatus.required(
    Map<String, dynamic>? details, {
    String? message,
  }) => AppVersionStatus(
    updateRequired: true,
    updateAvailable: false,
    storeUrl: _s(details?['storeUrl']),
    minVersion: _s(details?['minVersion']),
    latestVersion: _s(details?['latestVersion']),
    message: message,
  );

  factory AppVersionStatus.fromJson(Map<String, dynamic> json) =>
      AppVersionStatus(
        updateRequired: json['updateRequired'] == true,
        updateAvailable: json['updateAvailable'] == true,
        storeUrl: _s(json['storeUrl']),
        message: _s(json['message']),
        minVersion: _s(json['minVersion']),
        latestVersion: _s(json['latestVersion']),
      );

  static String? _s(Object? v) {
    final t = v?.toString().trim();
    return t == null || t.isEmpty || t == 'null' ? null : t;
  }

  /// Below the minimum: every other endpoint answers `APP_UPDATE_REQUIRED`.
  final bool updateRequired;
  final bool updateAvailable;
  final String? storeUrl;

  /// The team's note with the update, in the app's language.
  final String? message;

  final String? minVersion, latestVersion;

  /// The same, with the gaps filled from [other] (an error's details
  /// completed by `/app/version`).
  AppVersionStatus orWith(AppVersionStatus? other) => AppVersionStatus(
    updateRequired: updateRequired,
    updateAvailable: updateAvailable,
    storeUrl: storeUrl ?? other?.storeUrl,
    message: message ?? other?.message,
    minVersion: minVersion ?? other?.minVersion,
    latestVersion: latestVersion ?? other?.latestVersion,
  );
}

/// Set once this build is below the minimum (`/app/version`'s
/// `updateRequired`, or `APP_UPDATE_REQUIRED` from any call): the
/// full-screen "Update required" page covers the app for good.
class ForcedUpdateController extends Notifier<AppVersionStatus?> {
  @override
  AppVersionStatus? build() => null;

  void force(AppVersionStatus status) => state = status.orWith(state);
}

final forcedUpdateProvider =
    NotifierProvider<ForcedUpdateController, AppVersionStatus?>(
      ForcedUpdateController.new,
    );

/// The optional update is offered at most once a day per `latestVersion`
/// (remembered on the device; once per run when storage fails).
class UpdateOfferMemory {
  UpdateOfferMemory({required this._hive, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final HiveService Function() _hive;
  final DateTime Function() _now;
  final _thisRun = <String>{};

  static const key = 'update_offered';

  String _stamp(String version) {
    final d = _now();
    return '$version|${d.year}-${d.month}-${d.day}';
  }

  /// True when it may show now, and remembers that it did.
  Future<bool> take(String? version) async {
    final stamp = _stamp(version ?? '');
    if (!_thisRun.add(stamp)) return false;
    try {
      final hive = _hive();
      if (await hive.read<String>(SettingsKeys.box, key) == stamp) {
        return false;
      }
      await hive.write(SettingsKeys.box, key, stamp);
    } catch (_) {
      // No storage: once per run.
    }
    return true;
  }
}

final updateOfferMemoryProvider = Provider<UpdateOfferMemory>(
  (ref) => UpdateOfferMemory(hive: () => ref.read(hiveServiceProvider)),
);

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
