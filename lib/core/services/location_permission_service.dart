import 'package:permission_handler/permission_handler.dart';

import '../utils/app_logger.dart';

/// Thin wrapper around `permission_handler`'s location request — exists so
/// `LocationPermissionPage` depends on an injectable provider (mockable in
/// tests, same shape as `PushNotificationService`) instead of calling the
/// static `Permission.locationWhenInUse` API directly.
class LocationPermissionService {
  LocationPermissionService({AppLogger? logger})
    : _logger = logger ?? AppLogger();

  final AppLogger _logger;

  Future<void> requestWhenInUse() async {
    final status = await Permission.locationWhenInUse.request();
    _logger.info('Location permission: $status');
  }
}
