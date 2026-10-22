import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' as device_loc; 

/// Resolves a human-readable address from the device GPS (when permitted).
abstract class DeviceLocationService {
  Future<String?> resolveAddressLine();
}

class DeviceLocationServiceImpl implements DeviceLocationService {
  DeviceLocationServiceImpl();

  final device_loc.Location _location = device_loc.Location();

  @override
  Future<String?> resolveAddressLine() async {
    try {
      var serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return null;
      }

      var permission = await _location.hasPermission();
      if (permission == device_loc.PermissionStatus.denied) {
        permission = await _location.requestPermission();
      }
      if (permission != device_loc.PermissionStatus.granted) {
        return null;
      }

      final data = await _location.getLocation();
      final lat = data.latitude;
      final lng = data.longitude;
      if (lat == null || lng == null) return null;

      try {
        final placemarks = await placemarkFromCoordinates(lat, lng);
        if (placemarks.isEmpty) {
          return _coordsFallback(lat, lng);
        }
        return _formatPlacemark(placemarks.first, lat, lng);
      } catch (_) {
        return _coordsFallback(lat, lng);
      }
    } catch (_) {
      return null;
    }
  }

  String _coordsFallback(double lat, double lng) =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  String _formatPlacemark(Placemark p, double lat, double lng) {
    final parts = <String?>[
      p.street,
      p.subLocality,
      p.locality,
      p.administrativeArea,
      p.country,
    ].where((e) => e != null && e.trim().isNotEmpty).map((e) => e!.trim());
    final line = parts.join(', ');
    if (line.isEmpty) return _coordsFallback(lat, lng);
    return line;
  }
}
