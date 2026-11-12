import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// The member's position, for "Nearby" and distances — never stored.
typedef LatLng = ({double lat, double lng});

class LocationService {
  const LocationService();

  /// The current position when location is on and allowed; asks for
  /// permission first when [ask] and it hasn't been decided. Null when
  /// unavailable (off, denied, or no fix in time).
  Future<LatLng?> current({bool ask = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      // A browser asks while it looks the position up (below): asking
      // first would look it up twice — the slow part on a computer.
      final browserAsks =
          kIsWeb && ask && permission == LocationPermission.denied;
      if (permission == LocationPermission.denied && ask && !kIsWeb) {
        permission = await Geolocator.requestPermission();
      }
      if (!browserAsks &&
          (permission == LocationPermission.denied ||
              permission == LocationPermission.deniedForever ||
              permission == LocationPermission.unableToDetermine)) {
        return null;
      }
      // Browsers have no "last known position" (it throws there) — ask
      // for the current one straight away.
      final position =
          (kIsWeb ? null : await Geolocator.getLastKnownPosition()) ??
          await Geolocator.getCurrentPosition(
            locationSettings: LocationSettings(
              accuracy: LocationAccuracy.medium,
              // Asked for by the member: a computer's Wi-Fi fix can take
              // a while (the browser's prompt itself isn't counted).
              timeLimit: Duration(seconds: ask ? 15 : 8),
            ),
          ).timeout(
            // Our own limit too: on the web geolocator_web 4.1.4 hands the
            // browser `timeLimit` in microseconds as milliseconds (8 s
            // becomes ~2 h), so a browser with no fix kept every list that
            // waits for the position loading. Here the prompt does count.
            Duration(seconds: ask ? 30 : 10),
          );
      return (lat: position.latitude, lng: position.longitude);
    } catch (_) {
      return null;
    }
  }
}
