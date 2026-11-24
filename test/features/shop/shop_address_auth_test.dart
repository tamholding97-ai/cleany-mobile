import 'dart:convert';
import 'dart:typed_data';

import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Live check 24 Nov: a category opened with the customer's saved address
/// (`addressId`) went out without the token, and the server answered
/// "This address doesn't exist." The shop reads that name an address go
/// signed in; a guest's (no address) stay public.
class _Recorder implements HttpClientAdapter {
  final seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'products': [], 'pages': 1, 'groups': []},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Recorder server;
  late ShopRemoteDataSource shop;

  setUp(() {
    server = _Recorder();
    final client = DioClient(
      config: AppConfig(
        apiBaseUrl: 'https://example.invalid/api/v1',
        apiTimeout: const Duration(seconds: 1),
        environment: AppEnvironment.dev,
      ),
      interceptors: const [],
    );
    client.dio.httpClientAdapter = server;
    shop = ShopRemoteDataSource(client);
  });

  Future<void> readAll() async {
    await shop.mart();
    await shop.catalog();
    await shop.categoryProducts(category: 'laundry_care');
    await shop.search('mop');
  }

  test('with a saved address: the reads go signed in', () async {
    shop.addressId = 'a1';
    await readAll();
    expect(server.seen, hasLength(4));
    for (final o in server.seen) {
      expect(o.queryParameters['addressId'], 'a1');
      expect(o.extra['skipAuth'], isNot(true), reason: o.path);
    }
  });

  test('a guest (no address): the reads stay public', () async {
    await readAll();
    for (final o in server.seen) {
      expect(o.extra['skipAuth'], isTrue, reason: o.path);
    }
  });
}
