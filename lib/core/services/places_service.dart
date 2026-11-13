import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';

/// One row of the address search.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.id,
    required this.title,
    required this.sub,
  });

  final String id, title, sub;
}

/// What Google knows about a point on the map.
class PlaceSpot {
  const PlaceSpot({
    required this.lat,
    required this.lng,
    this.formatted = '',
    this.names = const [],
  });

  final double lat, lng;

  /// The full address line, in the app's language.
  final String formatted;

  /// The point's neighbourhood names, then its town names (English), to
  /// match a Cleany service area. Never the municipality: "Al Rayyan"
  /// the municipality also covers Education City and Al Waab.
  final List<String> names;
}

/// Google Maps web services for the address map: Places Autocomplete and
/// Details (search) and Geocoding (the name of the point under the pin).
/// Searches are kept to Qatar. Every call fails quietly: the map still
/// works without a name.
class PlacesService {
  PlacesService(this.key, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://maps.googleapis.com/maps/api/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final String key;
  final Dio _dio;

  bool get enabled => key.isNotEmpty;

  Future<Map<String, dynamic>?> _get(
    String path,
    Map<String, dynamic> query,
  ) async {
    if (!enabled) return null;
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...query, 'key': key},
      );
      final data = r.data;
      final status = data?['status'];
      if (status != 'OK' && status != 'ZERO_RESULTS') return null;
      return data;
    } on DioException {
      return null;
    }
  }

  /// Places as the customer types. [session] groups a search with the
  /// [locate] that ends it (one billed session).
  Future<List<PlaceSuggestion>> search(
    String input, {
    required String lang,
    required String session,
  }) async {
    if (input.trim().length < 2) return const [];
    final data = await _get('place/autocomplete/json', {
      'input': input.trim(),
      'components': 'country:qa',
      'language': lang,
      'sessiontoken': session,
      // Doha first.
      'location': '25.2854,51.5310',
      'radius': 50000,
    });
    final rows = (data?['predictions'] as List?) ?? const [];
    return [
      for (final p in rows.whereType<Map<String, dynamic>>())
        PlaceSuggestion(
          id: '${p['place_id']}',
          title:
              '${(p['structured_formatting'] as Map?)?['main_text'] ?? p['description'] ?? ''}',
          sub: '${(p['structured_formatting'] as Map?)?['secondary_text'] ?? ''}',
        ),
    ];
  }

  /// Where a searched place is.
  Future<({double lat, double lng})?> locate(
    String placeId, {
    required String lang,
    required String session,
  }) async {
    final data = await _get('place/details/json', {
      'place_id': placeId,
      'fields': 'geometry',
      'language': lang,
      'sessiontoken': session,
    });
    final loc =
        ((data?['result'] as Map?)?['geometry'] as Map?)?['location'] as Map?;
    final lat = (loc?['lat'] as num?)?.toDouble();
    final lng = (loc?['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return (lat: lat, lng: lng);
  }

  /// The address under the pin: the line in [lang], the area names in
  /// English.
  Future<PlaceSpot> describe(double lat, double lng, {required String lang}) async {
    final spot = PlaceSpot(lat: lat, lng: lng);
    final local = _get('geocode/json', {
      'latlng': '$lat,$lng',
      'language': lang,
    });
    final english = lang == 'en'
        ? local
        : _get('geocode/json', {'latlng': '$lat,$lng', 'language': 'en'});
    final (l, e) = (await local, await english);
    final results = (l?['results'] as List?) ?? const [];
    // The first result that isn't only a plus code.
    var formatted = '';
    for (final r in results.whereType<Map<String, dynamic>>()) {
      final types = (r['types'] as List?) ?? const [];
      if (types.contains('plus_code')) continue;
      // "8C8Q+4W5, Al-Rayyan, Qatar": the plus code means nothing to people.
      formatted = '${r['formatted_address'] ?? ''}'
          .replaceFirst(RegExp(r'^[A-Z0-9]{4}\+[A-Z0-9]{2,3}[,،]?\s*'), '');
      break;
    }
    // Neighbourhoods first, then towns ("Lusail"): the area matcher
    // takes the first name it knows.
    final hoods = <String>{}, towns = <String>{};
    for (final r in ((e?['results'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()) {
      for (final c in ((r['address_components'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()) {
        final types = (c['types'] as List?) ?? const [];
        final name = '${c['long_name']}';
        if (types.any(
          (t) =>
              t == 'neighborhood' ||
              t == 'sublocality' ||
              t == 'sublocality_level_1',
        )) {
          hoods.add(name);
        } else if (types.contains('locality')) {
          towns.add(name);
        }
      }
    }
    final names = [...hoods, ...towns];
    return PlaceSpot(
      lat: spot.lat,
      lng: spot.lng,
      formatted: formatted,
      names: names,
    );
  }
}

final placesServiceProvider = Provider<PlacesService>(
  (ref) => PlacesService(ref.watch(appConfigProvider).mapsKey),
);
