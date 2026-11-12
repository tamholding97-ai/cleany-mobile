import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleany/core/cache/network_image_cache_manager.dart';

import '../../test_utils/fake_http_adapter.dart';

/// The real cache manager, with only HTTP and the temp folder faked — a
/// download must come back (it once waited on itself forever, so no
/// network picture ever showed).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const url = 'https://cdn.test/a.webp';
  late Directory dir;
  late FakeHttpAdapter adapter;
  late NetworkImageCacheManager cache;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('img_cache_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    adapter = FakeHttpAdapter()
      ..on(url, (_, _) => FakeRouteResponse(200, 'picture-bytes'));
    cache = NetworkImageCacheManager(dio: Dio()..httpClientAdapter = adapter);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('a download completes, and is then in memory', () async {
    expect(cache.peek(url), isNull);
    final bytes = await cache.getBytes(url).timeout(const Duration(seconds: 5));
    expect(bytes, isNotEmpty);
    expect(cache.peek(url), same(bytes));
  });

  test('the same picture asked for at once downloads once', () async {
    final results = await Future.wait([
      cache.getBytes(url),
      cache.getBytes(url),
      cache.getBytes(url),
    ]).timeout(const Duration(seconds: 5));
    expect(adapter.callsTo(url), 1);
    expect(results.toSet(), hasLength(1));
  });

  test('a fresh manager reads it from disk, not the network', () async {
    await cache.getBytes(url).timeout(const Duration(seconds: 5));
    final again = NetworkImageCacheManager(
      dio: Dio()..httpClientAdapter = adapter,
    );
    await again.getBytes(url).timeout(const Duration(seconds: 5));
    expect(adapter.callsTo(url), 1);
  });

  test('expired and offline: the old copy shows rather than none', () async {
    await cache.getBytes(url).timeout(const Duration(seconds: 5));
    // Past the 7-day freshness.
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      f.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 8)));
    }
    final offline = FakeHttpAdapter()
      ..on(url, (_, _) => FakeRouteResponse(503, 'down'));
    final again = NetworkImageCacheManager(
      dio: Dio()..httpClientAdapter = offline,
    );

    final bytes = await again.getBytes(url).timeout(const Duration(seconds: 5));
    expect(String.fromCharCodes(bytes), contains('picture-bytes'));
    expect(offline.callsTo(url), 1); // it did try for a newer one
  });

  test('never downloaded and offline: it fails (the fallback shows)', () async {
    final offline = FakeHttpAdapter()
      ..on(url, (_, _) => FakeRouteResponse(503, 'down'));
    final fresh = NetworkImageCacheManager(
      dio: Dio()..httpClientAdapter = offline,
    );
    await expectLater(fresh.getBytes(url), throwsA(isA<DioException>()));
  });
}
