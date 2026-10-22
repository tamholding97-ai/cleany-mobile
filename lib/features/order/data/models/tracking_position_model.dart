import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Response from GET `/v1/app/tracking/{id}` — parses common lat/lng shapes.
class TrackingPosition {
  const TrackingPosition({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  LatLng get latLng => LatLng(latitude, longitude);

  static TrackingPosition? tryParse(dynamic raw) {
    if (raw == null) return null;
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final nested = json['data'];
    final map = nested is Map
        ? Map<String, dynamic>.from(nested)
        : json;

    final lat = _readDouble(map, const [
      'lat',
      'latitude',
    ]);
    final lng = _readDouble(map, const [
      'lng',
      'long',
      'longitude',
    ]);

    if (lat == null || lng == null) {
      final loc = map['location'];
      if (loc is Map) {
        return tryParse(loc);
      }
      return null;
    }

    return TrackingPosition(latitude: lat, longitude: lng);
  }

  static double? _readDouble(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v == null) continue;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v.trim());
    }
    return null;
  }
}
