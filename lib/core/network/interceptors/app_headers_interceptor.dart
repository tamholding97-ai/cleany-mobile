import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:package_info_plus/package_info_plus.dart';

import '../../utils/uuid.dart';

import '../../storage/hive_service.dart';
import '../../storage/local_storage_keys.dart';

/// Adds the headers the Cleany API expects on every request:
///
/// - `X-App-Version` — this build's version (backend can force an update).
/// - `X-Platform` — `ios` / `android`.
///
/// Neither on the web: it always runs the latest deploy, and without a
/// platform the server would judge it by Android's minimum version.
/// - `X-Device-Id` — random id created once per install (see [_deviceId]).
/// - `X-Locale` + `Accept-Language` — the app's current language; the API
///   replies (error messages included) in it.
class AppHeadersInterceptor extends Interceptor {
  AppHeadersInterceptor({
    required HiveService hiveService,
    required this._languageCode,
    this.isWeb = kIsWeb,
  }) : _hive = hiveService;

  /// The web build ([kIsWeb]; a test can say otherwise).
  final bool isWeb;

  final HiveService _hive;
  final String Function() _languageCode;

  String? _appVersion;
  String? _cachedDeviceId;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final language = _languageCode() == 'ar' ? 'ar' : 'en';
    options.headers.addAll({
      if (!isWeb) ...{
        'X-App-Version': _appVersion ??=
            (await PackageInfo.fromPlatform()).version,
        'X-Platform': Platform.isIOS ? 'ios' : 'android',
      },
      'X-Device-Id': await _deviceId(),
      'X-Locale': language,
      'Accept-Language': language,
    });
    handler.next(options);
  }

  /// Stored in Hive (app softbox, wiped on uninstall) rather than the
  /// Keychain (which survives reinstalls on iOS) — so it really is "once
  /// per install", as the API defines it.
  Future<String> _deviceId() async {
    if (_cachedDeviceId != null) return _cachedDeviceId!;
    var id = await _hive.read<String>(SettingsKeys.box, SettingsKeys.deviceId);
    if (id == null) {
      id = uuidV4();
      await _hive.write(SettingsKeys.box, SettingsKeys.deviceId, id);
    }
    return _cachedDeviceId = id;
  }
}
