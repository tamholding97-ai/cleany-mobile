import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/service/device_location_service.dart';
import '../../../../main.dart';

/// Cached reverse-geocoded line for the device (started from splash).
final currentDeviceAddressProvider = FutureProvider<String?>((ref) async {
  return getIt<DeviceLocationService>().resolveAddressLine();
});
