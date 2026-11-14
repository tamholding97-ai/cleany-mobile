import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'dio_client.dart';

/// A private file of the API (a booking's photos: `/api/v1/bookings/{id}/
/// files/{fileId}`) as an image. It is read through [DioClient], so it
/// goes with the member's token and shares the token refresh; the image
/// cache keeps it by [url].
@immutable
class PrivateFileImage extends ImageProvider<PrivateFileImage> {
  const PrivateFileImage(this.url, this._client);

  /// Absolute (see [resolveApiUrl]).
  final String url;
  final DioClient _client;

  @override
  Future<PrivateFileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    PrivateFileImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(decode),
    scale: 1,
    debugLabel: url,
  );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final r = await _client.dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = r.data;
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Empty file: $url');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      Uint8List.fromList(bytes),
    );
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is PrivateFileImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

/// A file `url` as the API gives it (`/api/v1/...`, or absolute) against
/// [baseUrl] (`https://app-api.cleany.qa/api/v1`): absolute, on the API's
/// host, so the token goes with it.
String resolveApiUrl(String baseUrl, String url) {
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  final base = Uri.tryParse(baseUrl);
  if (base == null || base.host.isEmpty) return url;
  return base.resolve(url).toString();
}

/// Downloads a private file of the API (a booking's video) with the
/// member's token to [path] (a temporary file), then answers [path].
Future<String> downloadPrivateFile(
  DioClient client,
  String url,
  String path,
) async {
  await client.dio.download(url, path);
  return path;
}
