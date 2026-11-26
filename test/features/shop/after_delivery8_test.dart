import 'dart:convert';
import 'dart:typed_data';

import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/features/support/data/datasources/support_requests_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/support/data/datasources/help_remote_data_source.dart';
import 'package:cleany/features/support/data/repositories/api_support_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// The App API "after delivery 8": the driver's photo, large orders,
/// support requests about a Cleany Mart order.
void main() {
  test('the driver photo is the private `url` (with its `v`)', () {
    final t = shopTrackingFromJson({
      'status': 'out_for_delivery',
      'stage': 'on_the_way',
      'driver': {
        'name': 'Ana Reyes',
        'phone': '+974 5500 0201',
        'photo': {
          'url': '/api/v1/shop/orders/o1/driver-photo?v=7',
          'updatedAt': '2026-11-25T10:00:00Z',
        },
      },
    });
    expect(t.driver?.photo, '/api/v1/shop/orders/o1/driver-photo?v=7');
    // None (not under way): initials.
    final none = shopTrackingFromJson({
      'status': 'packed',
      'driver': {'name': 'Ana Reyes', 'photo': null},
    });
    expect(none.driver?.photo, isNull);
  });

  test('25 Nov: destination, branch, promised arrival, vehicle, plate', () {
    final t = shopTrackingFromJson({
      'status': 'out_for_delivery',
      'stage': 'on_the_way',
      'driver': {
        'name': 'Ana Reyes',
        'plate': '33103',
        'vehicle': {'key': 'motorcycle', 'name': 'Motorcycle'},
      },
      'destination': {'lat': 25.37, 'lng': 51.55},
      'branch': {'name': 'Al Gharrafa', 'lat': 25.33, 'lng': 51.46},
      'etaOriginal': {
        'min': '2026-11-25T14:18:00Z',
        'max': '2026-11-25T14:28:00Z',
      },
      'live': {'eta': '2026-11-25T14:14:00Z'},
      'mapUrl': 'https://maps.google.com/?q=1,1',
    });
    expect(t.destination?.lat, 25.37);
    expect(t.storeLocation?.lng, 51.46);
    expect(t.etaOriginalFrom, DateTime.utc(2026, 11, 25, 14, 18));
    expect(t.etaOriginalTo, DateTime.utc(2026, 11, 25, 14, 28));
    expect(t.driver?.vehicle?.en, 'Motorcycle');
    expect(t.driver?.plate, '33103');
  });

  test('a large order: the server\'s words on the cart', () {
    final c = shopCartFromJson({
      'lines': [],
      'largeOrder': {
        'fromItems': 20,
        'extraMinutes': 15,
        'text': 'A large order (20 items or more): 15 more minutes',
      },
    });
    expect(c.largeOrder, startsWith('A large order'));
    expect(
      shopCartFromJson({'lines': [], 'largeOrder': null}).largeOrder,
      isNull,
    );
  });

  test('support: a type about a shop order; a request about one', () {
    final h = helpFromJson({
      'requestTypes': [
        {'key': 'late', 'name': 'Late', 'aboutBooking': true},
        {'key': 'shop_order', 'name': 'A Shop order', 'aboutShopOrder': true},
      ],
    });
    expect(h.requestTypes.last.aboutShopOrder, isTrue);
    expect(h.requestTypes.first.aboutShopOrder, isFalse);
    final t = ticketFromJson({
      'id': 's1',
      'ref': 'SR-1009',
      'type': 'shop_order',
      'status': 'open',
      'description': 'Leaking bottle',
      'createdAt': '2026-11-25T10:00:00Z',
      'shopOrder': {'id': 'o1', 'ref': 'CS-2026-0166', 'status': 'delivered'},
    });
    expect(t.shopOrderId, 'o1');
    expect(t.shopOrderRef, 'CS-2026-0166');
  });

  test('a request about a shop order sends `shopOrderId`', () async {
    final server = _Recorder();
    final client = DioClient(
      config: AppConfig(
        apiBaseUrl: 'https://example.invalid/api/v1',
        apiTimeout: const Duration(seconds: 1),
        environment: AppEnvironment.dev,
      ),
      interceptors: const [],
    );
    client.dio.httpClientAdapter = server;
    await SupportRequestsRemoteDataSource(client).create(
      type: 'shop_order',
      description: 'Leaking bottle',
      shopOrderId: 'o1',
    );
    expect((server.seen.single.data as Map)['shopOrderId'], 'o1');
  });
}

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
        'data': {'id': 's1', 'ref': 'SR-1', 'status': 'open'},
      }),
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
