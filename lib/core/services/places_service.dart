import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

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

/// Google Places API (New) for the address map: Autocomplete and Place
/// Details (search), and Nearby Search (the name of the point under the
/// pin). The key is the app's own (Android or iOS restricted), so every
/// call says which app it is: the package and its signing SHA-1 on
/// Android, the bundle id on iOS. Searches are kept to Qatar. Every call
/// fails quietly: the map still works without a name.
class PlacesService {
  PlacesService(
    this.key, {
    Dio? dio,
    Future<Map<String, String>> Function()? appHeaders,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: 'https://places.googleapis.com/v1/',
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 10),
             ),
           ),
       _appHeaders = appHeaders ?? _platformHeaders;

  final String key;
  final Dio _dio;
  final Future<Map<String, String>> Function() _appHeaders;

  bool get enabled => key.isNotEmpty;

  static const _channel = MethodChannel('cleany/app_signature');
  static Map<String, String>? _headersCache;

  /// Who is calling, for the key's app restriction.
  static Future<Map<String, String>> _platformHeaders() async {
    final cached = _headersCache;
    if (cached != null) return cached;
    final headers = <String, String>{};
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final info = await PackageInfo.fromPlatform();
      headers['X-Android-Package'] = info.packageName;
      try {
        final sha1 = await _channel.invokeMethod<String>('sha1');
        if (sha1 != null && sha1.isNotEmpty) headers['X-Android-Cert'] = sha1;
      } on PlatformException {
        // No certificate: Google refuses the call, and the map goes on
        // without names.
      } on MissingPluginException {
        // Same.
      }
    } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final info = await PackageInfo.fromPlatform();
      headers['X-Ios-Bundle-Identifier'] = info.packageName;
    }
    return _headersCache = headers;
  }

  Future<Map<String, dynamic>?> _call(
    String method,
    String path, {
    required String fields,
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
  }) async {
    if (!enabled) return null;
    try {
      final r = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask': fields,
            ...await _appHeaders(),
          },
        ),
      );
      return r.data;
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
    final data = await _call(
      'POST',
      'places:autocomplete',
      fields:
          'suggestions.placePrediction.placeId,'
          'suggestions.placePrediction.structuredFormat',
      body: {
        'input': input.trim(),
        'includedRegionCodes': ['qa'],
        'languageCode': lang,
        'sessionToken': session,
        // Doha first.
        'locationBias': {
          'circle': {
            'center': {'latitude': 25.2854, 'longitude': 51.5310},
            'radius': 50000.0,
          },
        },
      },
    );
    final rows = (data?['suggestions'] as List?) ?? const [];
    return [
      for (final r in rows.whereType<Map<String, dynamic>>())
        if (r['placePrediction'] case final Map<String, dynamic> p)
          PlaceSuggestion(
            id: '${p['placeId']}',
            title:
                '${((p['structuredFormat'] as Map?)?['mainText'] as Map?)?['text'] ?? ''}',
            sub:
                '${((p['structuredFormat'] as Map?)?['secondaryText'] as Map?)?['text'] ?? ''}',
          ),
    ];
  }

  /// Where a searched place is.
  Future<({double lat, double lng})?> locate(
    String placeId, {
    required String lang,
    required String session,
  }) async {
    final data = await _call(
      'GET',
      'places/$placeId',
      fields: 'location',
      query: {'languageCode': lang, 'sessionToken': session},
    );
    final loc = data?['location'] as Map?;
    final lat = (loc?['latitude'] as num?)?.toDouble();
    final lng = (loc?['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return (lat: lat, lng: lng);
  }

  Future<Map<String, dynamic>?> _nearest(double lat, double lng, String lang) =>
      _call(
        'POST',
        'places:searchNearby',
        fields: 'places.formattedAddress,places.addressComponents',
        body: {
          'maxResultCount': 1,
          'rankPreference': 'DISTANCE',
          'languageCode': lang,
          'locationRestriction': {
            'circle': {
              'center': {'latitude': lat, 'longitude': lng},
              'radius': 150.0,
            },
          },
        },
      );

  /// The address under the pin: the line in [lang], the area names in
  /// English (the nearest place Google knows, within 150 m).
  Future<PlaceSpot> describe(
    double lat,
    double lng, {
    required String lang,
  }) async {
    final local = _nearest(lat, lng, lang);
    final english = lang == 'en' ? local : _nearest(lat, lng, 'en');
    final (l, e) = (await local, await english);
    Map<String, dynamic>? first(Map<String, dynamic>? d) =>
        ((d?['places'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .firstOrNull;
    // "8C8Q+4W5, Al-Rayyan, Qatar": the plus code means nothing to people.
    final formatted = '${first(l)?['formattedAddress'] ?? ''}'.replaceFirst(
      RegExp(r'^[A-Z0-9]{4}\+[A-Z0-9]{2,3}[,،]?\s*'),
      '',
    );
    // Neighbourhoods first, then towns ("Lusail"): the area matcher takes
    // the first name it knows. Never the municipality.
    final hoods = <String>{}, towns = <String>{};
    for (final c
        in ((first(e)?['addressComponents'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()) {
      final types = (c['types'] as List?) ?? const [];
      final name = '${c['longText'] ?? ''}';
      if (name.isEmpty) continue;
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
    return PlaceSpot(
      lat: lat,
      lng: lng,
      formatted: formatted,
      names: [...hoods, ...towns],
    );
  }
}

final placesServiceProvider = Provider<PlacesService>((ref) {
  final config = ref.watch(appConfigProvider);
  final ios = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  return PlacesService(ios ? config.mapsKeyIos : config.mapsKey);
});
