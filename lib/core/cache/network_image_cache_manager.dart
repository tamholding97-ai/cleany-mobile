import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

/// Cache for downloaded image bytes, used by `AppImage`
/// (`core/widgets/app_image.dart`) for network images: in memory (the
/// latest ones, so a screen shown again draws them at once — the same
/// bytes, so they aren't decoded again) over plain files in the platform
/// cache directory, keyed by an md5 hash of the URL (or the [getBytes]
/// `key` given). Requests for the same picture at the same time share one
/// download. On the web there are no files: memory, over the browser's
/// own cache.
///
/// Uses a bare `Dio()`, not the app's shared `DioClient` — image URLs are
/// typically on a different host (a CDN) than the API, and don't need
/// `AuthInterceptor` attaching a bearer token meant for your own backend.
class NetworkImageCacheManager {
  NetworkImageCacheManager({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const Duration defaultTtl = Duration(days: 7);

  /// Up to this many bytes stay in memory (the least recently used go).
  static const int memoryBudget = 60 * 1024 * 1024;

  final _memory = <String, Uint8List>{};
  int _memoryBytes = 0;
  final _inFlight = <String, Future<Uint8List>>{};

  /// The bytes already in memory, if any — drawn without waiting. [key]:
  /// the URL, or the `key` it was fetched with.
  Uint8List? peek(String key) {
    final bytes = _memory.remove(key);
    if (bytes != null) _memory[key] = bytes; // most recently used
    return bytes;
  }

  /// Drops the pictures kept in memory under the keys [test] picks (a
  /// signed-out member's card photos) — the rest stay.
  void forgetWhere(bool Function(String key) test) {
    for (final key in _memory.keys.where(test).toList()) {
      _memoryBytes -= _memory.remove(key)!.length;
    }
  }

  void _remember(String url, Uint8List bytes) {
    final old = _memory.remove(url);
    if (old != null) _memoryBytes -= old.length;
    _memory[url] = bytes;
    _memoryBytes += bytes.length;
    while (_memoryBytes > memoryBudget && _memory.length > 1) {
      final oldest = _memory.keys.first;
      _memoryBytes -= _memory.remove(oldest)!.length;
    }
  }

  /// The picture at [url]. [key]: what it's kept under, when the link
  /// changes but the picture doesn't (a signed link that expires) — so it
  /// isn't downloaded again; the URL itself otherwise.
  Future<Uint8List> getBytes(
    String url, {
    Duration ttl = defaultTtl,
    String? key,
  }) {
    final id = key ?? url;
    final inMemory = peek(id);
    if (inMemory != null) return Future.value(inMemory);
    return _inFlight[id] ??= _load(url, id, ttl)
        .then((bytes) {
          _remember(id, bytes);
          return bytes;
        })
        // A block, not `=> remove(...)`: whenComplete waits for a future
        // its callback returns — and remove() returns this very one.
        .whenComplete(() {
          _inFlight.remove(id);
        });
  }

  Future<Uint8List> _download(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  Future<Uint8List> _load(String url, String key, Duration ttl) async {
    // The browser keeps its own copy (no files on the web).
    if (kIsWeb) return _download(url);
    final file = await _fileFor(key);
    final cached = await file.exists();

    if (cached) {
      final age = DateTime.now().difference(await file.lastModified());
      if (age < ttl) {
        return file.readAsBytes();
      }
    }

    try {
      final bytes = await _download(url);
      await file.writeAsBytes(bytes, flush: true);
      return bytes;
    } on DioException {
      // Offline (or the server failing): an old copy beats none — e.g.
      // the card's artwork at a cashier with no signal.
      if (cached) return file.readAsBytes();
      rethrow;
    }
  }

  Future<File> _fileFor(String key) async {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory('${tempDir.path}/network_image_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    final name = md5.convert(utf8.encode(key)).toString();
    return File('${cacheDir.path}/$name');
  }

  Future<void> clear() async {
    _memory.clear();
    _memoryBytes = 0;
    if (kIsWeb) return;
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory('${tempDir.path}/network_image_cache');
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }
}
